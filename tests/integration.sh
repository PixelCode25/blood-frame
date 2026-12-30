#!/usr/bin/env bash
# Blood Frame integration test: builds the CLI, runs the demo fixture and
# verifies F1 (validate, render, inspect, alerts, determinism), F2 (tokens,
# batch, undo/redo, lint, diff, snapshot/verify, export), F3 (MCP, serve) and F4–F7.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
export TMPDIR="${TMPDIR:-$HOME/.cache/bloodframe-tmp}"
mkdir -p "$TMPDIR"
WORK="$(mktemp -d "${TMPDIR%/}/bloodframe-it.XXXXXX")"
SERVER_PID=""
POOL_PID=""
cleanup() {
    if [ -n "${SERVER_PID:-}" ]; then
        kill "$SERVER_PID" 2>/dev/null || true
        wait "$SERVER_PID" 2>/dev/null || true
    fi
    if [ -n "${POOL_PID:-}" ]; then
        kill "$POOL_PID" 2>/dev/null || true
        wait "$POOL_PID" 2>/dev/null || true
    fi
    rm -rf "$WORK"
}
trap cleanup EXIT

BIN="$WORK/bloodframe"
echo "== build"
blood build -o "$BIN" 2>&1 | tail -1
export BIN
export WORK

echo "== fixtures/demo: basic flow"
cp -r "$ROOT/fixtures/demo" "$WORK/demo"
cd "$WORK/demo"
BEFORE="$(sha256sum doc.json | cut -d' ' -f1)"
"$BIN" doc validate --json | grep -q '"ok":true.*"nodes":8'
"$BIN" render --json | grep -q '"ok":true'
"$BIN" inspect --json | grep -q '"ok":true.*"alerts":0'
# An update with no changes must not alter the canonical JSON.
"$BIN" node update f_home '{"fill":"$color.bg"}' --json >/dev/null
AFTER="$(sha256sum doc.json | cut -d' ' -f1)"
[ "$BEFORE" = "$AFTER" ] || { echo "doc.json is not deterministic"; exit 1; }

python3 - <<'PY'
import json, struct
d = json.load(open('out/inspect.json'))
assert len(d['pages']) == 1, d['pages']
page = d['pages'][0]
assert page['box'] == {'x': 0, 'y': 0, 'w': 960, 'h': 780}, page['box']
nodes = {n['id']: n for n in page['nodes']}
assert len(nodes) == 8, list(nodes)
assert nodes['f_home']['box'] == {'x': 0, 'y': 0, 'w': 960, 'h': 540}, nodes['f_home']
assert nodes['f_mobile']['box'] == {'x': 0, 'y': 540, 'w': 360, 'h': 240}, nodes['f_mobile']
assert nodes['i_logo']['box']['w'] == 96 and nodes['i_logo']['box']['h'] == 96
assert nodes['i_logo_small']['box']['w'] == 48 and nodes['i_logo_small']['box']['h'] == 48
assert d['alerts'] == [], d['alerts']
for p, wh in (('out/render/index.png', (960, 900)), ('out/render/p_1.png', (960, 780))):
    b = open(p, 'rb').read()
    dims = struct.unpack('>II', b[16:24])
    assert dims == wh, (p, dims)
print('ok: boxes, alerts and PNG from the fixture')
PY

echo "== forced alerts"
cp -r "$ROOT/fixtures/demo" "$WORK/bad"
cd "$WORK/bad"
"$BIN" node add p_1 '{"id":"f_tight","type":"frame","w":60,"h":40,"layout":{"mode":"stack","dir":"row","pad":4}}' --json >/dev/null
"$BIN" node add f_tight '{"id":"r_wide","type":"rect","w":200,"h":30,"fill":"#223344"}' --json >/dev/null
"$BIN" node add p_1 '{"id":"t_empty","type":"text","text":"","size":16,"color":"#000000"}' --json >/dev/null
"$BIN" node add p_1 '{"id":"i_missing","type":"image","w":32,"h":32,"src":"missing.png","fit":"cover"}' --json >/dev/null
"$BIN" inspect --json | grep -q '"ok":true'
python3 - <<'PY'
import json
d = json.load(open('out/inspect.json'))
kinds = sorted(a['kind'] for a in d['alerts'])
assert kinds == ['empty_text', 'image_missing', 'overflow_x'], kinds
nodes = {n['id']: n for n in d['pages'][0]['nodes']}
assert 'overflow' in nodes['f_tight']['alerts'], nodes['f_tight']
assert nodes['f_tight']['overflow'] == {'x': True, 'y': False}, nodes['f_tight']
print('ok: expected alerts', kinds)
PY

echo "== F2: tokens, batch, undo/redo"
cp -r "$ROOT/fixtures/demo" "$WORK/f2"
cd "$WORK/f2"
"$BIN" token set color.accent '#3366ff' --json | grep -q '"command":"token set"'
"$BIN" token list --json | grep -q '"name":"color.accent".*"count":4'
if "$BIN" token remove color.bg --json > token_err.json; then
    echo "token remove of a used token should have failed"; exit 1
