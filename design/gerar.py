# Gera o protótipo (Main.dc.html), o mapa e a galeria de telas. Uso: python3 design/gerar.py
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'project')
FONT = '<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">'

CSS = '''
body{margin:0}
.tela{width:390px;height:844px;display:flex;flex-direction:column;box-sizing:border-box;padding-top:52px;font-family:-apple-system,'Inter',system-ui,sans-serif;background:var(--bg);color:var(--tx);overflow:hidden}
.claro{--bg:#F5F6F4;--card:#FFFFFF;--tx:#14201B;--mut:#56655E;--lin:#DDE2DF;--ac:#0F6B47;--onac:#FFFFFF;--soft:#E3EFE9}
.escuro{--bg:#0E100F;--card:#191D1B;--tx:#EEF3F0;--mut:#9DACA4;--lin:#2C322F;--ac:#4FD6A0;--onac:#07140E;--soft:#1B2E26}
.topo{display:flex;align-items:center;gap:12px;padding:4px 24px 12px;min-height:44px}
.corpo{flex:1;min-height:0;overflow-y:auto;padding:4px 24px 12px;display:flex;flex-direction:column;gap:16px}
.rodape{padding:12px 24px 24px;display:flex;flex-direction:column;gap:8px}
h1{margin:0;font-size:28px;line-height:1.2;font-weight:700;letter-spacing:-.4px}
h2{margin:0;font-size:17px;font-weight:600}
p{margin:0;font-size:16px;line-height:1.5;color:var(--mut)}
.peq{font-size:13px;line-height:1.4;color:var(--mut)}
button{font:inherit;color:inherit;cursor:pointer;border:0;background:none;padding:0}
button:focus-visible{outline:3px solid var(--ac);outline-offset:2px}
.pri{min-height:54px;border-radius:16px;background:var(--ac);color:var(--onac);font-weight:600;font-size:17px}
.sec{min-height:50px;border-radius:16px;border:1px solid var(--lin);background:var(--card);font-weight:600;font-size:16px}
.txt{min-height:44px;color:var(--mut);font-size:15px;font-weight:500}
.ico{width:44px;height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center;color:var(--mut)}
.card{background:var(--card);border:1px solid var(--lin);border-radius:18px;padding:16px;display:flex;flex-direction:column;gap:8px}
.item{display:flex;justify-content:space-between;align-items:center;gap:12px;min-height:52px;text-align:left;width:100%;font-size:16px;border-bottom:1px solid var(--lin)}
.item:last-child{border-bottom:0}
.lista{background:var(--card);border:1px solid var(--lin);border-radius:18px;padding:0 16px;display:flex;flex-direction:column}
.chips{display:flex;flex-wrap:wrap;gap:8px}
.chip{min-height:44px;padding:0 16px;border-radius:22px;border:1px solid var(--lin);background:var(--card);font-size:15px}
.chip.on{border-color:var(--ac);background:var(--soft);font-weight:600}
.num{font-variant-numeric:tabular-nums}
.pontos{display:flex;gap:6px;flex:1}
.pontos span{height:4px;border-radius:2px;flex:1;background:var(--lin)}
.pontos span.on{background:var(--ac)}
.abas{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));border-top:1px solid var(--lin);padding:6px 8px 20px}
.aba{min-height:52px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;font-size:12px;color:var(--mut)}
.aba.on{color:var(--ac);font-weight:600}
.centro{align-items:center;text-align:center;justify-content:center}
.bola{width:220px;height:220px;border-radius:110px;background:var(--soft);display:flex;align-items:center;justify-content:center;animation:resp 10s ease-in-out infinite}
.bola i{width:120px;height:120px;border-radius:60px;background:var(--ac);opacity:.85}
@keyframes resp{0%,100%{transform:scale(.78)}40%{transform:scale(1)}}
@media (prefers-reduced-motion:reduce){.bola{animation:none}}
.esc{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:6px}
.esc button{min-height:44px;border-radius:12px;border:1px solid var(--lin);background:var(--card);font-size:15px}
.esc button.on{background:var(--ac);color:var(--onac);border-color:var(--ac);font-weight:700}
.campo{font:inherit;font-size:16px;color:var(--tx);background:var(--card);border:1px solid var(--lin);border-radius:14px;padding:14px;width:100%;box-sizing:border-box}
.aviso{background:var(--soft);border-radius:14px;padding:4px 8px 4px 16px;display:flex;align-items:center;justify-content:space-between;font-size:14px}
'''

