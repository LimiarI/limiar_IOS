# Gera o quadro de identidade visual. Uso: python3 design/identidade.py
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'identidade')
FONT = '<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Sora:wght@600;700&family=Manrope:wght@700;800&family=Outfit:wght@500;600&family=Space+Grotesk:wght@600;700&display=swap" rel="stylesheet">'

# marcas em 100x100: (cor do traço, cor do destaque, espessura)
def onda(t, a, w=7): return f'<path d="M8 50C13 12 25 12 31 50S45 78 51 50S61 36 67 50" stroke="{t}" stroke-width="{w}"/><path d="M67 50H92" stroke="{a}" stroke-width="{w}"/>'
def portal(t, a, w=7): return f'<path d="M27 82V46a23 23 0 0 1 46 0V82" stroke="{t}" stroke-width="{w}"/><path d="M12 82H88" stroke="{t}" stroke-width="{w}"/><circle cx="50" cy="54" r="10" fill="{a}" stroke="none"/>'
def aurora(t, a, w=7): return f'<path d="M22 60a28 28 0 0 1 56 0Z" fill="{a}" stroke="none"/><path d="M10 60H90M26 73H74M41 86H59" stroke="{t}" stroke-width="{w}"/>'
def passo(t, a, w=9): return f'<path d="M30 15V68Q30 81 43 81H84" stroke="{t}" stroke-width="{w}"/><circle cx="62" cy="53" r="10" fill="{a}" stroke="none"/>'
def marca(f, px, t, a, w=None): return f'<svg viewBox="0 0 100 100" width="{px}" height="{px}" fill="none" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="flex:none">{f(t, a) if w is None else f(t, a, w)}</svg>'
def icone(f, px, bg, t, a, w=None): return f'<span style="width:{px}px;height:{px}px;border-radius:{round(px*.225)}px;background:{bg};display:flex;align-items:center;justify-content:center;flex:none">{marca(f, round(px*.76), t, a, w)}</span>'

DIRS = [
 dict(k='mare', letra='A', nome='Maré', f=onda, fonte='Sora', palavra='limiar', frase='A vontade sobe. E passa.',
      ideia='A onda que você já viu, redesenhada: um traço só, que começa alta, perde força e vira linha calma. É a vontade passando.',
      pri='#0E6B62', escuro='#0A1F1C', claro='#F1F7F5', ac='#F2A516', sos='#FF6F4E', onsos='#2B0D05',
      cores=[('Verde-mar','#0E6B62','Calma sem parecer hospital. Continua o que você já viu.'),('Noite verde','#0A1F1C','Tema escuro, confortável à noite.'),('Névoa','#F1F7F5','Fundo claro, descansa a vista.'),('Âmbar','#F2A516','Conquista e ofensiva.'),('Coral','#FF6F4E','Só no SOS: chama sem punir.')],
      forte='Explica o app sozinha e já está no protótipo.', fraco='Traço fino perde força no tamanho pequeno. Verde é comum em apps de saúde.'),
 dict(k='portal', letra='B', nome='Portal', f=portal, fonte='Manrope', palavra='limiar', frase='Do outro lado, você.',
      ideia='Limiar é a soleira de uma porta. O arco é a passagem, a linha é o limite e o ponto é você, prestes a atravessar.',
      pri='#35398F', escuro='#111329', claro='#F5F4FB', ac='#FFB547', sos='#FF6B57', onsos='#2E0B06',
      cores=[('Anil','#35398F','Lembra o anoitecer, a hora mais difícil. Pouco usado no tema.'),('Noite','#111329','Tema escuro com cor própria.'),('Lilás claro','#F5F4FB','Fundo claro, suave.'),('Âmbar','#FFB547','A luz do outro lado: progresso.'),('Coral','#FF6B57','Só no SOS.')],
      forte='Nome e desenho dizem a mesma coisa. Lê bem até minúsculo.', fraco='Arco é uma forma usada por outras marcas; precisa do ponto para ter dono.'),
 dict(k='aurora', letra='C', nome='Aurora', f=aurora, fonte='Outfit', palavra='Limiar', frase='Sempre dá para recomeçar.',
      ideia='O limiar entre a noite e o dia. O sol nasce sobre a linha e o reflexo vai se acalmando. Fala de recomeço.',
      pri='#14506B', escuro='#0A1B23', claro='#FFF6EE', ac='#FF9361', sos='#D9432F', onsos='#FFFFFF',
      cores=[('Petróleo','#14506B','Sereno e adulto.'),('Fundo do mar','#0A1B23','Tema escuro.'),('Areia','#FFF6EE','Fundo claro e quente.'),('Pêssego','#FF9361','Nascer do sol: esperança.'),('Brasa','#D9432F','Só no SOS.')],
      forte='A mais acolhedora e otimista.', fraco='Pode parecer app de sono ou meditação.'),
 dict(k='passo', letra='D', nome='Passo', f=passo, fonte='Space Grotesk', palavra='limiar', frase='Um passo de cada vez.',
      ideia='Um L de um traço só, com um ponto à frente: o próximo passo, o próximo dia. A mais tecnológica.',
      pri='#17211F', escuro='#0B0F0E', claro='#F3F5F2', ac='#35D0A0', sos='#FFB020', onsos='#2A1B00',
      cores=[('Grafite','#17211F','Discreto: ninguém adivinha o assunto.'),('Preto verde','#0B0F0E','Tema escuro.'),('Gelo','#F3F5F2','Fundo claro, neutro.'),('Menta','#35D0A0','Energia e avanço, com parcimônia.'),('Amarelo','#FFB020','Só no SOS.')],
      forte='Moderna e discreta na tela do celular.', fraco='A mais fria; a letra sozinha conta menos a história.'),
]