fi
grep -q '"kind":"invalid"' token_err.json

cat > batch.json <<'JSON'
{"ops":[
  {"op":"add","parent":"f_home","node":{"type":"rect","w":40,"h":40,"fill":"#ff0000"}},
  {"op":"update","id":"f_home","patch":{"radius":12}}
]}
JSON
"$BIN" batch batch.json --json | grep -q '"ops":2.*"nodes":9'
"$BIN" undo --json | grep -q '"nodes":8'
"$BIN" redo --json | grep -q '"nodes":9'

cat > batch_bad.json <<'JSON'
{"ops":[
  {"op":"add","parent":"f_home","node":{"type":"rect","w":10,"h":10,"fill":"#00ff00"}},
  {"op":"update","id":"nope","patch":{"w":1}}
]}
JSON
H1="$(sha256sum doc.json | cut -d' ' -f1)"
if "$BIN" batch batch_bad.json --json > batch_err.json; then
    echo "invalid batch should have failed"; exit 1
fi
grep -q '"kind":"batch"' batch_err.json
grep -q '"index":2' batch_err.json
grep -q '"op":"update nope"' batch_err.json
H2="$(sha256sum doc.json | cut -d' ' -f1)"
[ "$H1" = "$H2" ] || { echo "failed batch was not transactional"; exit 1; }

printf '%s' '{"ops":[{"op":"token_set","name":"color.extra","value":"#123456"}]}' | "$BIN" batch - --json | grep -q '"ops":1'
"$BIN" doc validate --json | grep -q '"valid":true'
echo "ok: tokens, transactional batch, undo/redo and stdin"

echo "== F2: static lint"
cp -r "$ROOT/fixtures/demo" "$WORK/f2-lint"
cd "$WORK/f2-lint"
"$BIN" lint --json | grep -q '"clean":true'
cat > lint_batch.json <<'JSON'
{"ops":[
  {"op":"add","parent":"p_1","node":{"id":"t_empty2","type":"text","text":"","size":16,"color":"#000000"}},
  {"op":"add","parent":"p_1","node":{"id":"i_missing2","type":"image","w":32,"h":32,"src":"missing.png","fit":"cover"}},
  {"op":"update","id":"t_title","patch":{"color":"#d8d2c4"}}
]}
JSON
"$BIN" batch lint_batch.json --json >/dev/null
"$BIN" lint --json > lint.json
python3 - <<'PY'
import json
d = json.load(open('lint.json'))
assert d['ok'] and d['clean'] is False and d['count'] == 3, d
kinds = sorted(i['kind'] for i in d['issues'])
assert kinds == ['contrast', 'empty_text', 'image_missing'], kinds
ids = {i['id'] for i in d['issues']}
assert ids == {'t_title', 't_empty2', 'i_missing2'}, ids
print('ok: lint detected contrast, empty text and missing image')
PY
"$BIN" undo --json >/dev/null
"$BIN" lint --json | grep -q '"clean":true'
echo "ok: lint"

echo "== F2: snapshot, verify, diff and export"
cp -r "$ROOT/fixtures/demo" "$WORK/f2-snap"
cd "$WORK/f2-snap"
"$BIN" snapshot base --json | grep -q '"ok":true.*"name":"base"'
for f in doc.json index.html index.png p_1.png inspect.json snapshot.json; do
    [ -f "out/snapshots/base/$f" ] || { echo "missing snapshot/$f"; exit 1; }
done
"$BIN" verify base --json | grep -q '"match":true.*"doc_changes":0.*"inspect_match":true'

"$BIN" node update r_bar '{"fill":"#00ff00"}' --json >/dev/null
if "$BIN" verify base --json > verify_bad.json; then
    echo "verify should have failed after changing the doc"; exit 1
fi
grep -q '"match":false' verify_bad.json
grep -q '"doc_changes":1' verify_bad.json
"$BIN" diff out/snapshots/base/index.png out/verify/index.png --diff diff.png --json > diff_png.json
python3 - <<'PY'
import json, os
d = json.load(open('diff_png.json'))
assert d['kind'] == 'png' and d['has_diff'] is True and d['pixels'] > 0, d
assert os.path.exists('diff.png') and os.path.getsize('diff.png') > 0
print('ok: PNG diff detected', d['pixels'], 'pixels')
PY
"$BIN" diff doc.json doc.json --json | grep -q '"count":0'
"$BIN" undo --json >/dev/null
"$BIN" verify base --json | grep -q '"match":true'

"$BIN" export --html exp --json | grep -q '"ok":true.*"html":"exp/index.html"'
grep -q 'assets/logo.png' exp/index.html
[ -f exp/assets/logo.png ] || { echo "export did not copy assets"; exit 1; }
echo "ok: snapshot/verify, diff and export"