WAVE = lambda w: f'<svg viewBox="0 0 200 120" width="{w}" aria-hidden="true" fill="none" stroke-width="10" stroke-linecap="round"><path d="M10 60C22 10 34 10 46 60S70 108 82 60S90 40 100 60" stroke="currentColor"/><path d="M108 14V106" style="stroke:var(--ac)"/><path d="M118 60H190" style="stroke:var(--ac)"/></svg>'
def ic(d): return f'<svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="{d}"/></svg>'
I_X='M6 6l12 12M18 6L6 18'; I_B='M15 5l-7 7 7 7'
FECHAR=f'<button class="ico" aria-label="Fechar" onClick="{{{{ go.inicio }}}}">{ic(I_X)}</button>'
VOLTAR=lambda to:f'<button class="ico" aria-label="Voltar" onClick="{{{{ go.{to} }}}}" style="margin-left:-12px">{ic(I_B)}</button>'
def pontos(n,t): return '<div class="pontos" aria-hidden="true">'+''.join(f'<span class="{"on" if i<n else ""}"></span>' for i in range(t))+'</div>'
def chips(g): return f'<div class="chips"><sc-for list="{{{{ g.{g} }}}}" as="c" hint-placeholder-count="4"><button class="{{{{ c.cls }}}}" aria-pressed="{{{{ c.sel }}}}" onClick="{{{{ c.tap }}}}">{{{{ c.label }}}}</button></sc-for></div>'
ESC='<div class="esc"><sc-for list="{{ escala }}" as="n" hint-placeholder-count="6"><button class="{{ n.cls }}" aria-pressed="{{ n.sel }}" onClick="{{ n.tap }}">{{ n.v }}</button></sc-for></div>'
def abas(a):
    def b(k,l,d): return f'<button class="aba {"on" if a==k else ""}" onClick="{{{{ go.{k} }}}}">{ic(d)}{l}</button>'
    return '<nav class="abas">'+b('inicio','Início','M4 11l8-7 8 7v9H4z')+b('diario','Diário','M6 4h12v16H6zM9 9h6M9 13h6')+b('planos','Planos','M5 6h14M5 12h14M5 18h8')+b('ajustes','Ajustes','M4 8h10M18 8h2M4 16h2M10 16h10M16 6v4M8 14v4')+'</nav>'
def tela(k,body): return f'<sc-if value="{{{{ t.{k} }}}}" hint-placeholder-val="{{{{ false }}}}">{body}</sc-if>\n'
def sos(k,n,titulo,miolo,botoes):
    return tela(k,f'<div class="topo">{pontos(n,4)}{FECHAR}</div><div class="corpo"><h1>{titulo}</h1>{miolo}</div><div class="rodape">{botoes}</div>')
def pri(l,to): return f'<button class="pri" onClick="{{{{ {to} }}}}">{l}</button>'
def sec(l,to): return f'<button class="sec" onClick="{{{{ {to} }}}}">{l}</button>'
def txt(l,to): return f'<button class="txt" onClick="{{{{ {to} }}}}">{l}</button>'
NAO=sec('Não vou fazer','go.vitoria')
def row(l,r,to): return f'<button class="item" onClick="{{{{ {to} }}}}"><span>{l}</span><span class="peq">{r}</span></button>'