def tela(d):
    bg, tx, mut, ln, card = d['claro'], '#141B1F', '#5B666B', '#DFE4E6', '#FFFFFF'
    return (f'<div style="width:280px;height:580px;border-radius:40px;background:{bg};color:{tx};border:8px solid #101314;box-sizing:content-box;display:flex;flex-direction:column;align-items:center;padding:26px 18px 18px;gap:14px;flex:none;width:244px;height:536px">'
      f'<div style="display:flex;align-items:center;gap:8px;align-self:stretch">{marca(d["f"],28,d["pri"],d["ac"],9)}<span style="font-family:{d["fonte"]};font-weight:700;font-size:19px">{d["palavra"]}</span></div>'
      f'<div style="position:relative;width:180px;height:180px;margin-top:6px"><svg viewBox="0 0 180 180" width="180" height="180" fill="none" stroke-width="12" stroke-linecap="round" style="transform:rotate(-90deg)"><circle cx="90" cy="90" r="82" stroke="{ln}"/><circle cx="90" cy="90" r="82" stroke="{d["pri"]}" stroke-dasharray="515" stroke-dashoffset="100"/></svg>'
      f'<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center"><span style="font-family:{d["fonte"]};font-weight:700;font-size:54px;line-height:1">3</span><span style="font-size:12px;color:{mut}">dias livre</span><span style="font-size:17px;font-weight:700">07:12:00</span></div></div>'
      f'<div style="align-self:stretch;background:{card};border-radius:18px;padding:13px 14px;font-size:13px;display:flex;justify-content:space-between"><span style="color:{mut}">Próxima meta</span><b>4 dias</b></div>'
      f'<div style="align-self:stretch;background:{card};border-radius:18px;padding:13px 14px;font-size:13px;display:flex;justify-content:space-between;align-items:center"><span>Ofensiva</span><span style="background:{d["ac"]};color:#1C1400;border-radius:12px;padding:3px 11px;font-weight:700">9 dias</span></div>'
      f'<div style="flex:1"></div><div style="align-self:stretch;background:{d["sos"]};color:{d["onsos"]};border-radius:28px;height:54px;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:15px">Estou com vontade</div></div>')

def prancha(d):
    sw = ''.join(f'<div style="display:flex;gap:12px;align-items:center"><span style="width:52px;height:52px;border-radius:16px;background:{h};border:1px solid #00000018;flex:none"></span><span style="display:flex;flex-direction:column"><b style="font-size:14px">{n} <span style="font-weight:500;color:#6A7276">{h}</span></b><span style="font-size:13px;line-height:1.4;color:#4A5357">{p}</span></span></div>' for n, h, p in d['cores'])
    tam = ''.join(f'<span style="display:flex;flex-direction:column;align-items:center;gap:6px;font-size:11px;color:#6A7276">{icone(d["f"], px, d["pri"], "#FFFFFF", d["ac"], w)}{r}</span>' for px, r, w in [(96,'loja',None),(60,'tela',None),(40,'busca',9),(29,'ajustes',11)])
    return (f'<div style="width:1200px;height:900px;box-sizing:border-box;padding:40px;background:#FFFFFF;color:#141B1F;font-family:Inter,sans-serif;display:grid;grid-template-columns:400px 380px 1fr;gap:30px">'
      f'<div style="display:flex;flex-direction:column;gap:20px"><div><div style="font-size:14px;font-weight:600;color:{d["pri"]}">Direção {d["letra"]}</div><div style="font-size:40px;font-weight:700;letter-spacing:-1px">{d["nome"]}</div></div>'
      f'<p style="margin:0;font-size:16px;line-height:1.55">{d["ideia"]}</p>'
      f'<div style="background:{d["claro"]};border-radius:24px;height:270px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px">{marca(d["f"],150,d["pri"],d["ac"])}<span style="font-family:{d["fonte"]};font-weight:700;font-size:44px;color:{d["pri"]};letter-spacing:-1px">{d["palavra"]}</span></div>'
      f'<div style="background:{d["escuro"]};border-radius:24px;height:110px;display:flex;align-items:center;justify-content:center;gap:14px">{marca(d["f"],58,"#FFFFFF",d["ac"])}<span style="display:flex;flex-direction:column"><span style="font-family:{d["fonte"]};font-weight:700;font-size:28px;color:#FFFFFF">{d["palavra"]}</span><span style="font-size:13px;color:#C3CBCE">{d["frase"]}</span></span></div>'
      f'<div style="font-size:13px;color:#6A7276">Letra: {d["fonte"]}</div></div>'
      f'<div style="display:flex;flex-direction:column;gap:14px"><b style="font-size:16px">Cores e por quê</b>{sw}<b style="font-size:16px;margin-top:8px">Ícone do app</b><div style="display:flex;gap:18px;align-items:flex-end">{tam}</div><div style="display:flex;gap:12px">{icone(d["f"],72,d["escuro"],"#FFFFFF",d["ac"])}{icone(d["f"],72,d["claro"],d["pri"],d["ac"])}</div>'
      f'<div style="font-size:13.5px;line-height:1.5;border-top:1px solid #E3E7E8;padding-top:12px"><b>Ponto forte:</b> {d["forte"]}<br><b>Ponto fraco:</b> {d["fraco"]}</div></div>'
      f'<div style="display:flex;align-items:center;justify-content:center">{tela(d)}</div></div>')