echo "== F3: MCP over stdio"
cp -r "$ROOT/fixtures/demo" "$WORK/mcp"
cd "$WORK/mcp"
python3 - <<'PY'
import json, os, subprocess
bin_path = os.environ['BIN']
msgs = [
    {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"it","version":"1"}}},
    {"jsonrpc":"2.0","method":"notifications/initialized"},
    {"jsonrpc":"2.0","id":2,"method":"tools/list"},
    {"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"validate","arguments":{}}},
    {"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"get_document","arguments":{}}},
    {"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"add_node","arguments":{"parent":"f_home","node":{"type":"rect","w":30,"h":30,"fill":"#ff0000"}}}},
    {"jsonrpc":"2.0","id":6,"method":"tools/call","params":{"name":"batch","arguments":{"ops":[{"op":"update","id":"f_home","patch":{"radius":8}},{"op":"update","id":"f_mobile","patch":{"radius":8}}]}}},
    {"jsonrpc":"2.0","id":7,"method":"tools/call","params":{"name":"update_node","arguments":{"id":"nope","patch":{"w":1}}}},
    {"jsonrpc":"2.0","id":8,"method":"tools/call","params":{"name":"undo","arguments":{}}},
    {"jsonrpc":"2.0","id":9,"method":"bogus"},
]
inp = "\n".join(json.dumps(m) for m in msgs) + "\n"
p = subprocess.run([bin_path, "mcp"], input=inp, text=True, capture_output=True, timeout=120)
assert p.returncode == 0, p.stderr
lines = [l for l in p.stdout.splitlines() if l.strip()]
out = {}
for l in lines:
    m = json.loads(l)
    if "id" in m:
        out[m["id"]] = m
assert out[1]["result"]["serverInfo"]["name"] == "bloodframe", out[1]
tools = [t["name"] for t in out[2]["result"]["tools"]]
assert len(tools) == 24 and "get_document" in tools and "verify" in tools and "observe" in tools and "export_svg" in tools and "export_video" in tools, tools
v = out[3]["result"]
assert v["isError"] is False and '"valid":true' in v["content"][0]["text"], v
doc = json.loads(out[4]["result"]["content"][0]["text"])
assert doc["pages"][0]["children"][0]["id"] == "f_home", doc["name"]
add = out[5]["result"]["content"][0]["text"]
assert out[5]["result"]["isError"] is False and '"id":"r_1"' in add, add
bat = out[6]["result"]["content"][0]["text"]
assert out[6]["result"]["isError"] is False and '"ops":2' in bat, bat
bad = out[7]["result"]
assert bad["isError"] is True and "nope" in bad["content"][0]["text"], bad
undo = out[8]["result"]
assert undo["isError"] is False and '"nodes":9' in undo["content"][0]["text"], undo
assert out[9]["error"]["code"] == -32601, out[9]
print('ok: MCP initialize/list/call/errors')
PY

echo "== F3: observe, render by node/region/scale and MCP tools"
cp -r "$ROOT/fixtures/demo" "$WORK/extras"
cd "$WORK/extras"
"$BIN" observe --json > obs.json
"$BIN" render --node t_title --json > node1.json
cp out/render/t_title.png node_s1.png
"$BIN" render --node t_title --scale 2 --json > node2.json
cp out/render/t_title.png node_s2.png
"$BIN" render --region 0,0,100,80 --json > reg.json
cp out/render/region.png reg1.png
"$BIN" render --region 0,0,40,30 --page p_1 --json > regp.json
cp out/render/region.png regp.png
"$BIN" render --node nope --json > /dev/null 2>&1 || test $? -eq 1
"$BIN" render --node t_title --region 0,0,10,10 --json > /dev/null 2>&1 || test $? -eq 1
"$BIN" render --scale 9 --json > /dev/null 2>&1 || test $? -eq 1
"$BIN" inspect --node t_title --json > /dev/null 2>&1 || test $? -eq 1
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"observe","arguments":{}}}' \
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"render","arguments":{"node":"t_title","scale":1.5}}}' \
  '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"render","arguments":{"region":"0,0,64,48"}}}' \
  | "$BIN" mcp > mcp_extras.jsonl
python3 - <<'PY'
import json, struct
def dims(p):
    with open(p, 'rb') as f:
        d = f.read(24)
    assert d[:8] == b'\x89PNG\r\n\x1a\n', p
    return struct.unpack('>II', d[16:24])
obs = json.load(open('obs.json'))
assert obs['ok'] and obs['command'] == 'observe' and obs['alerts'] == 0 and obs['nodes'] == 8, obs
assert obs['inspect'] == 'out/inspect.json', obs
assert json.load(open('out/inspect.json'))['version'] == 1
assert len(obs['screenshots']) == 2, obs
n1 = json.load(open('node1.json'))
assert n1['mode'] == 'node' and n1['node'] == 't_title' and n1['screenshots'] == ['out/render/t_title.png'], n1
w1, h1 = dims('node_s1.png')
n2 = json.load(open('node2.json'))
assert n2['scale'] == 2, n2
w2, h2 = dims('node_s2.png')
assert w2 >= w1 * 2 - 2 and h2 >= h1 * 2 - 2, (w1, h1, w2, h2)
r = json.load(open('reg.json'))
assert r['mode'] == 'region' and r['region'] == '0,0,100,80' and r['screenshots'] == ['out/render/region.png'], r
assert dims('reg1.png') == (100, 80)
rp = json.load(open('regp.json'))
assert rp['mode'] == 'region' and rp['screenshots'] == ['out/render/region.png'], rp
assert dims('regp.png') == (40, 30)
lines = [json.loads(l) for l in open('mcp_extras.jsonl')]
tools = [t['name'] for t in lines[0]['result']['tools']]
assert len(tools) == 24 and 'observe' in tools and 'list_templates' in tools and 'export_video' in tools, tools
for ln in lines[1:]:
    assert ln['result']['isError'] is False, ln
    assert '"ok":true' in ln['result']['content'][0]['text'], ln
