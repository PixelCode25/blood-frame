#!/usr/bin/env bash
# Prueba de integración de Lienzo: compila la CLI, corre el fixture demo y
# verifica validate, render, inspect, alertas y determinismo del JSON.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
export TMPDIR="${TMPDIR:-$HOME/.cache/lienzo-tmp}"
mkdir -p "$TMPDIR"
WORK="$(mktemp -d "${TMPDIR%/}/lienzo-it.XXXXXX")"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

BIN="$WORK/lienzo"
echo "== build"
blood build -o "$BIN" 2>&1 | tail -1

echo "== fixtures/demo: flujo base"
cp -r "$ROOT/fixtures/demo" "$WORK/demo"
cd "$WORK/demo"
BEFORE="$(sha256sum doc.json | cut -d' ' -f1)"
"$BIN" doc validate --json | grep -q '"ok":true.*"nodes":8'
"$BIN" render --json | grep -q '"ok":true'
"$BIN" inspect --json | grep -q '"ok":true.*"alerts":0'
# Un update sin cambios no debe alterar el JSON canónico.
"$BIN" node update f_home '{"fill":"$color.bg"}' --json >/dev/null
AFTER="$(sha256sum doc.json | cut -d' ' -f1)"
[ "$BEFORE" = "$AFTER" ] || { echo "doc.json no es determinista"; exit 1; }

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
print('ok: cajas, alerts y PNG del fixture')
PY

echo "== alertas forzadas"
cp -r "$ROOT/fixtures/demo" "$WORK/bad"
cd "$WORK/bad"
"$BIN" node add p_1 '{"id":"f_tight","type":"frame","w":60,"h":40,"layout":{"mode":"stack","dir":"row","pad":4}}' --json >/dev/null
"$BIN" node add f_tight '{"id":"r_wide","type":"rect","w":200,"h":30,"fill":"#223344"}' --json >/dev/null
"$BIN" node add p_1 '{"id":"t_empty","type":"text","text":"","size":16,"color":"#000000"}' --json >/dev/null
"$BIN" node add p_1 '{"id":"i_missing","type":"image","w":32,"h":32,"src":"no-existe.png","fit":"cover"}' --json >/dev/null
"$BIN" inspect --json | grep -q '"ok":true'
python3 - <<'PY'
import json
d = json.load(open('out/inspect.json'))
kinds = sorted(a['kind'] for a in d['alerts'])
assert kinds == ['empty_text', 'image_missing', 'overflow_x'], kinds
nodes = {n['id']: n for n in d['pages'][0]['nodes']}
assert 'overflow' in nodes['f_tight']['alerts'], nodes['f_tight']
assert nodes['f_tight']['overflow'] == {'x': True, 'y': False}, nodes['f_tight']
print('ok: alertas esperadas', kinds)
PY

echo "ok: integración completa"