def resumo():
    cols = ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;background:#F5F7F7;border-radius:24px;padding:24px 14px">{icone(d["f"],150,d["pri"],"#FFFFFF",d["ac"])}<b style="font-size:22px">{d["letra"]} · {d["nome"]}</b><span style="font-size:14px;color:#4A5357;text-align:center">{d["frase"]}</span><div style="display:flex;gap:10px;align-items:center">{icone(d["f"],48,d["pri"],"#FFFFFF",d["ac"],9)}{icone(d["f"],29,d["pri"],"#FFFFFF",d["ac"],11)}</div></div>' for d in DIRS)
    b = DIRS[1]
    return (f'<div style="width:1200px;height:680px;box-sizing:border-box;padding:40px;background:#FFFFFF;color:#141B1F;font-family:Inter,sans-serif;display:flex;flex-direction:column;gap:24px">'
      f'<div><div style="font-size:36px;font-weight:700;letter-spacing:-1px">Limiar: quatro direções</div><div style="font-size:16px;color:#4A5357">Escolha uma, ou misture: a marca de uma com as cores de outra.</div></div>'
      f'<div style="display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:16px">{cols}</div>'
      f'<div style="background:{b["claro"]};border-radius:24px;padding:24px 28px;font-size:16px;line-height:1.6"><b style="font-size:20px;color:{b["pri"]}">Minha recomendação: B, Portal</b><br>É a que traduz o nome: limiar é a passagem. Lê bem no tamanho pequeno e se afasta do verde comum em apps de saúde. A onda da direção A continua dentro do app, na tela de respiração e no SOS.<br><span style="color:#4A5357;font-size:14px">Sobre cores: o que se diz sobre o efeito delas é tendência cultural, não regra científica. Vale o contraste, o conforto e você gostar.</span></div></div>')

def doc(t, body, w, h): return f'<!doctype html>\n<html lang="pt-BR">\n<head>\n<meta charset="utf-8">\n<title>{t}</title>\n<script src="./support.js"></script>\n</head>\n<body>\n<x-dc>\n<helmet>{FONT}<style>body{{margin:0}}</style></helmet>\n{body}\n</x-dc>\n<script type="text/x-dc" data-dc-script data-props=\'{{"$preview":{{"width":{w},"height":{h}}}}}\'>\nclass Component extends DCLogic {{ renderVals() {{ return {{}}; }} }}\n</script>\n</body>\n</html>\n'
os.makedirs(D, exist_ok=True)
open(f'{D}/Main.dc.html','w').write(doc('Limiar: comparação', resumo(), 1200, 680))
boards = {"Main.dc.html":{"x":0,"y":0,"w":1200,"h":680,"title":"Comparação e recomendação"}}
for i, d in enumerate(DIRS):
    fn = f'{d["letra"]}-{d["k"]}.dc.html'
    open(f'{D}/{fn}','w').write(doc(f'{d["letra"]} · {d["nome"]}', prancha(d), 1200, 900))
    boards[fn] = {"x":(i%2)*1280,"y":780+(i//2)*980,"w":1200,"h":900,"title":f'{d["letra"]} · {d["nome"]}'}
json.dump({"v":3,"createdOnFiles":{"v":1,"at":"2026-12-17T05:38:00Z"},"title":"Limiar: identidade visual","launch":{"view":"canvas"},"pages":[],"boards":boards,"order":list(boards),"notes":{},"designSystems":[]}, open(f'{D}/canvas.json','w'), ensure_ascii=False)