print('ok: observe, render node/region/scale and MCP')
PY
echo "== F3: serve HTTP"
cp -r "$ROOT/fixtures/demo" "$WORK/serve"
cd "$WORK/serve"
"$BIN" render --json >/dev/null
PORT="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')"
export PORT
"$BIN" serve --port "$PORT" --json > serve.log 2>&1 &
SERVER_PID=$!
python3 - <<'PY'
import json, os, socket, subprocess, time, urllib.request, urllib.error
port = int(os.environ['PORT'])
base = 'http://127.0.0.1:%d' % port

def get(path):
    r = urllib.request.urlopen(base + path, timeout=5)
    return r.status, r.headers, r.read()

ready = False
for _ in range(50):
    try:
        get('/__state')
        ready = True
        break
    except Exception:
        time.sleep(0.1)
assert ready, 'the server did not respond'

st, h, body = get('/')
html = body.decode()
assert st == 200 and 'no-store' in (h.get('Cache-Control') or ''), h
assert 'location.reload' in html and '/__state' in html, 'auto-reload is missing'
assert '/assets/logo.png' in html

st, h, body = get('/__state')
assert st == 200 and 'application/json' in (h.get('Content-Type') or '')
s1 = json.loads(body)
assert isinstance(s1.get('rev'), str) and len(s1['rev']) == 16, s1

st, h, body = get('/assets/logo.png')
assert st == 200 and body[:4] == b'\x89PNG' and h.get('Content-Type') == 'image/png'
st, h, body = get('/render/index.png')
assert st == 200 and body[:4] == b'\x89PNG'

# Changing the doc changes the revision used by auto-reload.
subprocess.run([os.environ['BIN'], 'token', 'set', 'color.accent', '#112233', '--json'],
               check=True, capture_output=True)
st, h, body = get('/__state')
s2 = json.loads(body)
assert s2['rev'] != s1['rev'], (s1, s2)

# Built-in editor: panel, POST editing, undo/redo.
st, h, body = get('/')
html = body.decode()
assert 'bf-panel' in html and '/__edit' in html and '/__doc' in html, 'editor is missing from the viewer'

def post(path, payload):
    data = json.dumps(payload).encode()
    req = urllib.request.Request(base + path, data=data, headers={'Content-Type': 'application/json'})
    try:
        r = urllib.request.urlopen(req, timeout=5)
        return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()

st, h, body = get('/__state')
u0 = json.loads(body).get('undo', 0)
st, body = post('/__edit', {'ops': [{'op': 'update', 'id': 'f_home', 'patch': {'radius': 9}}]})
assert st == 200 and json.loads(body)['ok'], (st, body)
st, h, body = get('/__doc')
assert json.loads(body)['pages'][0]['children'][0]['radius'] == 9
st, body = post('/__edit', {'ops': [{'op': 'update', 'id': 'nope', 'patch': {'w': 1}}]})
assert st == 400 and not json.loads(body)['ok'], (st, body)
st, h, body = get('/__state')
s2b = json.loads(body)
assert s2b.get('undo') == u0 + 1, (u0, s2b)
st, body = post('/__undo', {})
assert st == 200, (st, body)
st, h, body = get('/__doc')
assert json.loads(body)['pages'][0]['children'][0].get('radius', 0) == 0
st, h, body = get('/__state')
s2c = json.loads(body)
assert s2c.get('undo') == u0 and s2c.get('redo') == 1, (u0, s2c)
st, body = post('/__redo', {})
assert st == 200, (st, body)
st, h, body = get('/__doc')
assert json.loads(body)['pages'][0]['children'][0]['radius'] == 9
st, h, body = get('/__state')
s3 = json.loads(body)
assert s3.get('undo') == u0 + 1 and s3.get('redo') == 0, s3
print('ok: built-in viewer editor (edit, undo, redo)')

# Layers and drag: move, duplicate, remove operations and validations.
st, h, body = get('/')
html = body.decode()
assert 'bf-layers' in html and 'bf-up' in html and 'bf-dup' in html and 'bf-del' in html and 'pointerdown' in html