S=''
S+=tela('bem',f'<div class="corpo centro">{WAVE(180)}<h1>Antes de agir,<br>atravesse a onda</h1><p>O Limiar ajuda a atravessar impulsos e mudar hábitos, sem culpa.</p><p class="peq">É um apoio, não substitui tratamento. Para maiores de 18 anos.</p></div><div class="rodape">{pri("Começar","go.habitos")}</div>')
S+=tela('habitos',f'<div class="topo">{VOLTAR("bem")}{pontos(1,4)}</div><div class="corpo"><h1>O que você quer mudar?</h1><p>Escolha um ou mais. Dá para mudar depois.</p>{chips("habitos")}</div><div class="rodape">{pri("Continuar","go.motivos")}</div>')
S+=tela('motivos',f'<div class="topo">{VOLTAR("habitos")}{pontos(2,4)}</div><div class="corpo"><h1>Por que isso importa?</h1><p>Seus motivos aparecem na hora da vontade.</p>{chips("motivos")}<input class="campo" aria-label="Outro motivo" placeholder="Escreva com suas palavras"></div><div class="rodape">{pri("Continuar","go.plano0")}</div>')
S+=tela('plano0',f'<div class="topo">{VOLTAR("motivos")}{pontos(3,4)}</div><div class="corpo"><h1>Seu primeiro plano</h1><p>Decidir antes facilita na hora.</p><div class="card"><label class="peq" for="se">Se</label><textarea id="se" class="campo" rows="2" style="resize:none">eu deitar com o celular depois das 23h</textarea><label class="peq" for="entao">então eu</label><input id="entao" class="campo" value="deixo o celular na sala"></div></div><div class="rodape">{pri("Salvar plano","go.protecao")}{txt("Pular por agora","go.protecao")}</div>')
S+=tela('protecao',f'<div class="topo">{VOLTAR("plano0")}{pontos(4,4)}</div><div class="corpo"><h1>Só você vê</h1><p>Tudo fica neste iPhone, sem conta e sem nuvem.</p><div class="card"><h2>Proteger com Face ID</h2><p class="peq">Pede o rosto ao abrir o app. Você pode mudar em Ajustes.</p></div></div><div class="rodape">{pri("Ativar Face ID","go.parado")}{txt("Agora não","go.parado")}</div>')
S+=tela('parado',f'<div class="topo"><h1>Livre há</h1></div><div class="corpo centro">{WAVE(140)}<h2>Tudo pronto</h2><p>A contagem começa quando você decidir.</p></div><div class="rodape">{pri("Começar agora","comecar")}</div>{abas("inicio")}')
S+=tela('inicio',f'''<div class="topo" style="justify-content:space-between"><h1>Livre há</h1><button class="chip" onClick="{{{{ trocar }}}}" aria-label="Trocar hábito">{{{{ habito }}}} ▾</button></div>
<div class="corpo"><sc-if value="{{{{ desfazivel }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="aviso" role="status"><span>Nova contagem iniciada</span><button class="txt" style="color:var(--ac);font-weight:700" onClick="{{{{ desfazer }}}}">Desfazer</button></div></sc-if>
<button onClick="{{{{ go.progresso }}}}" aria-label="Ver progresso" style="display:flex;flex-direction:column;align-items:center;gap:4px;padding:28px 0 12px"><span class="num" style="font-size:88px;font-weight:700;line-height:1;letter-spacing:-3px">{{{{ dias }}}}</span><span style="font-size:17px;color:var(--mut)">{{{{ diasRotulo }}}}</span><span class="num" style="font-size:28px;font-weight:600;margin-top:8px">{{{{ relogio }}}}</span></button>
<button class="card" onClick="{{{{ go.progresso }}}}" style="text-align:left"><span class="peq">Próxima meta: {{{{ metaNome }}}}</span><span style="height:8px;border-radius:4px;background:var(--lin);display:block;overflow:hidden"><span style="display:block;height:8px;background:var(--ac);width:{{{{ metaPct }}}}"></span></span></button>
<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px"><div class="card"><span class="peq">Recorde</span><h2 class="num">12 dias</h2></div><div class="card"><span class="peq">Total livre</span><h2 class="num">41 dias</h2></div></div></div>
<div class="rodape" style="padding-bottom:12px"><button class="pri" style="min-height:64px" onClick="{{{{ go.sos1 }}}}">SOS · estou com vontade</button>{txt("Recaí","go.recai")}</div>{abas("inicio")}''')
S+=sos('sos1',1,'Respire comigo','<p>Puxe o ar em 4 segundos e solte em 6.</p><div style="display:flex;justify-content:center;padding:12px 0"><div class="bola"><i></i></div></div><h2>Quão forte está a vontade?</h2>'+ESC,pri('Continuar','go.sos2')+NAO)
S+=sos('sos2',2,'Surfe a vontade',f'<p>Ela sobe, chega ao pico e tende a descer se você não seguir.</p><div style="display:flex;justify-content:center;padding:24px 0">{WAVE(260)}</div><div class="card"><h2>Só observe</h2><p>Onde você sente? Peito, barriga, mãos? Não precisa lutar nem obedecer.</p></div>',pri('Continuar','go.sos3')+NAO)
S+=sos('sos3',3,'Lembre por quê','<div class="card"><span class="peq">Seus motivos</span><h2>Dormir melhor</h2><h2>Estar presente com quem amo</h2></div><div class="card" style="background:var(--soft)"><span class="peq">Seu plano</span><h2 style="line-height:1.4">Se eu deitar com o celular depois das 23h, então deixo o celular na sala.</h2></div>',pri('Continuar','go.sos4')+NAO)
S+=sos('sos4',4,'E agora, como está?','<p>Marque a vontade de novo e escolha.</p>'+ESC,pri('Não vou fazer','go.vitoria')+sec('Ainda está forte','maisCinco')+txt('Recaí','go.recai'))
S+=tela('mais5',f'<div class="topo">{pontos(4,4)}{FECHAR}</div><div class="corpo"><h1>Mais 5 minutos</h1><span class="num" role="timer" style="font-size:56px;font-weight:700;text-align:center">{{{{ resta }}}}</span><p>Você já esperou até aqui. Mude uma coisa agora:</p><div class="lista">{row("Trocar de ambiente","levante e saia","go.sos2")}{row("Beber um copo de água","devagar","go.sos2")}{row("Chamar alguém","de confiança","ajudaSos")}</div></div><div class="rodape">{pri("Voltar a surfar","go.sos2")}{NAO}</div>')
S+=tela('vitoria',f'<div class="corpo centro">{WAVE(180)}<h1>Você atravessou essa</h1><p>A vontade veio e você escolheu.</p><div class="card"><span class="peq">Vontades atravessadas</span><h1 class="num">18</h1></div></div><div class="rodape">{pri("Anotar o que ajudou","anotarVitoria")}{txt("Concluir","go.inicio")}</div>')
S+=tela('recai',f'<div class="corpo centro"><h1>Recomeçar a contagem?</h1><p>Uma recaída não apaga o que você já fez.</p><div class="card" style="align-self:stretch"><span class="peq">Seu total continua seu</span><h1 class="num">41 dias</h1></div></div><div class="rodape">{pri("Recomeçar agora","recair")}{sec("Cancelar","go.inicio")}</div>')
S+=tela('registro',f'<div class="topo"><h2 style="flex:1">{{{{ regTitulo }}}}</h2><button class="ico" aria-label="Fechar" onClick="{{{{ fimRegistro }}}}">{ic(I_X)}</button></div><div class="corpo" style="gap:10px"><p class="peq">Leva menos de 30 segundos. Tudo é opcional.</p><h2>Onde?</h2>{chips("onde")}<h2>Com quem?</h2>{chips("quem")}<h2>Como estava?</h2>{chips("emocao")}<h2>O que passou pela cabeça?</h2><input class="campo" aria-label="Pensamento" placeholder="Ex.: só hoje não faz mal"><h2>O que essa vontade tentava suprir?</h2><input class="campo" aria-label="Necessidade" placeholder="Ex.: descanso, companhia"></div><div class="rodape">{pri("Salvar","fimRegistro")}{txt("Pular","fimRegistro")}</div>')
S+=tela('diario',f'<div class="topo" style="justify-content:space-between"><h1>Diário</h1>{txt("Novo registro","novoRegistro")}</div><div class="corpo"><button class="card" style="background:var(--soft);text-align:left" onClick="{{{{ go.padroes }}}}"><h2>Um padrão apareceu</h2><span class="peq">A vontade costuma vir à noite, quando você está entediado. Ver →</span></button><span class="peq">Hoje</span><div class="card"><h2>Atravessou · 22:40</h2><span class="peq">Cama · sozinho · tédio · vontade 7</span></div><span class="peq">Segunda</span><div class="card"><h2>Recaída · 23:15</h2><span class="peq">Cama · sozinho · ansiedade · vontade 9</span></div><div class="card"><h2>Atravessou · 14:05</h2><span class="peq">Trabalho · cansaço · vontade 5</span></div></div>{abas("diario")}')
S+=tela('diariovazio',f'<div class="topo"><h1>Diário</h1></div><div class="corpo centro">{WAVE(130)}<h2>Nada registrado ainda</h2><p>Depois de um SOS, anote o que aconteceu. Com 3 registros, os padrões aparecem.</p></div><div class="rodape">{sec("Fazer um registro","novoRegistro")}</div>{abas("diario")}')
S+=tela('padroes',f'<div class="topo">{VOLTAR("diario")}<h1>Padrões</h1></div><div class="corpo"><div class="card"><span class="peq">Horário mais comum</span><h2>Entre 22h e 0h</h2></div><div class="card"><span class="peq">Como você costuma estar</span><h2>Entediado e sozinho</h2></div><div class="card"><span class="peq">Quando veio "eu nunca consigo"</span><h2>Os fatos: 18 vontades atravessadas e recorde de 12 dias.</h2></div></div><div class="rodape">{pri("Criar um plano para isso","go.novoplano")}</div>')
S+=tela('planos',f'<div class="topo"><h1>Planos</h1></div><div class="corpo"><p>Decisões tomadas com calma, para a hora difícil.</p><button class="card" style="text-align:left" onClick="{{{{ go.editarplano }}}}"><span class="peq">Se eu deitar com o celular depois das 23h</span><h2>deixo o celular na sala</h2></button><button class="card" style="text-align:left" onClick="{{{{ go.editarplano }}}}"><span class="peq">Se eu pensar "já estraguei o dia"</span><h2>recomeço o contador agora</h2></button></div><div class="rodape" style="padding-bottom:12px">{pri("Novo plano","go.novoplano")}</div>{abas("planos")}')
S+=tela('novoplano',f'<div class="topo">{VOLTAR("planos")}<h1>Plano</h1></div><div class="corpo"><label class="peq" for="s2">Se (situação)</label><input id="s2" class="campo" placeholder="eu estiver entediado à noite"><label class="peq" for="e2">Então eu (ação pequena)</label><input id="e2" class="campo" placeholder="tomo um banho e pego um livro"><p class="peq">Escolha algo que dê para fazer em menos de 2 minutos.</p></div><div class="rodape">{pri("Salvar plano","go.planos")}</div>')
S+=tela('progresso',f'<div class="topo">{VOLTAR("inicio")}<h1>Progresso</h1></div><div class="corpo"><div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px"><div class="card"><span class="peq">Total livre</span><h2 class="num">41 dias</h2></div><div class="card"><span class="peq">Recorde</span><h2 class="num">12 dias</h2></div></div><h2>Marcos</h2><div class="lista"><div class="item"><span>1 hora</span><span class="peq">✓ alcançado</span></div><div class="item"><span>1 dia</span><span class="peq">✓ alcançado</span></div><div class="item"><span>3 dias</span><span class="peq">✓ alcançado</span></div><div class="item"><span>1 semana</span><span class="peq">próximo</span></div><div class="item"><span>1 mês</span><span class="peq">○</span></div></div><h2>Períodos anteriores</h2><div class="lista"><div class="item"><span>12 dias</span><span class="peq">recorde</span></div><div class="item"><span>6 dias</span><span class="peq">novembro</span></div></div></div>')
S+=tela('ajustes',f'<div class="topo"><h1>Ajustes</h1></div><div class="corpo"><span class="peq">Aparência</span><div class="chips"><button class="{{{{ tc.claro }}}}" onClick="{{{{ temaClaro }}}}">Claro</button><button class="{{{{ tc.escuro }}}}" onClick="{{{{ temaEscuro }}}}">Escuro</button><button class="chip" onClick="{{{{ temaAuto }}}}">Automático</button></div><div class="lista">{row("Meus hábitos","{{ qtHabitos }}","go.meushabitos")}{row("Meus motivos","{{ qtMotivos }}","go.meusmotivos")}{row("Face ID","{{ faceTxt }}","trocarFace")}</div><div class="lista">{row("Ajuda agora","CVV 188","ajudaAjustes")}{row("Apagar meus dados","","go.apagar")}</div><p class="peq">Limiar é apoio, não tratamento. Seus dados ficam neste iPhone.</p></div>{abas("ajustes")}')
S+=tela('ajuda',f'<div class="topo"><button class="ico" aria-label="Voltar" onClick="{{{{ voltarAjuda }}}}" style="margin-left:-12px">{ic(I_B)}</button><h1>Ajuda agora</h1></div><div class="corpo"><p>Você não precisa passar por isso sozinho.</p><div class="card"><h2>CVV · 188</h2><p>Apoio emocional gratuito, 24 horas.</p></div><div class="card"><h2>Alguém de confiança</h2><p>Mande uma mensagem curta: "Pode falar comigo agora?"</p></div><div class="card"><h2>Ajuda profissional</h2><p>Se o hábito traz prejuízo sério, procure um psicólogo ou psiquiatra.</p></div></div><div class="rodape">{pri("Ligar 188","go.ajuda")}</div>')
S+=tela('apagar',f'<div class="corpo centro"><h1>Apagar todos os dados?</h1><p>Contadores, diário e planos serão removidos deste iPhone. Não dá para desfazer.</p></div><div class="rodape">{pri("Manter meus dados","go.ajustes")}{txt("Apagar tudo","apagarTudo")}</div>')
S+=tela('bloqueio',f'<div class="corpo centro">{WAVE(180)}<h1>Limiar</h1><p>Toque para desbloquear.</p></div><div class="rodape">{pri("Usar Face ID","go.inicio")}</div>')

