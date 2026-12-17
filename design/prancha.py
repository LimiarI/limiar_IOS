# Gera a prancha com todas as telas do protótipo. Uso: python3 design/prancha.py [claro|escuro]
import re, sys, json, os
from playwright.sync_api import sync_playwright
AQUI = os.path.dirname(os.path.abspath(__file__))
tema = sys.argv[1] if len(sys.argv) > 1 else 'claro'
src = open(f'{AQUI}/project/Main.dc.html').read()
corpo = re.search(r'<x-dc>\n(.*?)\n</x-dc>', src, re.S).group(1)
css = re.search(r'<style>(.*?)</style>', corpo, re.S).group(1)
tpl = corpo.split('</helmet>', 1)[1]
js = re.search(r'data-dc-script[^>]*>(.*?)</script>', src, re.S).group(1)
props = json.loads(re.search(r"data-props='(.*?)'>", src, re.S).group(1))
telas = props['inicio']['options']
NOMES = {}
g = open(f'{AQUI}/gerar.py').read()
m = re.search(r'^NOMES = (\{.*\})$', g, re.M)
NOMES = eval(m.group(1))
GRUPOS = eval(re.search(r'^GRUPOS = (\[.*\])$', g, re.M).group(1))
html = f'''<!doctype html><meta charset="utf-8"><style>{css}
body{{margin:0;background:#E9EEEC;font-family:Inter,system-ui,sans-serif}}
#prancha{{padding:90px 80px 80px;width:max-content}}
h1.t{{font:800 64px Inter,system-ui;margin:0 0 6px;color:#11241F}}
p.s{{font:500 28px Inter,system-ui;margin:0 0 50px;color:#52665F}}
h2.g{{font:800 34px Inter,system-ui;margin:60px 0 24px;color:#0E6B62;letter-spacing:-.3px}}
.linha{{display:flex;gap:44px;flex-wrap:nowrap}}
.q{{display:flex;flex-direction:column;gap:14px;align-items:center}}
.q > span{{font:700 24px Inter,system-ui;color:#11241F}}
.q .moldura{{width:390px;height:844px;border-radius:44px;overflow:hidden;box-shadow:0 18px 50px rgba(17,36,31,.22);border:1px solid rgba(0,0,0,.08);position:relative}}
.corpo>*,.festa i{{animation:none!important}}*{{animation:none!important}}
</style><div id="prancha"></div>
<script>
class DCLogic {{ constructor(p){{this.props=p||{{}};this.state={{}};}} setState(o){{Object.assign(this.state,o)}} forceUpdate(){{}} }}
{js}
const TPL = {json.dumps(tpl)};
const GRUPOS = {json.dumps(GRUPOS)};
const NOMES = {json.dumps(NOMES)};
const TEMA = {json.dumps(tema)};
function get(escopo, expr){{ let v = escopo; for (const k of expr.trim().split('.')) {{ if (v == null) return ''; v = v[k]; }} return v; }}
function sub(str, escopo){{ return str.replace(/\\{{\\{{\\s*([^}}]+?)\\s*\\}}\\}}/g, (_, e) => {{ const v = get(escopo, e); return typeof v === 'function' || v == null ? '' : String(v); }}); }}
function render(no, escopo, pai){{
  if (no.nodeType === 3) {{ pai.appendChild(document.createTextNode(sub(no.textContent, escopo))); return; }}
  if (no.nodeType !== 1) return;
  const tag = no.tagName.toLowerCase();
  if (tag === 'sc-if') {{ const e = no.getAttribute('value').replace(/[{{}}]/g, ''); const v = get(escopo, e); if (v && v !== 'false') no.childNodes.forEach(c => render(c, escopo, pai)); return; }}
  if (tag === 'sc-for') {{ const e = no.getAttribute('list').replace(/[{{}}]/g, ''); const lista = get(escopo, e) || []; const nome = no.getAttribute('as'); lista.forEach(item => no.childNodes.forEach(c => render(c, Object.assign(Object.create(escopo), {{[nome]: item}}), pai))); return; }}
  const el = document.createElement(tag === 'svg' || no.namespaceURI.includes('svg') ? 'div' : tag);
  const novo = no.namespaceURI.includes('svg') ? document.createElementNS(no.namespaceURI, tag) : el;
  for (const a of no.attributes) {{ if (/^on/i.test(a.name)) continue; novo.setAttribute(a.name, sub(a.value, escopo)); }}
  no.childNodes.forEach(c => render(c, escopo, novo));
  pai.appendChild(novo);
}}
function tela(k, tm, marca){{
  const c = new Component({{inicio: k, tema: tm, marca: marca || 'mare'}});
  try {{ c.componentDidMount && c.componentDidMount(); }} catch (e) {{}}
  const vals = c.renderVals();
  try {{ c.componentWillUnmount && c.componentWillUnmount(); }} catch (e) {{}}
  const raiz = new DOMParser().parseFromString('<body>' + TPL + '</body>', 'text/html').body;
  const alvo = document.createElement('div'); alvo.className = 'moldura';
  raiz.childNodes.forEach(n => render(n, vals, alvo));
  return alvo;
}}
const P = document.getElementById('prancha');
P.innerHTML = '<h1 class="t">Limiar — todas as telas</h1><p class="s">Protótipo alinhado ao app 1.1.x · tema ' + TEMA + '</p>';
for (const [gn, ks] of GRUPOS) {{
  const h = document.createElement('h2'); h.className = 'g'; h.textContent = gn; P.appendChild(h);
  const l = document.createElement('div'); l.className = 'linha'; P.appendChild(l);
  for (const k of ks) {{ const q = document.createElement('div'); q.className = 'q'; q.dataset.k = k; q.appendChild(tela(k, TEMA)); const s = document.createElement('span'); s.textContent = NOMES[k] || k; q.appendChild(s); l.appendChild(q); }}
}}
document.body.dataset.pronto = '1';
</script>'''
open('/tmp/prancha.html', 'w').write(html)
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
    pg = b.new_page(viewport={'width': 3600, 'height': 2000}, device_scale_factor=2)
    pg.on('pageerror', lambda e: print('ERRO', e))
    pg.on('console', lambda m: print('LOG', m.text) if m.type == 'error' else None)
    pg.goto('file:///tmp/prancha.html'); pg.wait_for_selector('body[data-pronto]')
    pg.wait_for_timeout(500)
    pg.locator('#prancha').screenshot(path=f'/tmp/prancha-{tema}.png')
    for k in os.environ.get('CHAVES', '').split(','):
        if k: pg.locator(f'.q[data-k="{k}"] .moldura').screenshot(path=f'/tmp/{os.environ.get("ROTULO","x")}-{k}.png')
    b.close()
print('ok')