st, body = post('/__edit', {'ops': [{'op': 'move', 'id': 't_title', 'parent': 'f_home', 'index': 2}]})
assert st == 200 and json.loads(body)['ok'], (st, body)
st, h, body = get('/__doc')
kids = json.loads(body)['pages'][0]['children'][0]['children']
assert [c['id'] for c in kids] == ['t_sub', 'i_logo', 't_title', 'r_bar'], [c['id'] for c in kids]
st, body = post('/__edit', {'ops': [{'op': 'move', 'id': 't_title', 'parent': 'f_home', 'index': 0}]})
assert st == 200, (st, body)
st, h, body = get('/__doc')
kids = json.loads(body)['pages'][0]['children'][0]['children']
assert [c['id'] for c in kids] == ['t_title', 't_sub', 'i_logo', 'r_bar']
st, body = post('/__edit', {'ops': [{'op': 'move', 'id': 'f_home', 'parent': 'f_home', 'index': 0}]})
assert st == 400 and not json.loads(body)['ok'], (st, body)
st, body = post('/__edit', {'ops': [{'op': 'move', 'id': 't_title', 'parent': 't_sub', 'index': 0}]})
assert st == 400 and not json.loads(body)['ok'], (st, body)
st, body = post('/__edit', {'ops': [{'op': 'duplicate', 'id': 'f_home'}]})
assert st == 200 and json.loads(body)['ok'], (st, body)
st, h, body = get('/__doc')
doc = json.loads(body)
assert [c['id'] for c in doc['pages'][0]['children']] == ['f_home', 'f_home_1', 'f_mobile']
copy = doc['pages'][0]['children'][1]
assert [c['id'] for c in copy['children']] == ['t_title_1', 't_sub_1', 'i_logo_1', 'r_bar_1']
assert sum(len(p['children']) for p in doc['pages']) == 3 and copy['children'][0]['text']
st, body = post('/__edit', {'ops': [{'op': 'remove', 'id': 'f_home_1'}]})
assert st == 200, (st, body)
st, h, body = get('/__doc')
doc = json.loads(body)
assert [c['id'] for c in doc['pages'][0]['children']] == ['f_home', 'f_mobile']
print('ok: layers (move, duplicate, remove and validations)')

try:
    get('/no-such')
    raise AssertionError('expected 404')
except urllib.error.HTTPError as e:
    assert e.code == 404, e.code

def raw(path):
    s = socket.create_connection(('127.0.0.1', port), timeout=5)
    s.sendall(('GET %s HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n' % path).encode())
    data = b''
    while True:
        chunk = s.recv(4096)
        if not chunk:
            break
        data += chunk
    s.close()
    return data.split(b'\r\n', 1)[0]

assert raw('/assets/../doc.json') == b'HTTP/1.1 403 Forbidden'
assert raw('/assets/..%2fdoc.json') == b'HTTP/1.1 403 Forbidden'
print('ok: serve, auto-reload, assets, render and path guard')
PY
kill "$SERVER_PID" 2>/dev/null || true
wait "$SERVER_PID" 2>/dev/null || true
SERVER_PID=""

echo "== F4: terrenos fixture (v3, fonts, styles, icons and golden)"
cp -r "$ROOT/fixtures/terrenos" "$WORK/terrenos"
cd "$WORK/terrenos"
"$BIN" doc validate --json | grep -q '"ok":true.*"valid":true.*"nodes":57'
"$BIN" lint --json > lint.json
python3 - <<'PY'
import json
d = json.load(open('lint.json'))
assert d['ok'] and d['clean'] is False and d['count'] == 24, d
assert {i['kind'] for i in d['issues']} == {'contrast'}, d
print('ok: terrenos lint = 24 contrast (real palette, expected)')
PY
"$BIN" render --json | grep -q '"ok":true'
"$BIN" inspect --json >/dev/null
python3 - <<'PY'
import json
d = json.load(open('out/inspect.json'))
assert len(d['alerts']) == 1, d['alerts']
a = d['alerts'][0]
assert a['id'] == 'cinta' and a['kind'] == 'overflow_x', a
print('ok: single alert = cinta overflow_x (clipped ticker, expected)')
PY
cmp out/render/index.html golden/index.html
python3 - <<'PY'
import json
a = json.load(open('out/inspect.json'))
g = json.load(open('golden/inspect.json'))
assert a == g, 'inspect does not match the golden'
assert len(a['pages'][0]['nodes']) == 57, len(a['pages'][0]['nodes'])
print('ok: HTML and inspect match the golden (57 nodes)')
PY
if cmp -s out/render/p_desktop.png golden/p_desktop.png; then
    echo "ok: PNG identical to golden"
else
    "$BIN" diff golden/p_desktop.png out/render/p_desktop.png --json | grep -q '"pixels":0' \
        || { echo "PNG differs from golden"; exit 1; }
    echo "ok: PNG matches golden (0 px difference)"
fi
"$BIN" snapshot base --json | grep -q '"ok":true.*"name":"base"'
"$BIN" verify base --json | grep -q '"match":true.*"doc_changes":0.*"inspect_match":true'
# Canonical save keeps version 3 unchanged.
H1="$(sha256sum doc.json | cut -d' ' -f1)"
"$BIN" node update brand_dot '{}' --json >/dev/null
H2="$(sha256sum doc.json | cut -d' ' -f1)"
[ "$H1" = "$H2" ] || { echo "terrenos doc.json is not deterministic"; exit 1; }
grep -q '"version": 4' doc.json
echo "ok: snapshot/verify and deterministic v3 in terrenos"