S+=tela('meushabitos',f'<div class="topo">{VOLTAR("ajustes")}<h1>Meus hábitos</h1></div><div class="corpo"><p>Cada hábito tem contador, recorde e planos próprios.</p>{chips("habitos")}</div><div class="rodape">{pri("Salvar","go.ajustes")}</div>')
S+=tela('meusmotivos',f'<div class="topo">{VOLTAR("ajustes")}<h1>Meus motivos</h1></div><div class="corpo"><p>Eles aparecem na hora da vontade.</p>{chips("motivos")}<input class="campo" aria-label="Outro motivo" placeholder="Escreva com suas palavras"></div><div class="rodape">{pri("Salvar","go.ajustes")}</div>')
S+=tela('editarplano',f'<div class="topo">{VOLTAR("planos")}<h1>Editar plano</h1></div><div class="corpo"><label class="peq" for="s3">Se (situação)</label><textarea id="s3" class="campo" rows="2" style="resize:none">eu deitar com o celular depois das 23h</textarea><label class="peq" for="e3">Então eu</label><input id="e3" class="campo" value="deixo o celular na sala"></div><div class="rodape">{pri("Salvar","go.planos")}{txt("Apagar plano","go.planos")}</div>')
TELAS=['bem','habitos','motivos','plano0','protecao','parado','inicio','sos1','sos2','sos3','sos4','mais5','vitoria','recai','registro','diario','diariovazio','padroes','planos','novoplano','progresso','ajustes','ajuda','apagar','bloqueio','meushabitos','meusmotivos','editarplano']
JS='''
class Component extends DCLogic {
  state = { sel: { habitos: ['Redes sociais','Pornografia'], motivos: ['Dormir melhor','Estar presente'], onde: [], quem: [], emocao: [] }, nivel: 6 };
  componentDidMount(){ this.base = Date.now() - (3*86400+7*3600+12*60)*1000; this.timer = setInterval(() => this.forceUpdate(), 1000); }
  componentWillUnmount(){ clearInterval(this.timer); }
  renderVals(){
    const tela = this.state.tela || this.props.inicio || 'bem';
    const tema = this.state.tema || this.props.tema || 'claro';
    const nomes = %s;
    const t = {}, go = {};
    nomes.forEach((n) => { t[n] = n === tela; go[n] = () => this.setState({ tela: n }); });
    const opts = { habitos: ['Redes sociais','Pornografia','Jogos e apostas','Compras','Outro'], motivos: ['Dormir melhor','Estar presente','Ter mais foco','Cuidar de mim','Economizar'], onde: ['Casa','Trabalho','Rua','Cama'], quem: ['Sozinho','Acompanhado'], emocao: ['Tédio','Ansiedade','Tristeza','Raiva','Cansaço','Euforia'] };
    const g = {};
    Object.keys(opts).forEach((k) => { g[k] = opts[k].map((label) => { const on = this.state.sel[k].includes(label); return { label, sel: on, cls: on ? 'chip on' : 'chip', tap: () => this.setState({ sel: { ...this.state.sel, [k]: on ? this.state.sel[k].filter((x) => x !== label) : [...this.state.sel[k], label] } }) }; }); });
    const escala = [0,2,4,6,8,10].map((v) => ({ v, sel: this.state.nivel === v, cls: this.state.nivel === v ? 'on' : '', tap: () => this.setState({ nivel: v }) }));
    const base = this.state.base || this.base || (Date.now() - 285120000);
    const s = Math.max(0, Math.floor((Date.now() - base) / 1000));
    const d = Math.floor(s / 86400), p = (n) => String(n).padStart(2, '0');
    const marcos = [[3600,'1 hora'],[21600,'6 horas'],[86400,'1 dia'],[259200,'3 dias'],[604800,'1 semana'],[2592000,'1 mês']];
    const m = marcos.find((x) => x[0] > s) || marcos[marcos.length - 1];
    return {
      t, go, g, escala,
      qtHabitos: this.state.sel.habitos.length, qtMotivos: this.state.sel.motivos.length,
      faceTxt: this.state.face === false ? 'desligado' : 'ligado', trocarFace: () => this.setState({ face: this.state.face === false }),
      ajudaSos: () => this.setState({ tela: 'ajuda', origem: 'mais5' }), ajudaAjustes: () => this.setState({ tela: 'ajuda', origem: 'ajustes' }),
      voltarAjuda: () => this.setState({ tela: this.state.origem || 'ajustes' }),
      maisCinco: () => this.setState({ tela: 'mais5', fim5: Date.now() + 300000 }),
      resta: (() => { const q = this.state.fim5 ? Math.max(0, Math.ceil((this.state.fim5 - Date.now()) / 1000)) : 300; return p(Math.floor(q / 60)) + ':' + p(q %% 60); })(),
      fimRegistro: () => this.setState({ tela: this.state.tipo === 'novo' ? 'diario' : 'inicio' }),
      apagarTudo: () => this.setState({ tela: 'bem', anterior: null, base: null, sel: { habitos: [], motivos: [], onde: [], quem: [], emocao: [] } }),
      classe: 'tela ' + tema,
      tc: { claro: tema === 'claro' ? 'chip on' : 'chip', escuro: tema === 'escuro' ? 'chip on' : 'chip' },
      temaClaro: () => this.setState({ tema: 'claro' }), temaEscuro: () => this.setState({ tema: 'escuro' }), temaAuto: () => this.setState({ tema: null }),
      habito: this.state.habito || 'Redes sociais',
      trocar: () => this.setState({ habito: this.state.habito === 'Pornografia' ? 'Redes sociais' : 'Pornografia' }),
      dias: d, diasRotulo: d === 1 ? 'dia' : 'dias',
      relogio: p(Math.floor(s / 3600) %% 24) + ':' + p(Math.floor(s / 60) %% 60) + ':' + p(s %% 60),
      metaNome: m[1], metaPct: Math.min(100, Math.round(s / m[0] * 100)) + '%%',
      comecar: () => this.setState({ tela: 'inicio', base: Date.now() }),
      recair: () => this.setState({ tela: 'registro', anterior: base, base: Date.now(), tipo: 'recaida' }),
      anotarVitoria: () => this.setState({ tela: 'registro', tipo: 'vitoria' }),
      novoRegistro: () => this.setState({ tela: 'registro', tipo: 'novo' }),
      regTitulo: this.state.tipo === 'vitoria' ? 'O que ajudou?' : this.state.tipo === 'novo' ? 'Novo registro' : 'O que aconteceu?',
      desfazivel: !!this.state.anterior,
      desfazer: () => this.setState({ base: this.state.anterior, anterior: null }),
    };
  }
}
''' % json.dumps(TELAS)

def doc(title, body, props, js):
    return f'<!doctype html>\n<html lang="pt-BR">\n<head>\n<meta charset="utf-8">\n<title>{title}</title>\n<script src="./support.js"></script>\n</head>\n<body>\n<x-dc>\n{body}\n</x-dc>\n<script type="text/x-dc" data-dc-script data-props=\'{json.dumps(props, ensure_ascii=False)}\'>\n{js}\n</script>\n</body>\n</html>\n'
EMPTY='class Component extends DCLogic { renderVals() { return {}; } }'
props={"inicio":{"editor":"enum","options":TELAS,"default":"bem"},"tema":{"editor":"enum","options":["claro","escuro"],"default":"claro"},"$preview":{"width":390,"height":844}}
open(f'{D}/Main.dc.html','w').write(doc('Limiar: protótipo navegável', f'<helmet>{FONT}<style>{CSS}</style></helmet>\n<div class="{{{{ classe }}}}">\n{S}</div>', props, JS))

# Mapa do fluxo
def bloco(t,l): return f'<div style="background:#191D1B;border:1px solid #2C322F;border-radius:14px;padding:14px 16px;display:flex;flex-direction:column;gap:4px"><strong style="font-size:16px;color:#4FD6A0">{t}</strong><span style="font-size:15px;line-height:1.45">{l}</span></div>'
mapa=('<helmet>'+FONT+'<style>body{margin:0}</style></helmet><div style="width:520px;height:900px;box-sizing:border-box;padding:32px;background:#0E100F;color:#EEF3F0;font-family:Inter,sans-serif;display:flex;flex-direction:column;gap:12px"><h1 style="margin:0 0 8px;font-size:28px">Como as telas se ligam</h1>'
 +bloco('1. Primeira vez','Boas-vindas → Hábitos → Motivos → Primeiro plano → Face ID → Início parado → Começar')
 +bloco('2. Início','SOS · Recaí · Progresso · abas Diário, Planos e Ajustes')
 +bloco('3. SOS','Respirar → Surfar → Lembrar → Escolher. "Não vou fazer" em todos os passos.')
 +bloco('4. Saídas do SOS','Vitória → anotar ou concluir<br>Ainda forte → Mais 5 min → Surfar<br>Recaí → confirmar')
 +bloco('5. Recaída','Confirmar → recomeça na hora → Registro (pode pular) → Início com Desfazer')
 +bloco('6. Aprender','Diário → Padrões → Novo plano → Planos → aparece no SOS')
 +bloco('7. Cuidar','Ajustes → tema, hábitos, motivos, Face ID, Ajuda agora, apagar dados')+'</div>')