echo "== F5: PDF/SVG/film export, templates, icons and MCP"
"$BIN" template list --json > tpl.json
python3 - <<'PY'
import json
d = json.load(open('tpl.json'))
names = [t['name'] for t in d['templates']]
assert d['ok'] and names == ['blank', 'landing', 'slide', 'deck', 'poster', 'social', 'a4'], d
assert d['templates'][1]['width'] == 1440 and d['templates'][2]['height'] == 1080, d
kinds = {t['name']: t['kind'] for t in d['templates']}
assert kinds == {'blank': 'base', 'landing': 'web', 'slide': 'presentation', 'deck': 'presentation',
                 'poster': 'print', 'social': 'print', 'a4': 'print'}, kinds
assert {t['name']: t['pages'] for t in d['templates']}['deck'] == 3, d
print('ok: template list returns blank, landing, slide, deck, poster, social and a4')
PY
# SVG export of the terrenos fixture: texts, image, inline icons and cinta clip.
"$BIN" export --svg svg-out --json > svg.json
python3 - <<'PY'
import json, os
j = json.load(open('svg.json'))
assert j['ok'] and j['target'] == 'svg' and j['files'] == ['svg-out/p_desktop.svg'], j
assert os.path.exists('svg-out/p_desktop.svg') and os.path.exists('svg-out/assets/icons/wa.svg')
s = open('svg-out/p_desktop.svg').read()
assert '<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="950"' in s, s[:160]
assert s.count('<text') == 43 and s.count('<tspan') == 46, (s.count('<text'), s.count('<tspan'))
assert s.count('<image') == 1 and s.count('<svg x=') == 3, (s.count('<image'), s.count('<svg x='))
assert 'data-id="cta_icon"' in s and 'fill="rgb(244, 239, 227)"' in s
assert 'clip-path="url(#c_' in s and '<filter id="fs_card_bg"' in s
assert 'Uno en San José de los Arroyos' in s and 'TODO AMURALLADO' in s
print('ok: native SVG with per-line text, image, inline icons, clips and shadow')
PY
# PDF export of the fixture: one page and %PDF header.
"$BIN" export --pdf pdf-out --json > pdf.json
python3 - <<'PY'
import json
j = json.load(open('pdf.json'))
assert j['ok'] and j['target'] == 'pdf' and j['files'] == ['pdf-out/p_desktop.pdf'], j
b = open('pdf-out/p_desktop.pdf', 'rb').read()
assert b[:5] == b'%PDF-' and len(b) > 10000, (b[:8], len(b))
print('ok: single-page PDF generated with Blood Browser')
PY
# Film of the fixture: static HyperFrames-style composition.
"$BIN" export --film film-out --page p_desktop --duration 3 --json > film.json
python3 - <<'PY'
import json
j = json.load(open('film.json'))
assert j['ok'] and j['target'] == 'film' and j['duration'] == 3 and j['files'] == ['film-out/index.html'], j
h = open('film-out/index.html').read()
assert 'data-composition-id="main"' in h and 'data-width="1440" data-height="950" data-duration="3"' in h, h[:500]
assert h.count('class="clip"') == 1 and 'data-start="0" data-duration="3"' in h
print('ok: film exported with one clip per page and duration')
PY
# Templates: init --template slide uses ellipse and letter_spacing; clean lint.
"$BIN" init "$WORK/tpl-slide" --template slide --json | grep -q '"ok":true.*"template":"slide"'
"$BIN" init "$WORK/tpl-landing" --template landing --json | grep -q '"ok":true.*"template":"landing"'
cd "$WORK/tpl-slide"
"$BIN" doc validate --json | grep -q '"ok":true.*"valid":true.*"nodes":29'
"$BIN" lint --json | grep -q '"clean":true'
"$BIN" export --svg s --json >/dev/null
python3 - <<'PY'
s = open('s/p_1.svg').read()
assert 'width="1920" height="1080"' in s and '<ellipse' in s
assert 'letter-spacing="3.8"' in s and 'letter-spacing="-10.56"' in s
print('ok: slide template validates and exports ellipse/letter_spacing')
PY
"$BIN" export --film film-slide --duration 2 --json >/dev/null
if command -v bloodmotion >/dev/null 2>&1; then
    out="$(bloodmotion check film-slide 2>&1 || true)"
    echo "$out" | grep -qx ok || { echo "$out" | tail -5; echo "bloodmotion check failed on slide"; exit 1; }
    echo "ok: bloodmotion check accepts the template film (static)"
fi
cd "$WORK/tpl-landing"
"$BIN" lint --json | grep -q '"clean":true'
"$BIN" export --pdf p --json >/dev/null
[ -s p/p_1.pdf ] || { echo "missing landing PDF"; exit 1; }
# MCP: the 4 new tools.
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"list_templates","arguments":{}}}' \
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"export_svg","arguments":{"dir":"mcp-svg"}}}' \
  '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"export_pdf","arguments":{"dir":"mcp-pdf","page":"p_1"}}}' \
  '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"export_film","arguments":{"dir":"mcp-film","duration":4}}}' \
  | "$BIN" mcp > mcp_f5.jsonl
python3 - <<'PY'
import json, os
lines = [json.loads(l) for l in open('mcp_f5.jsonl')]
tools = [t['name'] for t in lines[0]['result']['tools']]
assert len(tools) == 24, tools
for name in ('export_pdf', 'export_svg', 'export_film', 'list_templates'):
    assert name in tools, name
for ln in lines[1:]:
    assert ln['result']['isError'] is False, ln
tpl = json.loads(lines[1]['result']['content'][0]['text'])
assert [t['name'] for t in tpl['templates']] == ['blank', 'landing', 'slide', 'deck', 'poster', 'social', 'a4'], tpl
assert os.path.exists('mcp-svg/p_1.svg') and os.path.exists('mcp-pdf/p_1.pdf') and os.path.exists('mcp-film/index.html')
print('ok: MCP with export_pdf, export_svg, export_film and list_templates')
PY

echo "== F6: v4 schema, fidelity, animation, video and shared renderer"
"$BIN" init "$WORK/tpl-poster" --template poster --json | grep -q '"ok":true.*"template":"poster"'
cd "$WORK/tpl-poster"
"$BIN" doc validate --json | grep -q '"ok":true.*"valid":true.*"nodes":67'
"$BIN" lint --json | grep -q '"clean":true'
python3 - <<'PY'
import json
d = json.load(open('doc.json'))
assert d['version'] == 4, d['version']
text = open('doc.json').read()
for needle in ('"w": 1080', '"size": 112.5', '"radius": 28', '"type": "path"', 'linear-gradient(135deg',
               '"animations"', '"property": "opacity"', '"keys": [0.82, 1]', '"duration": 0.7'):
    assert needle in text, (needle, text[:400])
print('ok: v4 doc with decimals, gradient, path and timeline')
PY
"$BIN" render --json >/dev/null
"$BIN" inspect --json | grep -q '"alerts":0'
"$BIN" export --svg svg-out --json > svg4.json
"$BIN" export --pdf pdf-out --json > pdf4.json
"$BIN" export --film film-out --duration 2 --json > film4.json
python3 - <<'PY'
import json
sv = open('svg-out/p_1.svg').read()
assert '<linearGradient id="g_sun"' in sv and '<path d="M 0 44 C 60 14, 130 4, 200 24 C 260 40, 320 38, 390 16 L 390 96 L 0 96 Z' in sv, sv[:900]
assert 'transform="translate(690 998)"' in sv and '<ellipse cx="872" cy="886" rx="192" ry="192" fill="url(#g_sun)"/>' in sv
pj = json.load(open('pdf4.json'))
assert pj['ok'] and open('pdf-out/p_1.pdf', 'rb').read(5) == b'%PDF-'
fj = json.load(open('film4.json'))
assert fj['ok'] and fj['duration'] == 2, fj
h = open('film-out/index.html').read()
assert 'window.__timelines' in h and '"property":"opacity"' in h and 'data-duration="2"' in h, h[-1200:]
print('ok: SVG with gradient, decimals and curve, PDF and animated film')
PY
if command -v bloodmotion >/dev/null 2>&1; then
    bloodmotion check film-out --json > bm4.json
    python3 - <<'PY'
import json
d = json.load(open('bm4.json'))
assert d['ok'] and d['supported'] and not d['warnings'], d['warnings']
print('ok: bloodmotion check accepts the film with real motion')
PY
    bloodmotion snapshot film-out --at 0.15,1.4 --json > snap4.json
    SNAP="$(python3 -c 'import json; print(json.load(open("snap4.json"))["outputDir"])')"
    f0="$(ls "$SNAP"/frame-*.png | head -1)"
    f1="$(ls "$SNAP"/frame-*.png | tail -1)"
    "$BIN" diff "$f0" "$f1" --json | grep -q '"has_diff":true'
    echo "ok: the animation changes between frames"
    "$BIN" export --video video.mp4 --duration 1 --fps 10 --quality draft --json > video4.json
    python3 - <<'PY'
import json
j = json.load(open('video4.json'))
assert j['ok'] and j['target'] == 'video' and j['fps'] == 10 and j['quality'] == 'draft', j
b = open('video.mp4', 'rb').read()
assert len(b) > 10000 and b[4:8] == b'ftyp', (len(b), b[:12])
print('ok: export --video generated MP4 with bloodmotion (' + str(len(b)) + ' B)')
PY
fi
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"export_video","arguments":{"file":"mcp.mp4","duration":1,"fps":8,"quality":"draft"}}}' \
  | "$BIN" mcp > mcp_f6.jsonl
python3 - <<'PY'
import json, os
lines = [json.loads(l) for l in open('mcp_f6.jsonl')]
tools = [t['name'] for t in lines[0]['result']['tools']]
assert len(tools) == 24 and 'export_video' in tools, tools
txt = lines[1]['result']['content'][0]['text']
assert lines[1]['result']['isError'] is False, txt
j = json.loads(txt)
assert j['target'] == 'video' and os.path.getsize('mcp.mp4') > 10000, j
print('ok: MCP export_video')
PY