open(f'{D}/Fluxo.dc.html','w').write(doc('Limiar: mapa do fluxo', mapa, {"$preview":{"width":520,"height":900}}, EMPTY))

NOMES={'bem':'Boas-vindas','habitos':'Hábitos','motivos':'Motivos','plano0':'Primeiro plano','protecao':'Proteção','parado':'Início parado','inicio':'Início','sos1':'SOS 1 Respirar','sos2':'SOS 2 Surfar','sos3':'SOS 3 Lembrar','sos4':'SOS 4 Escolher','mais5':'Mais 5 minutos','vitoria':'Vitória','recai':'Confirmar recaída','registro':'Registro','diario':'Diário','diariovazio':'Diário vazio','padroes':'Padrões','planos':'Planos','novoplano':'Novo plano','progresso':'Progresso','ajustes':'Ajustes','ajuda':'Ajuda agora','apagar':'Apagar dados','bloqueio':'Bloqueio','meushabitos':'Meus hábitos','meusmotivos':'Meus motivos','editarplano':'Editar plano'}
GRUPOS=[('Primeira vez',['bem','habitos','motivos','plano0','protecao','parado']),('Início e progresso',['inicio','progresso','bloqueio']),('SOS',['sos1','sos2','sos3','sos4','mais5','vitoria']),('Recaída e registro',['recai','registro']),('Diário e planos',['diario','diariovazio','padroes','planos','novoplano','editarplano']),('Ajustes',['ajustes','meushabitos','meusmotivos','ajuda','apagar'])]
boards={"Main.dc.html":{"x":0,"y":0,"w":390,"h":844,"title":"Protótipo navegável (toque em Play)","is_interactive":True,"page":"claro"},"Fluxo.dc.html":{"x":470,"y":0,"w":520,"h":900,"title":"Mapa do fluxo","page":"claro"}}
notes={}
for tema,pg,y0 in (('claro','claro',1300),('escuro','escuro',300)):
    y=y0
    for gi,(gn,ks) in enumerate(GRUPOS):
        notes[f'{tema}{gi}']={"x":0,"y":y-240,"text":gn,"kind":"title1","maxW":1200,"page":pg}
        for i,k in enumerate(ks):
            fn=f'{tema}-{k}.dc.html'
            open(f'{D}/{fn}','w').write(doc(f'{NOMES[k]} ({tema})', f'<helmet>{FONT}<style>body{{margin:0}}</style></helmet>\n<dc-import name="Main" inicio="{k}" tema="{tema}" hint-size="390px,844px"></dc-import>', {"$preview":{"width":390,"height":844}}, EMPTY))
            boards[fn]={"x":i*470,"y":y,"w":390,"h":844,"title":NOMES[k],"page":pg}
        y+=844+340
json.dump({"v":3,"createdOnFiles":{"v":1,"at":"2026-12-17T05:50:00Z"},"title":"Limiar: protótipo do app","launch":{"view":"focused","file":"Main.dc.html"},"pages":[{"id":"claro","name":"Tema claro"},{"id":"escuro","name":"Tema escuro"}],"boards":boards,"order":list(boards),"notes":notes,"designSystems":[]},open(f'{D}/canvas.json','w'),ensure_ascii=False)
print(len(boards))