echo "== F6: shared renderer (BLOODFRAME_RENDERER)"
cp -r "$ROOT/fixtures/demo" "$WORK/pool"
cd "$WORK/pool"
"$BIN" observe --json > one.json
cp out/render/index.png one-index.png
cp out/render/p_1.png one-p1.png
cp out/inspect.json one-inspect.json
"$BIN" render --node t_title --scale 2 --json > one-node.json
cp out/render/t_title.png one-node.png
POOL_PORT="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')"
export POOL_PORT
blood-browser serve --port "$POOL_PORT" --workers 1 > pool-serve.log 2>&1 &
POOL_PID=$!
python3 - <<'PY'
import os, time, urllib.request
url = 'http://127.0.0.1:%s/ready' % os.environ['POOL_PORT']
for _ in range(100):
    try:
        urllib.request.urlopen(url, timeout=1).read()
        break
    except Exception:
        time.sleep(0.05)
else:
    raise SystemExit('the shared renderer did not start')
PY
export BLOODFRAME_RENDERER="http://127.0.0.1:$POOL_PORT"
"$BIN" observe --json > pool.json
cp out/render/index.png pool-index.png
cp out/render/p_1.png pool-p1.png
cp out/inspect.json pool-inspect.json
"$BIN" render --node t_title --scale 2 --json > pool-node.json
"$BIN" diff one-index.png pool-index.png --json | grep -q '"pixels":0'
"$BIN" diff one-p1.png pool-p1.png --json | grep -q '"pixels":0'
"$BIN" diff one-node.png out/render/t_title.png --json | grep -q '"pixels":0'
cmp one-inspect.json pool-inspect.json
unset BLOODFRAME_RENDERER
kill "$POOL_PID" 2>/dev/null || true
wait "$POOL_PID" 2>/dev/null || true
POOL_PID=""
echo "ok: shared renderer returns PNG and inspect identical to subprocess mode"

echo "== F7: general scope (web, presentation, poster and print)"
# deck: 3-page presentation; film, PDF and SVG per page.
"$BIN" init "$WORK/tpl-deck" --template deck --json | grep -q '"ok":true.*"template":"deck"'
cd "$WORK/tpl-deck"
"$BIN" doc validate --json | grep -q '"ok":true.*"valid":true.*"pages":3.*"nodes":108'
"$BIN" lint --json | grep -q '"clean":true'
"$BIN" render --json >/dev/null
"$BIN" inspect --json | grep -q '"ok":true.*"alerts":0'
"$BIN" export --svg svg --json > svg.json
"$BIN" export --pdf pdf --json > pdf.json
"$BIN" export --film film --duration 2 --json > film.json
python3 - <<'PY'
import json, os
sv = json.load(open('svg.json'))
assert sv['files'] == ['svg/p_1.svg', 'svg/p_2.svg', 'svg/p_3.svg'], sv
assert all(os.path.getsize(f) > 1000 for f in sv['files'])
pj = json.load(open('pdf.json'))
assert pj['files'] == ['pdf/p_1.pdf', 'pdf/p_2.pdf', 'pdf/p_3.pdf'], pj
assert all(open(f, 'rb').read(5) == b'%PDF-' for f in pj['files'])
h = open('film/index.html').read()
assert h.count('class="clip"') == 3, h.count('class="clip"')
assert 'data-start="0" data-duration="2"' in h and 'data-start="4" data-duration="2"' in h
print('ok: 3-page presentation exports SVG, PDF and film with clips')
PY
# social and a4: poster formats with clean render and printable export.
for t in social a4; do
    "$BIN" init "$WORK/tpl-$t" --template "$t" --json | grep -q '"ok":true.*"template":"'"$t"'"'
    cd "$WORK/tpl-$t"
    "$BIN" doc validate --json | grep -q '"ok":true.*"valid":true'
    "$BIN" lint --json | grep -q '"clean":true'
    "$BIN" render --json >/dev/null
    "$BIN" inspect --json | grep -q '"ok":true.*"alerts":0'
    "$BIN" export --svg svg --json >/dev/null
    "$BIN" export --pdf pdf --json >/dev/null
    [ -s "svg/p_1.svg" ] && [ -s "pdf/p_1.pdf" ] || { echo "missing outputs for $t"; exit 1; }
done
python3 - <<'PY'
import os
for name, w, h in (('social', 1080, 1080), ('a4', 1240, 1754)):
    base = os.path.join(os.environ['WORK'], 'tpl-' + name)
    svg = open(os.path.join(base, 'svg/p_1.svg')).read()
    assert ('width="%d" height="%d"' % (w, h)) in svg, (name, svg[:160])
    pdf = open(os.path.join(base, 'pdf/p_1.pdf'), 'rb').read()
    assert pdf[:5] == b'%PDF-', name
print('ok: social poster 1080x1080 and A4 poster 1240x1754 export SVG and PDF')
PY

echo "ok: full integration"
