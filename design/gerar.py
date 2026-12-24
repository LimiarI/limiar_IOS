# Gera o protótipo (Main.dc.html), o mapa e a galeria de telas. Uso: python3 design/gerar.py
import json, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'project')
FONT = '<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Sora:wght@700&display=swap" rel="stylesheet">'

CSS = '''
body{margin:0}
.tela{width:390px;height:844px;display:flex;flex-direction:column;box-sizing:border-box;padding-top:50px;font-family:-apple-system,'Inter',system-ui,sans-serif;background:var(--bg);color:var(--tx);overflow:hidden;position:relative}
.mare.claro{--v-t:#D3EED8;--v-ink:#1F6B3A;--s-t:#EFE7D6;--s-ink:#6B5A3A;--rec-t:#FBE3DA;--rec-ink:#A9381D;--amb-ink:#8A5200;--bg:#F1F7F5;--card:#FFFFFF;--tx:#11241F;--mut:#52665F;--lin:#DAE7E3;--ac:#0E6B62;--onac:#FFFFFF;--soft:#DCEEE8;--quente:#FFF0D2;--amb:#F2A516;--chama:#D9600B;--sos:#F4805F;--onsos:#2B0D05;--sombra:0 0 0 1px rgba(14,80,70,.06),0 6px 18px rgba(14,60,50,.08)}
.mare.escuro{--v-t:#1E3A2A;--v-ink:#7BD99A;--s-t:#3A3426;--s-ink:#D8C9A3;--rec-t:#3A2420;--rec-ink:#FF9A80;--amb-ink:#FFC453;--bg:#0B1614;--card:#15221F;--tx:#EEF5F2;--mut:#9DB2AB;--lin:#263833;--ac:#4FD1B5;--onac:#05201A;--soft:#15332C;--quente:#352B17;--amb:#FFC453;--chama:#FFC453;--sos:#FF7D60;--onsos:#2B0D05;--sombra:none}
.portal.claro{--v-t:#D3EED8;--v-ink:#1F6B3A;--s-t:#EFE7D6;--s-ink:#6B5A3A;--rec-t:#FFE4DE;--rec-ink:#B03A2A;--amb-ink:#8A5200;--bg:#F5F4FB;--card:#FFFFFF;--tx:#17183A;--mut:#5A5C7A;--lin:#E2E0F0;--ac:#35398F;--onac:#FFFFFF;--soft:#E6E5F7;--quente:#FFEFD4;--amb:#E99A1F;--chama:#D9600B;--sos:#FF6B57;--onsos:#2E0B06;--sombra:0 6px 20px rgba(20,40,50,.07)}
.portal.escuro{--v-t:#1E3A2A;--v-ink:#7BD99A;--s-t:#3A3426;--s-ink:#D8C9A3;--rec-t:#3B2530;--rec-ink:#FF9A8C;--amb-ink:#FFB547;--bg:#111329;--card:#1B1E3B;--tx:#F0F0FA;--mut:#A6A8C9;--lin:#2E3158;--ac:#A9ADFF;--onac:#12143A;--soft:#272B55;--quente:#3A2F1F;--amb:#FFB547;--chama:#FFB547;--sos:#FF7B69;--onsos:#2E0B06;--sombra:none}
.aurora.claro{--v-t:#D3EED8;--v-ink:#1F6B3A;--s-t:#EFE7D6;--s-ink:#6B5A3A;--rec-t:#FFE0D4;--rec-ink:#A8301F;--amb-ink:#8A4A12;--bg:#FFF6EE;--card:#FFFFFF;--tx:#0F2733;--mut:#5C6A70;--lin:#F0E2D6;--ac:#14506B;--onac:#FFFFFF;--soft:#DFEDF2;--quente:#FFE6D6;--amb:#E8702F;--chama:#D9600B;--sos:#C93A27;--onsos:#FFFFFF;--sombra:0 6px 20px rgba(20,40,50,.07)}
.aurora.escuro{--v-t:#1E3A2A;--v-ink:#7BD99A;--s-t:#3A3426;--s-ink:#D8C9A3;--rec-t:#3A2520;--rec-ink:#FF9A80;--amb-ink:#FF9361;--bg:#0A1B23;--card:#132933;--tx:#F3F1EC;--mut:#9FB4BC;--lin:#243D48;--ac:#7CC7E4;--onac:#062230;--soft:#153746;--quente:#3A2A22;--amb:#FF9361;--chama:#FF9361;--sos:#E5533D;--onsos:#210603;--sombra:none}
.topo{display:flex;align-items:center;gap:12px;padding:2px 24px 10px;min-height:48px}
.corpo{flex:1;min-height:0;overflow-y:auto;padding:4px 24px 10px;display:flex;flex-direction:column;gap:14px}
.corpo>*{animation:entra .45s ease both}
.corpo>*:nth-child(2){animation-delay:.06s}.corpo>*:nth-child(3){animation-delay:.12s}.corpo>*:nth-child(4){animation-delay:.18s}.corpo>*:nth-child(n+5){animation-delay:.24s}
.rodape{padding:10px 24px 24px;display:flex;flex-direction:column;gap:8px}
.mar{position:relative;flex:none;height:170px;display:flex;flex-direction:column;justify-content:flex-end}.mar>.onda{position:absolute;left:0;top:0}.mar>.rodape{position:relative}
.card.escolhido{outline:2px solid var(--ac)}
.lado{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
h1{margin:0;font-size:27px;line-height:1.2;font-weight:800;letter-spacing:-.5px}
h2{margin:0;font-size:16px;font-weight:700;line-height:1.35}
p{margin:0;font-size:15.5px;line-height:1.5;color:var(--mut)}
.peq{font-size:13px;line-height:1.4;color:var(--mut)}
button{font:inherit;color:inherit;cursor:pointer;border:0;background:none;padding:0;transition:transform .12s ease,background-color .2s,border-color .2s}
button:active{transform:scale(.96)}
button:focus-visible{outline:3px solid var(--ac);outline-offset:2px}
.pri,.sec,.sosb{min-height:52px;border-radius:26px;font-weight:700;font-size:16px}
.pri{background:var(--ac);color:var(--onac)}
.sec{background:var(--soft);color:var(--tx)}
.sosb{background:var(--sos);color:var(--onsos);min-height:62px;border-radius:31px;font-size:18px;display:flex;align-items:center;justify-content:center;gap:10px}
.txt{min-height:44px;color:var(--mut);font-size:14.5px;font-weight:600}
.ico{width:44px;height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center;color:var(--mut);background:var(--card);flex:none}
.card{background:var(--card);border-radius:20px;padding:15px 16px;display:flex;flex-direction:column;gap:8px;box-shadow:var(--sombra);text-align:left}
.lista{background:var(--card);border-radius:20px;padding:0 14px;display:flex;flex-direction:column;box-shadow:var(--sombra)}
.item{display:flex;align-items:center;gap:12px;min-height:56px;text-align:left;width:100%;font-size:15.5px;border-bottom:1px solid var(--lin)}
.item:last-child{border-bottom:0}
.item .fim{margin-left:auto}
.emo{width:36px;height:36px;border-radius:12px;background:var(--soft);display:flex;align-items:center;justify-content:center;font-size:19px;flex:none;color:var(--ac)}
.emo.amb{background:var(--quente);color:var(--amb-ink)}.emo.rec{background:var(--rec-t);color:var(--rec-ink)}.emo.neu{background:var(--lin);color:var(--mut)}
.sora{font-family:Sora,'Inter',sans-serif;font-weight:700}
.chips{display:flex;flex-wrap:wrap;gap:8px}
.chip{min-height:44px;padding:0 15px;border-radius:22px;border:1.5px solid var(--lin);background:var(--card);font-size:14.5px}
.chip.on{border-color:var(--ac);background:var(--soft);font-weight:700}
.blocos{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
.bloco{min-height:92px;border-radius:20px;background:var(--card);border:2px solid transparent;box-shadow:var(--sombra);display:flex;flex-direction:column;align-items:flex-start;justify-content:center;gap:6px;padding:12px 14px;font-size:15px;font-weight:600;text-align:left;position:relative}
.bloco b{display:flex;color:var(--ac)}
.bloco.on{border-color:var(--ac);background:var(--soft)}
.bloco.on::after{content:'✓';position:absolute;top:10px;right:12px;width:22px;height:22px;border-radius:11px;background:var(--ac);color:var(--onac);font-size:13px;display:flex;align-items:center;justify-content:center;animation:pop .3s ease both}
.faces{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:6px}
.faces button{min-height:66px;border-radius:18px;background:var(--card);border:2px solid transparent;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font-size:11.5px;color:var(--mut);box-shadow:var(--sombra)}
.faces button span{display:flex}
.faces button.on{border-color:var(--ac);background:var(--soft);color:var(--tx);font-weight:700}
.faces button.on:nth-child(1){border-color:var(--v-ink);background:var(--v-t)}.faces button.on:nth-child(1) span{color:var(--v-ink)}.faces button.on:nth-child(2){border-color:var(--ac);background:color-mix(in srgb,var(--ac) 20%,var(--card))}.faces button.on:nth-child(2) span{color:var(--ac)}.faces button.on:nth-child(3){border-color:var(--s-ink);background:var(--s-t)}.faces button.on:nth-child(3) span{color:var(--s-ink)}.faces button.on:nth-child(4){border-color:var(--amb);background:var(--quente)}.faces button.on:nth-child(4) span{color:var(--amb-ink)}.faces button.on:nth-child(5){border-color:var(--rec-ink);background:var(--rec-t)}.faces button.on:nth-child(5) span{color:var(--rec-ink)}
.num{font-variant-numeric:tabular-nums}
.pontos{display:flex;gap:6px;flex:1}
.pontos span{height:6px;border-radius:3px;flex:1;background:var(--lin)}
.pontos span.on{background:var(--ac)}
.abas{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));background:var(--card);padding:8px 6px 16px;border-top:1px solid var(--lin)}
.aba{min-height:58px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;font-size:12px;font-weight:600;color:var(--mut)}
.aba i{display:flex;padding:3px 0;width:56px;justify-content:center;border-radius:16px}
.aba.on{color:var(--ac)}.aba.on i{background:color-mix(in srgb,var(--ac) 17%,var(--card))}
.centro{align-items:center;text-align:center;justify-content:center}
.field{font:inherit;font-size:15.5px;color:var(--tx);background:var(--card);border:1.5px solid var(--lin);border-radius:16px;padding:13px 14px;width:100%;box-sizing:border-box}
.marca{width:28px;height:28px;border-radius:14px;border:1.5px solid var(--lin);display:flex;align-items:center;justify-content:center;font-size:15px;flex:none}
.marca.on{background:var(--amb);border-color:var(--amb);color:#2B1A00;animation:pop .3s ease both}
.sw{width:50px;height:30px;border-radius:15px;background:var(--lin);position:relative;flex:none;transition:background .2s}
.sw::after{content:'';position:absolute;top:3px;left:3px;width:24px;height:24px;border-radius:12px;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.3);transition:left .2s}
.sw.on{background:var(--ac)}.sw.on::after{left:23px}
.pill,.toast{display:flex;align-items:center;justify-content:center;gap:8px;min-height:44px;border-radius:22px;background:var(--card);border:1px solid color-mix(in srgb,var(--ac) 45%,transparent);color:var(--tx);font-size:15px;font-weight:600;padding:0 8px 0 16px;text-align:center;animation:sobe .3s ease both}
.fab{position:absolute;right:20px;bottom:132px;width:56px;height:56px;border-radius:28px;background:var(--ac);color:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 6px 16px rgba(0,0,0,.22);z-index:4}
.pill{align-self:center}.pill button,.toast button{color:var(--ac);font-weight:700;padding:0 10px;min-height:44px}
.toast{position:absolute;left:0;right:0;bottom:104px;margin:0 auto;width:max-content;max-width:calc(100% - 128px);z-index:5;padding:0 18px;box-shadow:0 6px 18px rgba(0,0,0,.12)}
.respira{width:262px;height:262px;position:relative;display:flex;align-items:center;justify-content:center;align-self:center;flex:none}
.respira i{position:absolute;inset:0;border-radius:50%;background:var(--soft);animation:resp 10s ease-in-out infinite}
.respira i+i{inset:42px;background:var(--ac);opacity:.28}
.respira strong{position:relative;font-size:24px}
.onda{display:block;width:100%;overflow:hidden;flex:none}
.onda svg{display:block;width:780px;animation:corre 6s linear infinite}
.surf{animation:boia 3s ease-in-out infinite}
.barras{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:8px;align-items:end;height:110px}
.barras div{display:flex;flex-direction:column;align-items:center;justify-content:flex-end;gap:5px;height:100%;font-size:12px;color:var(--mut)}
.barras i{width:100%;border-radius:8px;background:var(--soft);transform-origin:bottom;animation:sobe .7s ease both}
.barras i.pico{background:var(--amb)}
.semana{display:grid;grid-template-columns:repeat(7,minmax(0,1fr));gap:4px;text-align:center;font-size:11.5px;color:var(--mut)}
.semana span{display:flex;flex-direction:column;align-items:center;gap:6px}
.semana i{width:34px;height:34px;border-radius:17px;background:var(--lin);font-style:normal;display:flex;align-items:center;justify-content:center;color:var(--tx);font-size:14px}
.semana i.nt{background:var(--lin);color:var(--mut)}.semana i.ok{background:var(--soft);color:var(--ac)}.semana i.re{background:var(--rec-t);color:var(--rec-ink)}.semana i.fo{background:var(--quente);color:var(--amb-ink)}
.festa{position:absolute;left:0;right:0;bottom:0;height:100%;pointer-events:none;overflow:hidden}
.festa i{position:absolute;bottom:-14px;width:10px;height:10px;border-radius:5px;animation:voa 3.2s ease-out both}
.medalha{color:var(--ac);width:132px;height:132px;border-radius:66px;background:var(--soft);display:flex;align-items:center;justify-content:center;font-size:62px;animation:pop .7s cubic-bezier(.2,1.6,.4,1) both;flex:none}
@keyframes telaFade{from{opacity:0}to{opacity:1}}
@keyframes telaPush{from{opacity:0;transform:translateX(28px)}to{opacity:1;transform:none}}
@keyframes telaZoom{from{opacity:0;transform:scale(.97)}to{opacity:1;transform:none}}
@keyframes abre{from{opacity:0}to{opacity:1}}
@keyframes degrau{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:none}}
.tela{animation:abre .3s ease-out both}
.tela .corpo{animation:telaFade .22s ease-out both}
.tela .topo ~ .corpo{animation:telaPush .3s cubic-bezier(.2,.8,.2,1) both}
.tela .corpo.zoom{animation:telaZoom .35s ease-out both}
.tela .corpo.vit > *{animation:degrau .4s ease-out both}
.tela .corpo.vit > *:nth-child(1){animation-delay:0s}.tela .corpo.vit > *:nth-child(2){animation-delay:.1s}.tela .corpo.vit > *:nth-child(3){animation-delay:.2s}.tela .corpo.vit > *:nth-child(4){animation-delay:.3s}.tela .corpo.vit > *:nth-child(5){animation-delay:.4s}
.card.on{box-shadow:inset 0 0 0 2px var(--ac)}
.tela .info{animation:degrau .22s ease-out both}
button{transition:transform .12s ease,background-color .2s ease,border-color .2s ease}
button:active{transform:scale(.97)}
.sw,.sw::after,.chip,.item{transition:all .2s ease}
@media (prefers-reduced-motion:reduce){.tela .topo ~ .corpo,.tela .corpo.zoom,.tela .corpo.vit > *{animation-name:telaFade}}
@keyframes entra{from{opacity:0;transform:translateY(12px)}to{opacity:1;transform:none}}
@keyframes pop{from{transform:scale(.3);opacity:0}to{transform:scale(1);opacity:1}}
@keyframes sobe{from{opacity:0}to{opacity:1}}
@keyframes desce{from{transform:translateY(-20px);opacity:0}to{transform:none;opacity:1}}
@keyframes pulsa{0%,100%{box-shadow:0 0 0 0 transparent}50%{box-shadow:0 0 0 7px color-mix(in srgb,var(--sos) 22%,transparent)}}
@keyframes resp{0%{transform:scale(.62)}40%{transform:scale(1)}100%{transform:scale(.62)}}
@keyframes corre{from{transform:translateX(0)}to{transform:translateX(-390px)}}
@keyframes boia{0%,100%{transform:translateY(0) rotate(-6deg)}50%{transform:translateY(-14px) rotate(7deg)}}
@keyframes sobe{from{transform:scaleY(0)}to{transform:scaleY(1)}}
@keyframes voa{0%{transform:translateY(0);opacity:1}100%{transform:translateY(-640px);opacity:0}}
@media (prefers-reduced-motion:reduce){*{animation:none!important;transition:none!important}}
.apl,.goo{min-height:56px;border-radius:28px;font-weight:600;font-size:17px;display:flex;align-items:center;justify-content:center;gap:10px;width:100%}
.apl{background:#000;color:#fff}
.escuro .apl{background:#fff;color:#000}
.goo{background:var(--card);color:var(--tx);border:1.5px solid var(--lin)}
.prog{height:6px;border-radius:3px;background:var(--lin);overflow:hidden;width:180px}
.prog i{display:block;height:100%;width:60%;background:var(--ac);border-radius:3px;animation:enche 1.6s ease-in-out infinite alternate}
@keyframes enche{from{width:20%}to{width:90%}}
.pri.med{min-height:48px;border-radius:24px;font-size:15.5px}
.seg{display:grid;grid-template-columns:1fr 1fr;background:var(--soft);border-radius:16px;padding:4px;gap:4px}
.seg button{min-height:42px;border-radius:12px;font-weight:600;font-size:15px;color:var(--mut)}
.seg button.on{background:var(--card);color:var(--tx);box-shadow:var(--sombra)}
.ver{font-size:13px;font-weight:700;color:var(--ac);min-height:28px;padding:0 4px}
.aceite{display:flex;gap:10px;align-items:flex-start;text-align:left}
.cxb{min-width:44px;min-height:44px;display:flex;align-items:center;justify-content:center;margin:-9px 0 -9px -9px;flex:none}
.cx{width:26px;height:26px;border-radius:8px;border:2px solid var(--mut);background:var(--card);color:transparent;display:flex;align-items:center;justify-content:center;transition:all .2s ease}
.cx.on{background:var(--ac);border-color:var(--ac);color:var(--onac)}
.lnk{display:inline;min-height:0;font:inherit;color:var(--ac);font-weight:700;text-decoration:underline}
.off{opacity:.5}
.aviso-c{color:var(--amb-ink);font-size:14px;line-height:1.4;font-weight:600}
'''

def C(x,y,rd): return f'M{x-rd} {y}a{rd} {rd} 0 1 0 {2*rd} 0a{rd} {rd} 0 1 0 {-2*rd} 0'
OLHOS = 'M9 9.5h.01M15 9.5h.01'
APPLE = '<svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true" fill="currentColor" style="flex:none"><path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701"/></svg>'
GOOGLE = '<svg viewBox="0 0 48 48" width="24" height="24" aria-hidden="true" style="flex:none"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>'
IC = {
 'som': 'M5 9v6h3l5 4V5L8 9zM16 9a4 4 0 0 1 0 6M18.500 6.500a8 8 0 0 1 0 11',
 'relogio': C(12,12,9)+'M12 7v5l3 2', 'chama': 'M12 3c1 4 6 5.500 6 11a6 6 0 0 1-12 0c0-3 1.500-4.500 3-6 0 2 1 3 2 3 1.500-2 0-5 1-8z', 'onda': 'M3 9c3-3 6-3 9 0s6 3 9 0M3 15c3-3 6-3 9 0s6 3 9 0', 'bussola': C(12,12,9)+'M15.5 8.5l-2 5-5 2 2-5z',
 'vento': 'M3 8h10a2.5 2.5 0 1 0-2.5-2.5M3 12h15a2.5 2.5 0 1 1-2.5 2.5M3 16h8', 'lapis': 'M4 20l1-4L16 5l3 3L8 19zM14 7l3 3',
 'celular': 'M7 3h10v18H7zM11 18h2', 'olho-off': 'M3 3l18 18M10 6a10 10 0 0 1 2-.2c5 0 9 6.200 9 6.2a17 17 0 0 1-3 3.500M7 7.500C4.5 9.200 3 12 3 12s4 6.2 9 6.2a9 9 0 0 0 4-1',
 'dado': 'M5 5h14v14H5zM9 9h.01M15 15h.01M12 12h.01', 'sacola': 'M6 8h12l1 12H5zM9 8V6a3 3 0 0 1 6 0v2', 'controle': 'M7 8h10a5 5 0 0 1 0 10l-2-3H9l-2 3A5 5 0 0 1 7 8zM8 11v3M6.5 12.500h3M16 12h.01', 'mais': 'M12 5v14M5 12h14',
 'lua': 'M20 14.500A8 8 0 0 1 9.500 4 8 8 0 1 0 20 14.500z', 'pessoas': C(9,8,3)+'M3 20a6 6 0 0 1 12 0'+C(17,9,2.5)+'M17 14.500a5 5 0 0 1 4 5', 'alvo': C(12,12,9)+C(12,12,5)+C(12,12,1),
 'coracao': 'M12 20s-8-4.500-8-10.500A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.500C20 15.500 12 20 12 20z', 'moeda': C(12,12,9)+'M15 9h-4.500a1.500 1.500 0 0 0 0 3h3a1.500 1.500 0 0 1 0 3H9M12 7v2M12 15v2', 'raio': 'M13 3L5 14h6l-1 7 8-11h-6z',
 'cadeado': 'M6 11h12v9H6zM8.500 11V8a3.500 3.500 0 0 1 7 0v3', 'broto': 'M12 21v-9M12 12c0-4-3-6-7-6 0 4 3 6 7 6zM12 14c0-4 3-6 7-6 0 4-3 6-7 6z', 'arvore': 'M12 21v-6M12 15a6 6 0 0 1-3-11 4 4 0 0 1 6 0 6 6 0 0 1-3 11z',
 'sino': 'M6 16V11a6 6 0 0 1 12 0v5l2 2H4zM10 21h4', 'balao': 'M4 5h16v11H10l-5 4v-4H4z', 'telefone': 'M5 4h4l2 5-2.500 1.500a11 11 0 0 0 5 5L15 13l5 2v4a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z',
 'maos': 'M12 20s-8-4.500-8-10.500A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.500C20 15.500 12 20 12 20zM8 12h2l1.500-2 2 4 1-2H17', 'subir': 'M12 16V4M7 9l5-5 5 5M5 20h14', 'baixar': 'M12 4v12M7 11l5 5 5-5M5 20h14', 'lixo': 'M4 7h16M10 3h4M6 7l1 13h10l1-13M10 11v5M14 11v5', 'refazer': 'M4 12a8 8 0 1 0 2.500-5.800M4 4v4h4',
 'caderno': 'M6 3h12v18H6zM9 8h6M9 12h6M4 7h2M4 12h2M4 17h2', 'sol': C(12,12,4)+'M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.500 1.500M17.500 17.500L19 19M5 19l1.500-1.500M17.500 6.500L19 5',
 'passo': 'M13 5a1 1 0 1 0 2 0a1 1 0 1 0-2 0M10 21l2-6-3-3 1-4 4 1 2 3h3M14 15l2 6M9 9l-3 2', 'gota': 'M12 3s6 7 6 11a6 6 0 0 1-12 0c0-4 6-11 6-11z', 'boia': C(12,12,9)+C(12,12,3.500)+'M5.600 5.600l3.900 3.900M14.500 14.500l3.900 3.900M18.400 5.600l-3.900 3.900M9.500 14.500l-3.900 3.900', 'mao': 'M8 12V5.500a1.500 1.500 0 0 1 3 0V11V4.500a1.500 1.500 0 0 1 3 0V11V6a1.500 1.500 0 0 1 3 0v8a7 7 0 0 1-7 7c-3 0-4-1.500-7-6a1.500 1.500 0 0 1 2.500-1.500L8 14',
 'estrela': 'M12 3l2.700 5.600 6.100.9-4.400 4.300 1 6.100-5.400-2.900-5.400 2.900 1-6.100L3.200 9.500l6.100-.9z', 'check': 'M5 13l4 4L19 7', 'maleta': 'M4 8h16v12H4zM9 8V5h6v3M4 13h16', 'casa': 'M4 11l8-7 8 7v9H4z', 'livro': 'M12 6c-2-2-5-2-8-1v13c3-1 6-1 8 1 2-2 5-2 8-1V5c-3-1-6-1-8 1zM12 6v13',
 'halter': 'M4 9v6M7 7v10M17 7v10M20 9v6M7 12h10', 'cama': 'M3 18V7M3 12h18v6M3 18h18M7 9.500h.01M10 12V9h7a4 4 0 0 1 4 3', 'medico': 'M6 3v6a5 5 0 0 0 10 0V3M11 14v2a5 5 0 0 0 10 0v-2'+C(21,12,2),
 'dados': 'M4 14h16v5H4zM4 14l2.500-8h11L20 14M8 16.500h.01M12 16.500h.01', 'facial': 'M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2M9 10v1.500M15 10v1.500M12 10v3h-1M9.500 16.500c1.500 1 3.500 1 5 0', 'olhooff': 'M3 3l18 18M10.500 6.200A9.500 9.500 0 0 1 12 6c5 0 8.500 4 9.500 6a14 14 0 0 1-2.600 3.300M6.500 7.600A14 14 0 0 0 2.500 12C3.500 14 7 18 12 18c1.300 0 2.500-.3 3.500-.8M9.900 9.900a3 3 0 0 0 4.200 4.200', 'usuario': C(12,8,4)+'M4 21a8 8 0 0 1 16 0', 'nuvem': 'M7 18a4 4 0 0 1-.500-8 5.500 5.500 0 0 1 10.600-1A4.500 4.500 0 0 1 17 18z', 'email': 'M3 6h18v12H3zM3 7l9 6 9-6', 'sair': 'M10 4H5v16h5M15 8l4 4-4 4M19 12H9', 'wifi-off': 'M3 3l18 18M9 6.500A12 12 0 0 1 21 9M5 10a12 12 0 0 1 3-2M8.500 13.500a6 6 0 0 1 3-1.400M12 18h.01',
 'maca': 'M12 8c-1.500-1-5-1.500-6.500 2-1.500 3.500 1 9 3.500 9.500 1.200.2 2-.5 3-.5s1.800.700 3 .500c2.500-.5 4.500-4 4.500-4-2-.8-2.500-4-.5-5.500C17.500 8 14 7 12 8zM12 8c0-2 1-4 3.500-4.500', 
 'f0': C(12,12,9)+OLHOS+'M7.500 14c2.500 4 6.500 4 9 0z', 'f1': C(12,12,9)+OLHOS+'M8.500 14.500c2 2 5 2 7 0', 'f2': C(12,12,9)+OLHOS+'M8.500 15h7', 'f3': C(12,12,9)+OLHOS+'M8.500 16c2-2 5-2 7 0', 'f4': C(12,12,9)+'M7.500 8.500l3 1.500M16.500 8.500L13.500 10M8 17c2-3 6-3 8 0',
}
MAPA = {'⭐':'check','📤':'subir','📥':'baixar','🎨':'sol','✅':'check','⏱️':'relogio','🌊':'onda','🧭':'bussola','🔒':'cadeado','🌱':'broto','🌿':'broto','🪴':'arvore','🌳':'arvore','🌬️':'vento','✍️':'lapis','✨':'relogio','🌟':'onda','🥱':'f2','😰':'f3','🛏️':'cama','😌':'f1','🔁':'refazer','🗑️':'lixo','📓':'caderno','🌙':'lua','🎯':'alvo','💚':'coracao','🔔':'sino','💬':'balao','🤝':'maos'}
def sv(k, t=24, w=1.5): return f'<svg viewBox="0 0 24 24" width="{t}" height="{t}" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" style="flex:none"><path d="{IC[k]}"/></svg>'
def G(e, t=22): return sv(MAPA[e], t) if e in MAPA else sv(e, t) if e in IC else e
def SVH(expr, t=24): return f'<svg viewBox="0 0 24 24" width="{t}" height="{t}" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" style="flex:none"><path d="{expr}"/></svg>'

def logo(w): return f'<svg viewBox="0 18 100 62" width="{w}" aria-hidden="true" fill="none" stroke-linecap="round" stroke-linejoin="round" style="flex:none"><path d="M12 54C16 22 28 22 33 54S46 82 52 54S59 44 63 54S68 59 74 54H90" stroke-width="6" style="stroke:var(--ac)"/><circle cx="82" cy="43.5" r="7.5" style="fill:var(--amb)"/><ellipse cx="82" cy="67" rx="10" ry="3.2" style="fill:var(--amb)" opacity=".5"/></svg>'
def ondas(h, cor='var(--ac)', op='.3'):
    d = 'M0 30' + ''.join(f'Q{x+48.75} {4 if i%2==0 else 56} {x+97.5} 30' for i, x in enumerate([k*97.5 for k in range(8)]))
    return f'<div class="onda" aria-hidden="true"><svg viewBox="0 0 780 60" height="{h}" preserveAspectRatio="none"><path d="{d}V60H0Z" style="fill:{cor};opacity:{op}"/><path d="{d}" fill="none" stroke-width="4" style="stroke:{cor}"/></svg></div>'
def mar(botoes, pb=24):
    d = 'M0 30' + ''.join(f'Q{x+48.75} {4 if i%2==0 else 56} {x+97.5} 30' for i, x in enumerate([k*97.5 for k in range(8)]))
    return f'<div class="mar"><div class="onda" aria-hidden="true"><svg viewBox="0 0 780 170" height="170" preserveAspectRatio="none"><path d="{d}V170H0Z" style="fill:var(--ac);opacity:.22"/><path d="{d}" fill="none" stroke-width="3" style="stroke:var(--ac)"/></svg></div><div class="rodape" style="padding-bottom:{pb}px">{botoes}</div></div>'
def ic(d, t=22, sw=1.7): return f'<svg viewBox="0 0 24 24" width="{t}" height="{t}" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"><path d="{d}"/></svg>'
I_X = 'M6 6l12 12M18 6L6 18'; I_B = 'M15 5l-7 7 7 7'
def btn(cls, l, fn, extra=''): return f'<button class="{cls}" onClick="{{{{ {fn} }}}}"{extra}>{l}</button>'
def pri(l, to): return btn('pri', l, to)
def sec(l, to): return btn('sec', l, to)
def txt(l, to): return btn('txt', l, to)
def voltar(fn): return btn('ico', ic(I_B), fn, ' aria-label="Voltar"')
def fechar(fn='go.inicio'): return btn('ico', ic(I_X), fn, ' aria-label="Fechar"')
def titulo(t, back=None, extra=''): return f'<div class="topo">{voltar(back) if back else ""}<h1 style="flex:1">{t}</h1>{extra}</div>'
import re as _re, pathlib as _pl
VERSAO = _re.search(r'MARKETING_VERSION:\s*"([^"]+)"', (_pl.Path(__file__).resolve().parent.parent/'project.yml').read_text()).group(1)
def pontos(n, t): return '<div class="pontos" aria-hidden="true">' + ''.join(f'<span class="{"on" if i < n else ""}"></span>' for i in range(t)) + '</div>'
def chips(g): return f'<div class="chips"><sc-for list="{{{{ g.{g} }}}}" as="c" hint-placeholder-count="4"><button class="{{{{ c.cls }}}}" aria-pressed="{{{{ c.sel }}}}" onClick="{{{{ c.tap }}}}">{{{{ c.label }}}}</button></sc-for></div>'
def blocos(g): return f'<div class="blocos"><sc-for list="{{{{ g.{g} }}}}" as="c" hint-placeholder-count="6"><button class="{{{{ c.bcls }}}}" aria-pressed="{{{{ c.sel }}}}" onClick="{{{{ c.tap }}}}"><b>{SVH("{{ c.d }}", 28)}</b>{{{{ c.texto }}}}</button></sc-for></div>'
FACES2 = '<div class="faces"><sc-for list="{{ faces2 }}" as="f" hint-placeholder-count="5"><button class="{{ f.cls }}" aria-pressed="{{ f.sel }}" onClick="{{ f.tap }}"><span>' + SVH('{{ f.d }}', 28) + '</span>{{ f.l }}</button></sc-for></div>'
FACES = '<div class="faces"><sc-for list="{{ faces }}" as="f" hint-placeholder-count="5"><button class="{{ f.cls }}" aria-pressed="{{ f.sel }}" onClick="{{ f.tap }}"><span>' + SVH('{{ f.d }}', 28) + '</span>{{ f.l }}</button></sc-for></div>'
# Ícones do menu: família Tabler (MIT), grade 24, traço 1,5. Ativo = mesmo desenho com miolo preenchido.
TABIC = {
    'inicio': ('M5 12l-2 0l9 -9l9 9l-2 0v7a2 2 0 0 1 -2 2h-10a2 2 0 0 1 -2 -2z', ['M5 12l-2 0l9 -9l9 9l-2 0', 'M5 12v7a2 2 0 0 0 2 2h10a2 2 0 0 0 2 -2v-7', 'M9 21v-6a2 2 0 0 1 2 -2h2a2 2 0 0 1 2 2v6']),
    'planos': ('M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0 -18z', ['M11 12a1 1 0 1 0 2 0a1 1 0 1 0 -2 0', 'M12 7a5 5 0 1 0 5 5', 'M13 3.055a9 9 0 1 0 7.941 7.945', 'M15 6v3h3l3 -3h-3v-3l-3 3', 'M15 9l-3 3']),
    'diario': ('M6 4h11a2 2 0 0 1 2 2v12a2 2 0 0 1 -2 2h-11a1 1 0 0 1 -1 -1v-14a1 1 0 0 1 1 -1z', ['M6 4h11a2 2 0 0 1 2 2v12a2 2 0 0 1 -2 2h-11a1 1 0 0 1 -1 -1v-14a1 1 0 0 1 1 -1m3 0v18', 'M13 8l2 0', 'M13 12l2 0']),
    'boas': ('M12 10a6 6 0 0 0 -6 -6h-3v2a6 6 0 0 0 6 6h3zM12 14a6 6 0 0 1 6 -6h3v1a6 6 0 0 1 -6 6h-3z', ['M12 10a6 6 0 0 0 -6 -6h-3v2a6 6 0 0 0 6 6h3', 'M12 14a6 6 0 0 1 6 -6h3v1a6 6 0 0 1 -6 6h-3', 'M12 20l0 -10']),
    'ajustes': ('M12 6a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M6 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0M15 18a2 2 0 1 0 4 0a2 2 0 1 0 -4 0', ['M12 6a2 2 0 1 0 4 0a2 2 0 1 0 -4 0', 'M4 6l8 0', 'M16 6l4 0', 'M6 12a2 2 0 1 0 4 0a2 2 0 1 0 -4 0', 'M4 12l2 0', 'M10 12l10 0', 'M15 18a2 2 0 1 0 4 0a2 2 0 1 0 -4 0', 'M4 18l11 0', 'M19 18l1 0']),
}
def tabic(k, on):
    fill, tracos = TABIC[k]
    miolo = f'<path d="{fill}" fill="currentColor" fill-opacity="{'.5' if k == 'ajustes' else '.22'}" stroke="none"/>' if on else ''
    return (f'<svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.5" '
            f'stroke-linecap="round" stroke-linejoin="round">{miolo}' + ''.join(f'<path d="{d}"/>' for d in tracos) + '</svg>')
def abas5(a): return abas(a)
def abas(a):
    def b(k, l): return f'<button class="aba {"on" if a == k else ""}" onClick="{{{{ go.{k} }}}}"><i>{tabic(k, a == k)}</i>{l}</button>'
    return '<nav class="abas">' + b('inicio', 'Início') + b('planos', 'Planos') + b('diario', 'Diário') + b('boas', 'Bons hábitos') + b('ajustes', 'Ajustes') + '</nav>'
def linha(e, l, r, fn): return f'<button class="item" onClick="{{{{ {fn} }}}}"><span class="emo" aria-hidden="true">{G(e,20)}</span><span>{l}</span><span class="peq fim">{r}</span></button>'
def item(e, l, r, t=''): return f'<div class="item"><span class="emo {t}" aria-hidden="true">{G(e,20)}</span><span>{l}</span><span class="peq fim">{r}</span></div>'
def chave(e, l, k): return f'<button class="item" role="switch" aria-checked="{{{{ sw.{k}.on }}}}" onClick="{{{{ sw.{k}.tap }}}}"><span class="emo" aria-hidden="true">{G(e,20)}</span><span>{l}</span><span class="{{{{ sw.{k}.cls }}}} fim" aria-hidden="true"></span></button>'

S = ''
TELAS = []
def tela(k, body):
    global S
    TELAS.append(k)
    S += f'<sc-if value="{{{{ t.{k} }}}}" hint-placeholder-val="{{{{ false }}}}">{body}</sc-if>\n'

# ---------- primeira vez ----------
tela('bem', f'<div class="corpo centro" style="gap:32px"><div style="display:flex;flex-direction:column;align-items:center;gap:6px">{logo(124)}<span style="font-family:Sora,Inter,sans-serif;font-weight:700;font-size:38px;color:var(--ac);letter-spacing:-1px">Limiar</span><span style="font-size:16px;color:var(--mut)">Sua pausa antes de agir.</span></div><div class="lista" style="align-self:stretch;text-align:left">{item("⏱️","Veja seu tempo livre crescer","")}{item("🌊","Ajuda na hora da vontade","")}{item("🧭","Veja quando a vontade mais aparece","")}</div></div>{mar(pri("Vamos começar","go.entrar"))}')
tela('bemlogado', f'<div class="corpo centro" style="gap:32px"><div style="display:flex;flex-direction:column;align-items:center;gap:6px">{logo(124)}<span style="font-family:Sora,Inter,sans-serif;font-weight:700;font-size:38px;color:var(--ac);letter-spacing:-1px">Limiar</span><span style="font-size:16px;color:var(--mut)">Sua pausa antes de agir.</span></div><div class="lista" style="align-self:stretch;text-align:left">{item("⏱️","Veja seu tempo livre crescer","")}{item("🌊","Ajuda na hora da vontade","")}{item("🧭","Veja quando a vontade mais aparece","")}</div><div style="display:flex;flex-direction:column;align-items:center;gap:0"><span class="peq">Conectado como voce@email.com</span>{txt("Usar outra conta","go.entrar")}</div></div>{mar(pri("Vamos começar","go.nome"))}')
tela('nome', f'<div class="topo">{voltar("go.bem")}{pontos(1,4)}</div><div class="corpo"><h1>Como podemos chamar você?</h1><p>Opcional. Só o primeiro nome basta.</p><div class="card"><label class="peq" for="nm">Como você quer ser chamado?</label><input id="nm" class="field" maxlength="30" value="{{{{ nome }}}}" onChange="{{{{ mudaNome }}}}" placeholder="Ex.: Ana" autocomplete="off"></div><span class="peq">Aparece em alguns momentos do app, como na vitória.</span></div><div class="rodape">{pri("Continuar","nomeAvancar")}{txt("Pular","pularNome")}</div>')
tela('meunome', f'{titulo("Seu nome","go.ajustes")}<div class="corpo"><p>Opcional. Só o primeiro nome basta.</p><div class="card"><label class="peq" for="nm">Como você quer ser chamado?</label><input id="nm" class="field" maxlength="30" value="{{{{ nome }}}}" onChange="{{{{ mudaNome }}}}" placeholder="Ex.: Ana" autocomplete="off"></div><span class="peq">Aparece em alguns momentos do app, como na vitória.</span></div><div class="rodape">{pri("Pronto","go.ajustes")}</div>')
tela('habitos', f'<div class="topo">{voltar("go.nome")}{pontos(2,4)}</div><div class="corpo"><h1>O que você quer mudar?</h1><p>Escolha um ou mais.</p>{blocos("habitos")}</div><div class="rodape">{pri("Continuar","go.motivos")}</div>')
tela('motivos', f'<div class="topo">{voltar("go.habitos")}{pontos(3,4)}</div><div class="corpo"><h1>O que você quer ganhar?</h1><p>Vamos lembrar você disso na hora certa.</p>{blocos("motivos")}</div><div class="rodape">{pri("Continuar","go.momentos")}</div>')
tela('momentos', f'<div class="topo">{voltar("go.motivos")}{pontos(4,4)}</div><div class="corpo"><h1>Quando é mais difícil?</h1><p>Vamos agir antes.</p><h2>Em que horário?</h2>{chips("horarios")}<h2>Como você costuma estar?</h2>{chips("gatilhos")}</div><div class="rodape">{pri("Continuar","go.parado")}{txt("Ainda não sei","go.parado")}</div>')
def formplano(): return '<div class="card"><label class="peq" for="se">Quando acontecer…</label><textarea id="se" class="field" rows="2" style="resize:none" value="{{ novoSe }}" onChange="{{ mudaNovoSe }}" placeholder="eu deitar com o celular"></textarea><label class="peq" for="en">eu vou…</label><input id="en" class="field" value="{{ novoEntao }}" onChange="{{ mudaNovoEntao }}" placeholder="deixar o celular na sala"></div><span class="peq">Ideias prontas</span><div class="chips"><sc-for list="{{ ideias }}" as="i" hint-placeholder-count="3"><button class="{{ i.cls }}" onClick="{{ i.tap }}">{{ i.l }}</button></sc-for></div>'
tela('parado', f'{titulo("Seu progresso")}<div class="corpo centro" style="gap:14px"><h1>{{{{ tituloPronto }}}}</h1><p>Quando você quiser, a gente começa a contar.</p><div style="align-self:stretch;text-align:left;display:flex;flex-direction:column;gap:8px"><h2 style="padding-left:4px">Seu primeiro plano</h2><div class="card" style="gap:12px;border:1px solid color-mix(in srgb,var(--ac) 40%,transparent)"><div style="display:flex;flex-direction:column;gap:2px"><span class="peq" style="font-weight:700;color:var(--ac)">Quando</span><h2 style="font-size:19px">{{{{ se }}}}</h2></div><div style="display:flex;flex-direction:column;gap:2px"><span class="peq" style="font-weight:700;color:var(--ac)">Eu vou</span><h2 style="font-size:19px">{{{{ entao }}}}</h2></div>{btn("chip","Editar plano","go.editarplano",' style="align-self:flex-start"')}</div></div><div class="lista" style="align-self:stretch;text-align:left">{chave("🔒","Proteger com Face ID","face")}</div></div>{mar(pri("Começar agora","comecar"),14)}{abas("inicio")}')

# ---------- início ----------
RECAIR = sv('refazer',18,1.8)
ANEL = '<button onClick="{{ go.progresso }}" aria-label="Ver progresso" style="position:relative;width:236px;height:236px;align-self:center;flex:none"><svg viewBox="0 0 236 236" width="236" height="236" aria-hidden="true" fill="none" stroke-width="14" stroke-linecap="round" style="display:block;transform:rotate(-90deg)"><circle cx="118" cy="118" r="108" style="stroke:var(--lin)"/><circle cx="118" cy="118" r="108" style="stroke:var(--ac);transition:stroke-dashoffset 1s linear" stroke-dasharray="678.6" stroke-dashoffset="{{ anel }}"/></svg><svg viewBox="0 0 236 236" width="236" height="236" aria-hidden="true" style="position:absolute;inset:0;display:block"><circle cx="{{ pontaX }}" cy="{{ pontaY }}" r="8.5" style="fill:var(--amb);stroke:var(--card);stroke-width:3"/></svg><span style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.15;text-align:center"><span class="peq" style="font-weight:700;letter-spacing:.2px">Seu progresso</span><span style="display:flex;align-items:baseline;gap:6px;margin:4px 0 2px"><span class="num" style="font-size:60px;line-height:1;letter-spacing:-2px">{{ dias }}</span><span style="font-size:20px;font-weight:700">{{ diasRotulo }}</span></span><span class="num" style="font-size:23px;font-weight:700">{{ relogio }}</span><span class="peq" style="margin-top:3px">sem recaída</span></span></button>'
def atalho(e, l, fn): return f'<button class="card" style="align-items:center;gap:2px;padding:10px 4px;min-height:70px" onClick="{{{{ {fn} }}}}"><span style="color:var(--ac)">{G(e,26)}</span><span style="font-size:12.5px;font-weight:700">{l}</span></button>'
CONVITE = '<div class="card" style="background:var(--quente);gap:8px"><h2 style="font-size:15px">Você anotou 3 vezes de madrugada. Quer um plano para esse horário?</h2><div style="display:flex;gap:18px;align-items:center"><button class="txt" style="color:var(--ac);font-weight:700">Criar plano</button><button class="txt">Agora não</button></div></div>'
tela('inicio', f'''<sc-if value="{{{{ salvouM }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="toast" role="status"><span>Momento salvo</span></div></sc-if><div class="topo" style="gap:8px"><button class="chip" onClick="{{{{ trocar }}}}" aria-label="Trocar hábito">{{{{ habito }}}} ▾</button><span style="flex:1"></span><button class="chip" aria-label="Dias seguidos: {{{{ ofensiva }}}}" onClick="{{{{ go.ofensiva }}}}" style="display:flex;align-items:center;gap:5px;border:1px solid color-mix(in srgb,var(--chama) 40%,transparent);background:var(--card);font-weight:800;padding:0 13px"><span style="color:var(--chama);display:flex">{sv("chama",20,2.2).replace("fill=\"none\"","fill=\"currentColor\"")}</span>{{{{ ofensiva }}}}</button></div>
<div class="corpo" style="gap:12px;flex:1;justify-content:space-evenly;padding-top:8px;padding-bottom:8px">{ANEL}
<div style="display:flex;flex-direction:column;align-items:center;gap:6px"><span style="font-size:15px;font-weight:700;color:var(--ac)">{{{{ metaTxt }}}}</span><button class="txt" onClick="{{{{ go.progresso }}}}" style="min-height:32px;padding:0 8px;font-size:13px;color:var(--mut)">Somado: 41 dias · Ver progresso ›</button></div>
<div class="card" style="padding:12px 14px;gap:6px"><div style="min-height:24px;display:flex;align-items:center;justify-content:space-between;gap:8px"><h2 style="white-space:nowrap">{{{{ pergunta }}}}</h2><sc-if value="{{{{ linkResp }}}}" hint-placeholder-val="{{{{ false }}}}"><button style="font-size:15px;font-weight:700;color:var(--ac);white-space:nowrap" onClick="{{{{ go.respirar }}}}">Respirar 1 minuto ›</button></sc-if><sc-if value="{{{{ linkAjuda }}}}" hint-placeholder-val="{{{{ false }}}}"><button style="font-size:15px;font-weight:700;color:var(--ac);white-space:nowrap" onClick="{{{{ ajudaInicio }}}}">Falar com alguém ›</button></sc-if></div><div style="display:flex;justify-content:space-between"><sc-for list="{{{{ humor }}}}" as="h" hint-placeholder-count="5"><button aria-label="{{{{ h.l }}}}" aria-pressed="{{{{ h.sel }}}}" onClick="{{{{ h.tap }}}}" style="width:52px;height:46px;border-radius:16px;font-size:26px;color:{{{{ h.cor }}}};background:{{{{ h.fundo }}}};display:flex;align-items:center;justify-content:center">{SVH("{{ h.d }}", 30)}</button></sc-for></div></div>
<i hidden></i></div>
<div class="rodape" style="padding:6px 32px 0;gap:8px">{btn("sosb",sv("boia",22,1.7)+' SOS: Enfrentando um impulso',"comecarSos"," style=\"font-size:17px;font-weight:600;min-height:54px;border-radius:27px;background:#C2452A;color:#fff\"")}<sc-if value="{{{{ semAviso }}}}" hint-placeholder-val="{{{{ true }}}}">{btn("txt",RECAIR+' Registrar recaída',"go.recai"," style=\"align-self:stretch;display:flex;align-items:center;justify-content:center;gap:7px;padding:0 20px;min-height:46px;font-size:15px;border-radius:23px;background:var(--soft);color:var(--tx)\"")}</sc-if><sc-if value="{{{{ desfazivel }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="pill" role="status"><span>Nova contagem iniciada</span><button onClick="{{{{ desfazer }}}}">Desfazer</button></div></sc-if><sc-if value="{{{{ comemora }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="pill" role="status"><span style="color:var(--chama);display:flex">{sv("chama",18,2)}</span><span>Dias seguidos: {{{{ ofensiva }}}}</span><button onClick="{{{{ go.ofensiva }}}}">Ver</button></div></sc-if></div><div style="height:14px"></div>{abas("inicio")}''')

_blk = S[S.rindex('<sc-if value="{{ t.inicio }}"'):]
_novo = _blk.replace('t.inicio', 't.iniciocomconvite', 1).replace('<i hidden></i>', CONVITE, 1)
assert _novo != _blk
TELAS.append('iniciocomconvite'); S += _novo
BANNER = '<div style="display:flex;align-items:center;gap:8px;background:var(--quente);border-radius:999px;padding:0 6px 0 14px;min-height:44px;font-size:15px;font-weight:700"><span>🏆</span><span style="flex:1">Meta alcançada: 6 horas</span><button class="txt" style="font-weight:700;padding:0 12px">Ok</button></div>'
_meta = _blk.replace('t.inicio', 't.iniciometa', 1).replace('{{ metaTxt }}', '🏆 Meta alcançada: 6 horas', 1)
assert _meta != _blk
TELAS.append('iniciometa'); S += _meta
# ---------- ofensiva ----------
def dias_of():
    d = [('S',1),('T',1),('Q',2),('Q',1),('S',0),('S',-1),('D',-1)]
    out = ''
    for l, v in d:
        cls, ico = ('ok','check') if v == 1 else (('fo','cadeado') if v == 2 else ('',''))
        ico = 'vento' if v == 2 else ico
        miolo = sv(ico,18,1.8) if ico else ('{{ hojeMarca }}' if v == 0 else '')
        extra = ' style="outline:2px solid var(--amb)"' if v == 0 else ''
        out += f'<span>{l}<i class="{cls}"{extra}>{miolo}</i></span>'
    return '<div class="card"><div class="semana">' + out + '</div><span class="peq">Na quarta você usou um dia de folga. Os dias seguidos continuam.</span></div>'
tela('ofensiva', f'''{titulo("Dias seguidos","go.inicio")}<div class="corpo" style="gap:12px"><div style="display:flex;align-items:center;justify-content:center;gap:16px"><span class="medalha" aria-hidden="true" style="width:96px;height:96px;background:var(--quente);color:var(--amb)">{sv("chama",54,1.4)}</span><div><span class="num" style="font-size:56px;line-height:1">{{{{ ofensiva }}}}</span><p>dias seguidos</p></div></div>{dias_of()}<h2>Missões de hoje · {{{{ feitas3 }}}} de 3</h2><div class="lista"><sc-for list="{{{{ missoes }}}}" as="q" hint-placeholder-count="3"><button class="item" onClick="{{{{ q.tap }}}}"><span class="emo" aria-hidden="true">{SVH("{{ q.d }}", 20)}</span><span>{{{{ q.l }}}}</span><span class="{{{{ q.cls }}}} fim" aria-hidden="true">{{{{ q.marca }}}}</span></button></sc-for></div><div class="card" style="flex-direction:row;align-items:center;justify-content:space-between"><div style="display:flex;flex-direction:column"><h2>Dias de folga guardados: 2</h2><span class="peq">Usados sozinhos quando você não entra.</span></div></div><div class="card" style="background:var(--quente)"><h2>Próximo prêmio: 14 dias 🏆</h2><span class="peq">Entrar e ser sincero conta, mesmo num dia de recaída.</span></div></div>''')

# ---------- coisas boas ----------
tela('boas', f'{titulo("Bons hábitos", extra=btn("txt","Editar lista","go.editarboas"))}<div class="corpo" style="gap:12px"><div class="card" style="background:var(--quente);flex-direction:row;align-items:center;gap:14px"><h1 class="num" style="font-size:40px">{{{{ qtBoas }}}}</h1><h2>{{{{ fraseBoas }}}}</h2></div><p>Os simples também contam. Marque o que você fez hoje.</p><div class="lista"><sc-for list="{{{{ boasLista }}}}" as="b" hint-placeholder-count="6"><button class="item" role="checkbox" aria-checked="{{{{ b.sel }}}}" onClick="{{{{ b.tap }}}}" style="min-height:50px"><span class="emo" aria-hidden="true">{SVH("{{ b.d }}", 20)}</span><span>{{{{ b.l }}}}</span><span class="{{{{ b.cls }}}} fim" aria-hidden="true">{{{{ b.marca }}}}</span></button></sc-for></div><div style="height:84px;flex:none"></div></div><button class="fab" aria-label="Novo bom hábito" onClick="{{{{ go.novaboa }}}}">'+sv("mais",26,1.9)+f'</button>{abas("boas")}')
tela('novaboa', f'{titulo("Novo bom hábito","go.boas")}<div class="corpo"><p>Algo simples que você fez ou quer fazer hoje.</p><input class="field" aria-label="Novo bom hábito" placeholder="Ex.: caminhar 10 minutos" value="{{{{ nova }}}}" onChange="{{{{ mudaNova }}}}"></div><div class="rodape">{pri("Adicionar","addBoa")}</div>')

# ---------- SOS ----------
def sos(k, n, t, miolo, prox, rot):
    tela(k, f'<div class="topo">{pontos(n,4)}{fechar()}</div><div class="corpo{' zoom' if n == 1 else ''}"><h1>{t}</h1>{miolo}</div><div class="rodape"><div class="lado">{sec("Estou melhor","go.vitoria")}{pri(rot,prox)}</div>{txt("Registrar recaída","go.recai")}</div>')
sos('sos1', 1, '{{ tituloSos1 }}', '<p>Siga o círculo. Soltar o ar devagar ajuda o corpo a desacelerar.</p><div style="flex:1;display:flex;flex-direction:column;justify-content:center;align-items:center;gap:12px"><div class="respira"><i></i><i></i><strong role="status">{{ fase }}</strong></div><span class="peq num">respiração {{ ciclo }} de 6</span><button class="chip" style="display:flex;align-items:center;gap:8px" aria-pressed="{{ tocando }}" onClick="{{ alternarSom }}">' + sv('som',20,1.7) + '{{ somTxt }}</button><h2 style="font-size:15px;text-align:center">De madrugada, costuma vir mais forte.</h2></div>', 'go.sos2', 'Já respirei')
tela('respirar', f'<div class="topo"><h1 style="flex:1">Respirar</h1>{fechar()}</div><div class="corpo zoom">' + '<p>Siga o círculo. Puxe pelo nariz, solte devagar.</p><div style="flex:1;display:flex;flex-direction:column;justify-content:center;align-items:center;gap:12px"><div class="respira"><i></i><i></i><strong role="status">{{ fase }}</strong></div><span class="peq num">respiração {{ ciclo }} de 6</span><button class="chip" style="display:flex;align-items:center;gap:8px" aria-pressed="{{ tocando }}" onClick="{{ alternarSom }}">' + sv('som',20,1.7) + '{{ somTxt }}</button></div>' + f'</div><div class="rodape">{pri("Concluir","go.inicio")}</div>')
sos('sos2', 2, 'Só observe', f'<p>Isso sobe, chega a um pico e tende a baixar. Observe, sem agir.</p><div style="margin:0 -24px;padding-top:34px;position:relative"><span class="surf" aria-hidden="true" style="position:absolute;left:181px;top:22px;width:28px;height:28px;border-radius:14px;background:var(--sos)"></span>{ondas(120)}</div><h2>Quão forte está agora?</h2>{FACES}<div class="card" style="background:var(--quente)"><h2>{{{{ recado }}}}</h2></div>', 'go.sos3', 'Próximo')
sos('sos3', 3, 'Por que você quer mudar', '<div class="lista"><sc-for list="{{ meusMotivos }}" as="m" hint-placeholder-count="2"><div class="item"><span class="emo" aria-hidden="true">' + SVH('{{ m.d }}', 20) + '</span><h2>{{ m.texto }}</h2></div></sc-for></div><div class="card" style="background:var(--soft);gap:6px"><span class="peq">Pelo seu histórico</span><h2>Você venceu 4 de 5 vontades de madrugada.</h2><span class="peq">O que mais ajudou: beber água · sair do quarto.</span></div><div class="card" style="background:var(--soft);gap:10px"><span class="peq">Seu plano</span><h2 style="font-size:20px">Quando {{ se }}, vou {{ entao }}.</h2><button class="{{ feitoCls }}" style="align-self:flex-start" aria-pressed="{{ feito }}" onClick="{{ marcarFeito }}">{{ feitoTxt }}</button></div>', 'go.sos4', 'Próximo')
def escolha(e, t, s, fn, fundo): return f'<button class="card" style="flex-direction:row;align-items:center;gap:14px;min-height:80px;background:{fundo}" onClick="{{{{ {fn} }}}}"><span style="color:var(--ac)">{G(e,34)}</span><span style="display:flex;flex-direction:column;gap:2px"><h2 style="font-size:18px">{t}</h2><span class="peq">{s}</span></span></button>'
tela('sos4', f'<div class="topo">{pontos(4,4)}{fechar()}</div><div class="corpo"><h1>Como você está agora?</h1><p>Qualquer resposta vale.</p>{escolha("😌","Estou melhor","A vontade baixou","go.vitoria","var(--soft)")}{escolha("🌊","Ainda está forte","Quero mais 5 minutos","maisCinco","var(--card)")}{escolha("🔁","Tive uma recaída","Recomeçar a contagem","go.recai","var(--card)")}</div>')
tela('mais5', f'<div class="topo">{pontos(4,4)}{fechar()}</div><div class="corpo"><h1>Mais 5 minutos</h1><div style="position:relative;width:150px;height:150px;align-self:center;flex:none"><svg viewBox="0 0 150 150" width="150" height="150" aria-hidden="true" fill="none" stroke-width="10" stroke-linecap="round" style="transform:rotate(-90deg)"><circle cx="75" cy="75" r="68" style="stroke:var(--lin)"/><circle cx="75" cy="75" r="68" style="stroke:var(--amb);transition:stroke-dashoffset 1s linear" stroke-dasharray="427.3" stroke-dashoffset="{{{{ anel5 }}}}"/></svg><span class="num" role="timer" style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;font-size:34px;font-weight:800">{{{{ resta }}}}</span></div><p>Escolha uma coisa. Estas costumam ajudar você.</p><div class="blocos"><sc-for list="{{{{ acoes }}}}" as="a" hint-placeholder-count="4"><button class="{{{{ a.cls }}}}" aria-pressed="{{{{ a.sel }}}}" onClick="{{{{ a.tap }}}}"><b>' + SVH('{{ a.d }}', 28) + f'</b>{{{{ a.l }}}}</button></sc-for></div></div><div class="rodape"><div class="lado">{sec("Observar de novo","go.sos2")}{pri("Estou melhor","go.vitoria")}</div>{txt("Falar com alguém","ajudaSos")}</div>')
conf = '<div class="festa" aria-hidden="true">' + ''.join(f'<i style="left:{x}px;background:{c};animation-delay:{d}s"></i>' for x, c, d in [(30,'var(--amb)',0),(70,'var(--ac)',.5),(115,'var(--sos)',.2),(160,'var(--amb)',.8),(205,'var(--ac)',.1),(250,'var(--sos)',.6),(295,'var(--amb)',.3),(345,'var(--ac)',.9)]) + '</div>'
tela('vontadepassou', f'<div class="topo">{pontos(4,4)}{fechar()}</div><div class="corpo centro" style="gap:14px"><h1>Já passou?</h1><p>Você decide se conta como vontade vencida.</p></div><div class="rodape">{pri("Sim, passou","go.vitoria")}{sec("Ainda não","go.sos4")}{txt("Voltar ao início","go.inicio")}</div>')
tela('vitoria', f'{conf}<div class="corpo centro vit" style="gap:16px"><span class="medalha" aria-hidden="true">🏆</span><h1>{{{{ tituloVit }}}}</h1><p>Você sentiu e não agiu.</p><h2>E agora, como ficou?</h2><div style="align-self:stretch">{FACES2}</div><sc-if value="{{{{ temDepois }}}}" hint-placeholder-val="{{{{ false }}}}"><span class="peq" style="font-weight:700">Intensidade: {{{{ antesNome }}}} → {{{{ depoisNome }}}}</span></sc-if><div class="card" style="align-items:center;min-width:200px"><span class="peq">Vontades vencidas</span><h1 class="num" style="font-size:40px">18</h1><span class="peq">+1 hoje</span></div></div><div class="rodape">{pri("Anotar o que ajudou","anotarVitoria")}{txt("Voltar ao início","go.inicio")}</div>')

# ---------- recaída e registro ----------
tela('recai', f'<div class="topo" style="justify-content:flex-end">{fechar()}</div><div class="corpo centro"><span class="medalha" aria-hidden="true">@@refazer</span><h1>Recomeçar faz parte</h1><p>Que bom que você veio contar{{{{ sNome }}}}. Tudo o que você conquistou continua aqui.</p><div class="lista" style="align-self:stretch;text-align:left">{item("✨","Total livre","41 dias")}{item("🏆","Recorde","12 dias")}{item("🌟","Vontades vencidas","18")}</div><div class="card" style="align-self:stretch;background:var(--soft);text-align:left"><span class="peq">Antes de anotar</span><h2>Nas últimas vezes, o que ajudou foi sair do quarto e beber água.</h2></div><div class="card" style="align-self:stretch;background:var(--quente)"><h2>Seus bons hábitos de hoje</h2><span class="peq">{{{{ resumoBoas }}}}</span></div></div><div class="rodape">{pri("Recomeçar agora","recair")}{txt("Cancelar","go.inicio")}</div>')
tela('registro', f'<div class="topo"><h2 style="flex:1;font-size:20px">{{{{ regTitulo }}}}</h2>{fechar("fimRegistro")}</div><div class="corpo" style="gap:10px"><sc-if value="{{{{ ehRecaida }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="card" style="background:var(--soft)"><h2>Não precisa esperar amanhã.</h2><p>Recomeçar agora já conta.</p></div></sc-if><span class="peq">Opcional. O que você costuma sentir já vem marcado.</span><h2>Como você se sentia?</h2>{chips("emocao")}<h2>Onde você estava?</h2>{chips("onde")}<label for="nota" style="font-weight:700;font-size:17px">{{{{ notaTitulo }}}}</label><textarea id="nota" class="field" rows="3" style="resize:none" placeholder="{{{{ notaEx }}}}"></textarea></div><div class="rodape"><div class="lado">{sec("{{ pularTxt }}","fimRegistro")}{pri("Salvar","salvarRegistro")}</div></div>')

# ---------- diário ----------
def semanaNotas():
    dias = [('S',1),('T',1),('Q',1),('Q',0),('S',1),('S',0),('D',0)]
    return '<div class="card" style="gap:10px"><span class="peq">Dias em que você escreveu</span><div class="semana">' + ''.join(f'<span>{d}<i class="{"ok" if on else "nt"}">{sv("lapis",18) if on else ""}</i></span>' for d, on in dias) + '</div></div>'
def semana():
    dias = [('S','ok','onda'),('T','ok','onda'),('Q','re','refazer'),('Q','ok','onda'),('S','nt','lapis'),('S','',''),('D','','')]
    leg = lambda e, t, c: f'<span style="display:flex;align-items:center;gap:5px"><span style="display:flex;color:{c}">{sv(e,14,1.8)}</span>{t}</span>'
    return '<div class="card" style="gap:10px"><div class="semana">' + ''.join(f'<span>{d}<i class="{c}">{sv(e,18) if e else ""}</i></span>' for d, c, e in dias) + '</div><div class="peq" style="display:flex;justify-content:center;gap:14px;flex-wrap:wrap">' + leg('onda','vontade vencida','var(--ac)') + leg('lapis','anotação','var(--mut)') + leg('refazer','recaída','var(--rec-ink)') + '</div></div>'
def stat(e, l, n, t=''): return f'<div class="item"><span class="emo {t}" aria-hidden="true">{G(e,20)}</span><span>{l}</span><span class="fim" style="font-weight:800;font-size:20px;color:var(--ac)">{n}</span></div>'
def resumo7(): return '<div style="display:flex;flex-direction:column;gap:6px"><h2 style="padding-left:4px">Seus últimos 7 dias</h2><div class="lista">' + stat("🤝","SOS usado","3") + stat("🌊","Vontades vencidas","2") + stat("⭐","Dias com bons hábitos","2","amb") + '</div></div>'
tela('anotacao', f'<div class="topo"><h2 style="flex:1;font-size:20px">Nova anotação</h2>{fechar("fimAnotacao")}</div><div class="corpo" style="gap:10px"><label for="anot" style="font-weight:700;font-size:17px">{{{{ anotRotulo }}}}</label><textarea id="anot" class="field" rows="9" style="resize:none" placeholder="Ex.: dia puxado, mas segui firme"></textarea></div><div class="rodape"><div class="lado">{sec("Cancelar","fimAnotacao")}{pri("Salvar","salvarAnotacao")}</div></div>')
tela('diario', f'<sc-if value="{{{{ salvou }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="toast" role="status"><span>Anotação salva</span></div></sc-if>{titulo("Diário", extra=btn("txt","Calendário","go.calendario"))}<div class="corpo"><div class="lista"><button class="item" style="min-height:64px" onClick="{{{{ novaComSugestao }}}}"><span class="emo" aria-hidden="true">'+sv("lapis",20)+f'</span><span style="display:flex;flex-direction:column;gap:1px;text-align:left"><span class="peq">Para começar</span><span style="font-weight:600;color:var(--tx)">Uma coisa boa de hoje</span></span><span class="peq fim">›</span></button></div><div class="lista" style="background:var(--quente)"><button class="item" style="min-height:64px" onClick="{{{{ go.calendario }}}}"><span class="emo" aria-hidden="true">'+sv("relogio",20)+f'</span><span style="display:flex;flex-direction:column;gap:1px;text-align:left;min-width:0"><span class="peq">Há um mês · 17 de novembro</span><span style="font-weight:600;color:var(--tx)">“Lembrei dos meus motivos.”</span></span><span class="peq fim">›</span></button></div><div style="display:flex;flex-direction:column;gap:8px;margin-top:6px"><h2 style="padding-left:4px">Suas anotações</h2><div class="semana" aria-label="Dias em que você escreveu">'+''.join(f'<span>{d}<i class="{"ok" if on else "nt"}" style="width:28px;height:28px;border-radius:14px">{sv("lapis",15) if on else ""}</i></span>' for d, on in [("S",1),("T",1),("Q",1),("Q",0),("S",1),("S",0),("D",0)])+f'</div></div><span class="peq" style="padding-left:4px;font-weight:600">Hoje</span><div class="lista"><div class="item" style="min-height:64px"><span class="emo" aria-hidden="true">'+sv("lapis",20)+f'</span><span style="display:flex;flex-direction:column;gap:1px;min-width:0"><span class="peq">18:10</span><span style="font-weight:600;color:var(--tx);display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">Dia puxado, mas segui firme. Não foi fácil, mas consegui ficar bem.</span></span></div></div><span class="peq" style="padding-left:4px;font-weight:600">Quarta</span><div class="lista"><div class="item" style="min-height:64px"><span class="emo" aria-hidden="true">'+sv("lapis",20)+f'</span><span style="display:flex;flex-direction:column;gap:1px;min-width:0"><span class="peq">21:30</span><span style="font-weight:600;color:var(--tx);display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">Lembrei dos meus motivos e isso ajudou a atravessar a noite.</span></span></div><div class="item" style="min-height:64px"><span class="emo" aria-hidden="true">'+sv("lapis",20)+f'</span><span style="display:flex;flex-direction:column;gap:1px;min-width:0"><span class="peq">07:40</span><span style="font-weight:600;color:var(--tx);display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden">Acordei bem hoje.</span></span></div></div><div style="height:84px;flex:none"></div></div><button class="fab" aria-label="Nova anotação" onClick="{{{{ novoRegistro }}}}">'+ic("M4 20h4L18.5 9.5a2.828 2.828 0 1 0-4-4L4 16v4M13.5 6.5l4 4",26,1.9)+f'</button>{abas("diario")}')
tela('diariovazio', f'{titulo("Diário")}<div class="corpo centro"><span class="medalha" aria-hidden="true">@@caderno</span><h2>Seu diário começa aqui</h2><p>Escreva quando quiser, do seu jeito.</p></div><div class="rodape" style="padding-bottom:14px">{pri("Fazer uma anotação","novoRegistro")}</div>{abas("diario")}')
def calendario():
    return ('<div class="card" style="gap:6px"><div style="display:flex;align-items:center;justify-content:space-between">' + btn("ico", ic(I_B), "nada", ' aria-label="Mês anterior"') + '<h2>Dezembro 2026</h2><span style="width:44px"></span></div>'
      '<div style="display:grid;grid-template-columns:repeat(7,minmax(0,1fr));text-align:center;gap:2px">' + ''.join(f'<span class="peq">{d}</span>' for d in 'STQQSSD') + '<span></span>'
      '<sc-for list="{{ cal }}" as="d" hint-placeholder-count="31"><button aria-label="Dia {{ d.n }}" aria-pressed="{{ d.sel }}" onClick="{{ d.tap }}" style="min-height:44px;border-radius:14px;background:{{ d.fundo }};box-shadow:{{ d.anel }};opacity:{{ d.op }};display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font-weight:600;font-size:14px">{{ d.n }}<i style="width:5px;height:5px;border-radius:3px;background:{{ d.ponto }}"></i></button></sc-for></div></div>')
def stat2(i, l, v): return f'<div class="item"><span class="emo" aria-hidden="true">{sv(i,20)}</span><span>{l}</span><span class="fim" style="font-weight:700;font-size:15px;color:var(--ac);text-align:right">{v}</span></div>'
tela('calendario', f'{titulo("Calendário","go.diario")}<div class="corpo" style="gap:10px">' + calendario() + '<h2 style="padding-left:4px;margin-top:4px">{{ diaTitulo }}</h2><sc-if value="{{ temResumo }}" hint-placeholder-val="{{ true }}"><div class="lista"><div class="item" style="min-height:56px"><span class="emo" aria-hidden="true">' + SVH("{{ diaResumoIco }}", 20) + '</span><span style="font-weight:600;color:var(--tx)">{{ diaResumo }}</span></div></div></sc-if><sc-if value="{{ temMomentos }}" hint-placeholder-val="{{ true }}"><span class="peq" style="padding-left:4px;font-weight:600">Momentos</span><div class="lista"><sc-for list="{{ diaMomentos }}" as="x" hint-placeholder-count="2"><div class="item" style="min-height:60px"><span class="emo" aria-hidden="true">' + SVH("{{ x.d }}", 20) + '</span><span style="display:flex;flex-direction:column;gap:1px;min-width:0"><span class="peq">{{ x.r }}</span><span style="font-weight:600;color:var(--tx)">{{ x.v }}</span></span></div></sc-for></div></sc-if><sc-if value="{{ temNotas }}" hint-placeholder-val="{{ true }}"><span class="peq" style="padding-left:4px;font-weight:600">Anotações</span><div class="lista"><sc-for list="{{ diaNotas }}" as="x" hint-placeholder-count="2"><div class="item" style="min-height:60px"><span class="emo" aria-hidden="true">' + SVH("{{ x.d }}", 20) + '</span><span style="display:flex;flex-direction:column;gap:1px;min-width:0"><span class="peq">{{ x.r }}</span><span style="font-weight:600;color:var(--tx)">{{ x.v }}</span></span></div></sc-for></div></sc-if><sc-if value="{{ diaVazio }}" hint-placeholder-val="{{ false }}"><p style="padding-left:4px">Nada marcado neste dia.</p></sc-if></div>')
tela('editarboas', f'{titulo("Editar lista","go.boas")}<div class="corpo" style="gap:10px"><p>Oculte o que não usa. O que já foi marcado continua no calendário.</p><div class="lista"><sc-for list="{{{{ editaveis }}}}" as="e" hint-placeholder-count="8"><div class="item"><span>{{{{ e.l }}}}</span><button class="txt fim" style="padding:0 8px" onClick="{{{{ e.tap }}}}">{{{{ e.acao }}}}</button></div></sc-for></div></div><div class="rodape">{pri("Pronto","go.boas")}</div>')

def barras():
    v = [('6h',12,''),('10h',20,''),('14h',34,''),('18h',46,''),('22h',84,'pico'),('2h',22,'')]
    return '<div class="barras" role="img" aria-label="Vontades por horário, pico às 22 horas">' + ''.join(f'<div><i class="{c}" style="height:{h}px"></i>{l}</div>' for l, h, c in v) + '</div>'
tela('padroes', f'{titulo("Padrões","go.progresso")}<div class="corpo"><div class="card"><span class="peq">Horário das vontades</span>{barras()}</div><div class="lista">{item("🥱","Tédio","6 vezes")}{item("😰","Ansiedade","3 vezes")}{item("🛏️","Na cama, sozinho","5 vezes")}</div><div class="card"><span class="peq">Humor e vontades</span><h2>Nos dias em que você marcou “mal”, anotou mais vontades: 5 de 7.</h2><span class="peq">Com poucos dias marcados, o texto fica mais cauteloso.</span></div><div class="card" style="background:var(--soft)"><span class="peq">Pensou "eu nunca consigo"?</span><h2>Os fatos: 18 vontades vencidas.</h2></div></div><div class="rodape">{pri("Criar um plano para isso","go.novoplano")}</div>')

# ---------- planos ----------
def plano(e, q, a, k): return f'<div class="card" style="flex-direction:row;align-items:center;gap:12px"><button style="display:flex;gap:12px;align-items:center;flex:1;min-height:52px;text-align:left" onClick="{{{{ go.editarplano }}}}"><span class="emo" aria-hidden="true">{G(e,20)}</span><span style="display:flex;flex-direction:column"><span class="peq">{q}</span><h2>{a}</h2></span></button><button role="switch" aria-label="Plano ativo" aria-checked="{{{{ sw.{k}.on }}}}" onClick="{{{{ sw.{k}.tap }}}}" style="min-height:44px"><span class="{{{{ sw.{k}.cls }}}}" style="display:block"></span></button></div>'
tela('planos', f'{titulo("Planos")}<div class="corpo"><p>Suas respostas prontas para a hora difícil.</p>{plano("🌙","Quando {{ se }}","vou {{ entao }}","p1")}{plano("🔁","Quando pensar “já estraguei o dia”","recomeço agora","p2")}<sc-for list="{{{{ planosNovos }}}}" as="n" hint-placeholder-count="0"><div class="card" style="gap:2px"><span class="peq">Quando {{{{ n.se }}}}</span><h2>vou {{{{ n.entao }}}}</h2></div></sc-for><div style="height:84px;flex:none"></div></div><button class="fab" aria-label="Novo plano" onClick="{{{{ go.novoplano }}}}">'+sv("mais",26,1.9)+f'</button>{abas("planos")}')
tela('novoplano', f'{titulo("Novo plano","go.planos")}<div class="corpo">{formplano()}</div><div class="rodape">{pri("Salvar plano","salvarNovo")}</div>')
tela('editarplano', f'{titulo("Editar plano","go.planos")}<div class="corpo"><div class="card"><label class="peq" for="s3">Quando acontecer…</label><textarea id="s3" class="field" rows="2" style="resize:none" value="{{ se }}" onChange="{{ mudaSe }}"></textarea><label class="peq" for="e3">eu vou…</label><input id="e3" class="field" value="{{ entao }}" onChange="{{ mudaEntao }}"></div></div><div class="rodape">{pri("Salvar","go.planos")}{txt("Apagar plano","go.planos")}</div>')

# ---------- progresso e ajustes ----------
def mini(e, v, l, k): return f'<button class="card {{{{ info{k.capitalize()}Cls }}}}" aria-expanded="{{{{ info{k.capitalize()}On }}}}" onClick="{{{{ info{k.capitalize()}Tap }}}}" style="align-items:center;gap:0;padding:12px 4px;text-align:center"><span aria-hidden="true" style="color:var(--ac);display:flex">{G(e,24)}</span><h2 class="num">{v}</h2><span class="peq">{l}</span></button>'
def painel(k, txt, link=''): return f'<sc-if value="{{{{ info{k.capitalize()}On }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="card info" style="background:var(--soft);border:1px solid color-mix(in srgb,var(--ac) 35%,transparent);gap:6px"><span style="font-size:14.5px;line-height:1.45;color:var(--tx)">{txt}</span>{link}</div></sc-if>'
tela('progresso', f'{titulo("Progresso","go.inicio")}<div class="corpo"><div style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px">{mini("✨","41 dias","somado","total")}{mini("🏆","12 dias","recorde","recorde")}{mini("🌟","18","vencidas","venc")}</div>{painel("total","Tempo total sem recaída, somando todas as contagens. Esse total nunca diminui.")}{painel("recorde","Sua contagem mais longa até hoje.")}{painel("venc","Vezes em que você sentiu a vontade e não agiu.",btn("txt","Ver no Diário","go.diario"))}<button class="txt" style="text-align:left;padding:0;color:var(--tx)" onClick="{{{{ infoMelhoresTap }}}}" aria-expanded="{{{{ infoMelhoresOn }}}}"><h2>Seus melhores tempos ›</h2></button>{painel("melhores","Suas três contagens mais longas e o mês em que terminaram.")}<div class="lista"><div class="item"><span style="font-size:24px" aria-hidden="true">🥇</span><h2>12 dias</h2><span class="peq fim">outubro</span></div><div class="item"><span style="font-size:24px" aria-hidden="true">🥈</span><h2>9 dias</h2><span class="peq fim">novembro</span></div><div class="item"><span style="font-size:24px" aria-hidden="true">🥉</span><h2>6 dias</h2><span class="peq fim">novembro</span></div></div><button class="txt" style="text-align:left;padding:0;color:var(--tx)" onClick="{{{{ infoMarcosTap }}}}" aria-expanded="{{{{ infoMarcosOn }}}}"><h2>Marcos ›</h2></button>{painel("marcos","Metas de tempo sem recaída. Quando você recomeça, elas voltam a contar do começo; o que você já alcançou fica no recorde e no total.")}<div class="lista">{item("✅","1 dia","feito")}{item("✅","2 dias","feito")}{item("🎯","3 dias","o próximo")}{item("🎯","5 dias","")}{item("🎯","7 dias","")}</div>{resumo7()}<div class="lista">{linha("🧭","Padrões","›","go.padroes")}</div><div class="card"><span class="peq">Seus últimos períodos (dias)</span><div class="barras" role="img" aria-label="Períodos: 2, 5, 12, 6, 9 e 3 dias" style="height:72px">' + ''.join(f'<div><i class="{c}" style="height:{n*3}px"></i>{n}</div>' for n, c in [(2,''),(5,''),(12,'pico'),(6,''),(9,''),(3,'')]) + '</div></div></div>')
def grupo(t, itens): return f'<div style="display:flex;flex-direction:column;gap:6px"><span class="peq" style="padding-left:14px;font-weight:600">{t}</span><div class="lista">{itens}</div></div>'
tela('ajustes', f'{titulo("Ajustes")}<div class="corpo" style="gap:14px">{grupo("Meu caminho", linha("✍️","Seu nome","{{ nomeRotulo }} ›","go.meunome")+linha("🎯","O que quero mudar","{{ qtHabitos }} ›","go.meushabitos")+linha("💚","Meus motivos","{{ qtMotivos }} ›","go.meusmotivos")+linha("🌊","Meus momentos difíceis","›","go.meusmomentos")+linha("🤝","Falar com alguém","›","ajudaAjustes"))}{grupo("Preferências", linha("🔔","Lembretes e horários","›","go.lembretes")+linha("🎨","Aparência","{{ marcaNome }} ›","go.aparencia")+chave("facial","Face ID","face")+chave("olhooff","Modo discreto","nome"))}{grupo("Conta", linha("usuario","Conta e dados","Sincronizado ›","go.conta"))}<span class="peq" style="text-align:center;padding:4px 0 10px">Limiar · versão {VERSAO}</span></div>{abas("ajustes")}')
tela('lembretes', f'{titulo("Lembretes","go.ajustes")}<div class="corpo"><div class="card" style="flex-direction:row;gap:12px;align-items:flex-start">{logo(34)}<div style="display:flex;flex-direction:column;gap:2px"><span class="peq">Limiar · 21:30</span><h2>{{{{ dias }}}} dias sem recaída.</h2></div></div><h2>Quando a vontade costuma vir?</h2>{chips("horarios")}<span class="peq">Avisamos às {{{{ horasAviso }}}}, um pouco antes.</span><div class="lista">{chave("✍️","Marcar bons hábitos","lembrete")}{chave("💬","Frase de incentivo","frase")}{chave("🔒","Texto discreto","discreto")}{linha("🔔","Ver exemplos","›","go.notificacoes")}</div></div>{abas("ajustes")}')
def aviso(h, t, sub, fn): return f'<button class="card" style="flex-direction:row;gap:12px;align-items:flex-start" onClick="{{{{ {fn} }}}}">{logo(34)}<span style="display:flex;flex-direction:column;gap:2px"><span class="peq">Limiar · {h}</span><h2>{t}</h2><span class="peq">{sub}</span></span></button>'
tela('notificacoes', f'{titulo("Seu dia","go.lembretes")}<div class="corpo" style="gap:10px"><p>Exemplos de avisos. Toque para responder.</p>{aviso("08:00","Como você acordou hoje{{ sNome }}?","Um toque e pronto.","go.inicio")}{aviso("15:00","Algum bom hábito até agora?","Os pequenos contam.","go.boas")}{aviso("{{ horaRisco }}","{{ dias }} dias sem recaída.","Cheguei um pouco antes. Respiramos um minuto?","comecarSos")}{aviso("22:00","{{ ofensiva }} dias seguidos","Passe por aqui quando puder.","go.ofensiva")}</div>')
tela('meushabitos', f'{titulo("O que quero mudar","go.ajustes")}<div class="corpo">{blocos("habitos")}</div><div class="rodape">{pri("Salvar","go.ajustes")}</div>')
tela('meusmotivos', f'{titulo("Meus motivos","voltarMotivos")}<div class="corpo">{blocos("motivos")}</div><div class="rodape">{pri("Salvar","voltarMotivos")}</div>')
def cartao(k, n, d, cores): return f'<button class="{{{{ mc.{k} }}}}" onClick="{{{{ usar.{k} }}}}" style="flex-direction:row;align-items:center;gap:14px;min-height:76px"><span aria-hidden="true" style="display:flex">' + ''.join(f'<i style="width:30px;height:30px;border-radius:15px;background:{c};margin-right:-8px;border:2px solid var(--card)"></i>' for c in cores) + f'</span><span style="display:flex;flex-direction:column;margin-left:8px"><h2>{n}</h2><span class="peq">{d}</span></span></button>'
tela('aparencia', f'{titulo("Aparência","go.ajustes")}<div class="corpo" style="gap:10px"><h2>Tema</h2>{cartao("mare","Maré","O oficial do Limiar",["#0E6B62","#F2A516","#FF6F4E"])}{cartao("portal","Portal","Anil e âmbar",["#35398F","#FFB547","#FF6B57"])}{cartao("aurora","Aurora","Petróleo e pêssego",["#14506B","#FF9361","#C93A27"])}<h2>Luz</h2><div class="chips"><button class="{{{{ tc.claro }}}}" onClick="{{{{ temaClaro }}}}">Claro</button><button class="{{{{ tc.escuro }}}}" onClick="{{{{ temaEscuro }}}}">Escuro</button><button class="chip" onClick="{{{{ temaAuto }}}}">Automático</button></div></div>')
def dobra(k, t, uso, g): return f'<div class="card" style="gap:10px"><button onClick="{{{{ dob.{k}.tap }}}}" aria-expanded="{{{{ dob.{k}.aberto }}}}" style="display:flex;align-items:center;gap:12px;text-align:left;min-height:64px"><span style="display:flex;flex-direction:column;gap:3px;flex:1"><h2>{t}</h2><span class="peq">{uso}</span><span style="font-weight:700;color:var(--ac)">{{{{ dob.{k}.resumo }}}}</span></span><span class="peq" aria-hidden="true">{{{{ dob.{k}.sinal }}}}</span></button><sc-if value="{{{{ dob.{k}.aberto }}}}" hint-placeholder-val="{{{{ false }}}}">{chips(g)}</sc-if></div>'
tela('meusmomentos', f'{titulo("Momentos difíceis","go.ajustes")}<div class="corpo" style="gap:10px"><p>Três respostas que o app usa para ajudar na hora certa. Toque para mudar.</p>{dobra("horarios","Quando costuma vir","Para avisar um pouco antes.","horarios")}{dobra("gatilhos","O que você costuma sentir","Para montar seu plano e adiantar o registro.","gatilhos")}{dobra("alivio","O que ajuda você","Aparece primeiro no SOS.","alivio")}</div><div class="rodape">{pri("Pronto","go.ajustes")}</div>')
tela('ajuda', f'{titulo("Falar com alguém","voltarAjuda")}<div class="corpo"><p>Uma conversa curta já muda o momento.</p><sc-if value="{{{{ daInicio }}}}" hint-placeholder-val="{{{{ false }}}}">{btn("sec","Respirar 1 minuto antes","go.respirar")}</sc-if><div class="card"><h2>CVV · 188</h2><p>Conversa gratuita, 24 horas.</p>{btn("sec","Ligar 188","nada")}</div><div class="card"><h2>Um profissional</h2><p>Psicólogos ajudam a entender o que há por trás do hábito.</p></div></div>')
tela('importar', f'{titulo("Importar backup","go.conta")}<div class="corpo"><p>Restaura o arquivo que você gerou em Exportar meus dados: contagens, anotações, planos e escolhas.</p><p>O que está neste iPhone agora é substituído pelo conteúdo do arquivo. O seu nome só muda se o arquivo tiver um.</p></div><div class="rodape">{pri("Escolher arquivo","go.conta")}</div>')
tela('exportar', f'{titulo("Exportar meus dados","go.conta")}<div class="corpo"><p>Gera um arquivo com tudo o que está guardado neste iPhone: contadores, anotações, planos e escolhas.</p><p>Você decide para onde vai. Guarde em local seguro: o conteúdo é pessoal.</p></div><div class="rodape">{pri("Compartilhar arquivo","go.conta")}</div>')
# ---------- conta (no app desde a 1.3.0) ----------
def campo(i, rot, ph, bind, muda, tipo='text', extra=''): return f'<div class="card"><label class="peq" for="{i}">{rot}</label><input id="{i}" class="field" type="{tipo}" value="{{{{ {bind} }}}}" onChange="{{{{ {muda} }}}}" placeholder="{ph}" autocomplete="off" {extra}></div>'
ERRO = '<sc-if value="{{ temErro }}" hint-placeholder-val="{{ false }}"><span class="aviso-c" role="alert">{{ erroConta }}</span></sc-if>'
def hero(ic_, t, sub_=''): return f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;text-align:center;padding:10px 0 6px"><span class="medalha" style="width:84px;height:84px;border-radius:42px" aria-hidden="true">{sv(ic_,38)}</span><h1>{t}</h1>' + (f'<p>{sub_}</p>' if sub_ else '') + '</div>'
def topov(back): return f'<div class="topo">{voltar(back)}</div>'
def campo2(i, rot, ph, bind, muda, senha=False, extra='', botao=True):
    tipo = '{{ tipoSenha }}' if senha else 'email'
    ver = '<button class="ver" onClick="{{ verSenha }}">{{ rotVer }}</button>' if (senha and botao) else ''
    return f'<div style="display:flex;flex-direction:column;gap:6px"><div style="display:flex;align-items:center;justify-content:space-between"><label class="peq" for="{i}">{rot}</label>{ver}</div><input id="{i}" class="field" type="{tipo}" value="{{{{ {bind} }}}}" onChange="{{{{ {muda} }}}}" placeholder="{ph}" autocomplete="off" {extra}></div>'
def seg(on): return '<div class="seg" role="tablist"><button class="' + ('on' if on == 'e' else '') + '" onClick="{{ go.entraremail }}">Entrar</button><button class="' + ('on' if on == 'c' else '') + '" onClick="{{ go.criarconta }}">Criar conta</button></div>'
def cabeca(t, sub_): return f'<div style="display:flex;flex-direction:column;gap:6px;padding:4px 0 2px"><h1>{t}</h1><p>{sub_}</p></div>'
F_EMAIL = campo2('em','E-mail','voce@email.com','email','mudaEmail')
F_SENHA = campo2('sn','Senha','Sua senha','senha','mudaSenha',True)
F_SENHA_N = campo2('sn','Senha','Pelo menos 8 caracteres','senha','mudaSenha',True)
F_SENHA2 = campo2('s2','Repetir senha','Repita a senha','senha2','mudaSenha2',True,'',False)
ACEITE = '<div class="aceite"><button class="cxb" role="checkbox" aria-checked="{{ aceite }}" aria-label="Aceitar os Termos de Uso e a Política de Privacidade" onClick="{{ tocaAceite }}"><span class="cx {{ cxCls }}" aria-hidden="true">' + sv('check',18,2.6) + '</span></button><span style="font-size:14px;line-height:1.45;color:var(--tx);padding-top:1px">Li e concordo com os <button class="lnk" onClick="{{ abrirTermos }}">Termos de Uso</button> e a <button class="lnk" onClick="{{ abrirPriv }}">Política de Privacidade</button>.</span></div>'
EMAIL = campo('em','E-mail','voce@email.com','email','mudaEmail','email')
CAMPO_COD = campo("cd","Código","000000","codigo","mudaCodigo","text",'inputmode="numeric" maxlength="6"')
tela('entrar', f'<div class="topo">{voltar("go.bem")}</div><div class="corpo centro" style="gap:26px">{logo(96)}<div style="display:flex;flex-direction:column;gap:8px;align-items:center"><h1>Entrar ou criar conta</h1><p style="text-align:center">Guarde seu progresso e acesse de qualquer aparelho.</p></div><div class="lista" style="align-self:stretch;text-align:left">{item("nuvem","Dados guardados com segurança","")}{item("celular","Acesso em qualquer aparelho","")}{item("cadeado","Só você vê o que é seu","")}</div></div><div class="rodape" style="gap:12px">{ACEITE}{ERRO}<button class="{{{{ clsApl }}}}" onClick="{{{{ entrarApple }}}}">{APPLE}Continuar com a Apple</button><button class="{{{{ clsGoo }}}}" onClick="{{{{ entrarGoogle }}}}">{GOOGLE}Continuar com o Google</button><button class="{{{{ clsGoo }}}}" onClick="{{{{ irEmail }}}}">{sv("email",24)}Continuar com e-mail</button></div>')
tela('portao', f'<div class="corpo centro" style="gap:26px;padding-top:40px">{logo(96)}<div style="display:flex;flex-direction:column;gap:8px;align-items:center"><h1>Entre na sua conta</h1><p style="text-align:center">Seus dados deste iPhone serão guardados nela.</p></div><div class="lista" style="align-self:stretch;text-align:left">{item("nuvem","Dados guardados com segurança","")}{item("celular","Acesso em qualquer aparelho","")}{item("cadeado","Só você vê o que é seu","")}</div></div><div class="rodape" style="gap:12px">{ACEITE}{ERRO}<button class="{{{{ clsApl }}}}" onClick="{{{{ entrarApplePortao }}}}">{APPLE}Continuar com a Apple</button><button class="{{{{ clsGoo }}}}" onClick="{{{{ entrarGoogle }}}}">{GOOGLE}Continuar com o Google</button><button class="{{{{ clsGoo }}}}" onClick="{{{{ irEmailPortao }}}}">{sv("email",24)}Continuar com e-mail</button></div>')
tela('entraremail', f'{topov("voltarEmailConta")}<div class="corpo" style="gap:16px">{cabeca("Entrar com e-mail","Informe seu e-mail e sua senha.")}{seg("e")}<div class="card" style="gap:14px">{F_EMAIL}{F_SENHA}</div>{ERRO}<button class="pri med" onClick="{{{{ entrarEmail }}}}">Entrar</button><button class="txt" onClick="{{{{ go.recuperar }}}}">Esqueci a senha</button></div>')
tela('criarconta', f'{topov("go.entrar")}<div class="corpo" style="gap:16px">{cabeca("Criar conta","Enviaremos um código para confirmar seu e-mail.")}{seg("c")}<div class="card" style="gap:14px">{F_EMAIL}{F_SENHA_N}{F_SENHA2}</div>{ERRO}<button class="pri med" onClick="{{{{ criarConta }}}}">Criar conta</button></div>')
tela('codigo', f'{topov("go.entraremail")}<div class="corpo">{hero("email","Digite o código","Enviamos um código de 6 dígitos para {{ emailMostrado }}.")}{CAMPO_COD}{ERRO}<span class="peq" style="text-align:center">Não recebeu? Confira o spam ou reenvie o código.</span></div><div class="rodape">{pri("Confirmar","confirmarCodigo")}{txt("Reenviar código","nada")}</div>')
tela('recuperar', f'{topov("go.entraremail")}<div class="corpo">{hero("cadeado","Recuperar senha","Informe o e-mail da conta. Enviaremos um código para redefinir a senha.")}{EMAIL}{ERRO}</div><div class="rodape">{pri("Enviar código","enviarRecup")}</div>')
tela('novasenha', f'<div class="topo"></div><div class="corpo" style="gap:16px">{cabeca("Nova senha","Use pelo menos 8 caracteres.")}<div class="card" style="gap:14px">{F_SENHA_N}{F_SENHA2}</div>{ERRO}<button class="pri med" onClick="{{{{ salvarSenha }}}}">Salvar senha</button></div>')
tela('sincronizando', f'<div class="corpo centro" style="gap:22px">{logo(110)}<h1>Guardando seus dados</h1><p style="text-align:center">Isso leva alguns segundos.</p><div class="prog" aria-hidden="true"><i></i></div></div><div class="rodape">{pri("Continuar","fimSync")}</div>')
tela('semconexao', f'<div class="corpo centro" style="gap:16px"><span class="medalha" aria-hidden="true">{sv("wifi-off",44)}</span><h1>Sem conexão</h1><p style="text-align:center">O primeiro acesso precisa de internet. Depois, o app também funciona sem conexão.</p></div><div class="rodape">{pri("Tentar de novo","go.entrar")}</div>')
tela('conta', f'{titulo("Conta e dados","go.ajustes")}<div class="corpo" style="gap:14px"><div class="lista">{item("email","Entrou com","E-mail · {{ emailMostrado }}")}{item("nuvem","Última sincronização","agora")}</div>{grupo("Seus dados", linha("cadeado","Chave de recuperação","Guardar ›","go.chaveconta")+linha("📤","Exportar meus dados","›","go.exportar")+linha("📥","Importar backup","›","go.importar"))}{grupo("", linha("caderno","Termos de Uso","›","abrirTermos")+linha("cadeado","Política de Privacidade","›","abrirPriv"))}{grupo("", linha("sair","Sair da conta","›","go.sair")+linha("lixo","Excluir conta e dados","›","go.excluirconta"))}</div>')

PALAVRAS=["lago","pedra","vento","farol","cobre","trigo","ponte","musgo","areia","nuvem","campo","brisa"]
def grade_chave():
    return '<div class="lista" style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px 14px;padding:14px 18px">'+''.join(f'<span style="font-size:18px;font-weight:600"><span style="color:var(--ap);font-weight:400;font-size:14px;display:inline-block;min-width:26px">{i+1}.</span>{w}</span>' for i,w in enumerate(PALAVRAS))+'</div>'
tela('chave', f'<div class="corpo centro" style="gap:14px"><span class="medalha" aria-hidden="true">@@cadeado</span><h1>Guarde sua chave de recuperação</h1><p style="text-align:center">Seus dados ficam protegidos com uma chave que só você tem. Ela já está salva no seu iCloud. Guarde uma cópia: é a única forma de recuperar tudo se você perder o acesso.</p></div><div class="rodape">{pri("Ver e guardar a chave","go.chaveconta")}{txt("Agora não","go.inicio")}</div>')
tela('chaveconta', f'{titulo("Chave de recuperação","go.conta")}<div class="corpo" style="gap:14px"><p>São 12 palavras, nesta ordem. Anote em papel ou guarde no seu gerenciador de senhas. Nunca mande para ninguém: o Limiar não consegue recuperar seus dados sem elas.</p>{grade_chave()}<span class="peq">Com ela, você abre sua conta em outro celular, inclusive Android.</span></div><div class="rodape">{pri("Copiar chave","nada")}{txt("Já guardei","go.conta")}</div>')
tela('chaveentrar', f'<div class="corpo" style="gap:14px"><span class="medalha" aria-hidden="true">@@cadeado</span><h1>Digite sua chave</h1><p>Sua conta já tem dados protegidos e este aparelho ainda não tem a chave. Digite as 12 palavras.</p><textarea id="chv" class="field" rows="4" style="resize:none" placeholder="lago pedra vento farol…"></textarea><span class="peq">Essa chave não confere. Confira as palavras e a ordem. Nada foi alterado.</span></div><div class="rodape">{pri("Continuar","go.inicio")}{txt("Começar de novo","go.excluirconta")}</div>')

def _anel(f, tam=150, esp=11, centro=''):
    import math
    r=tam/2-esp/2-2; c=tam/2; L=2*math.pi*r
    px=c+r*math.sin(2*math.pi*f); py=c-r*math.cos(2*math.pi*f)
    return (f'<div style="position:relative;width:{tam}px;height:{tam}px;align-self:center;flex:none">'
      f'<svg viewBox="0 0 {tam} {tam}" width="{tam}" height="{tam}" aria-hidden="true" fill="none" stroke-width="{esp}" stroke-linecap="round" style="display:block;transform:rotate(-90deg)">'
      f'<circle cx="{c}" cy="{c}" r="{r}" style="stroke:var(--lin)"/><circle cx="{c}" cy="{c}" r="{r}" style="stroke:var(--ac)" stroke-dasharray="{L:.1f}" stroke-dashoffset="{L*(1-f):.1f}"/></svg>'
      f'<svg viewBox="0 0 {tam} {tam}" width="{tam}" height="{tam}" aria-hidden="true" style="position:absolute;inset:0"><circle cx="{px:.1f}" cy="{py:.1f}" r="{esp/2+1.5}" style="fill:var(--amb);stroke:var(--card);stroke-width:3"/></svg>'
      f'<span style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.1;text-align:center">{centro}</span></div>')
_cen='<span style="display:flex;align-items:baseline;gap:4px"><span class="num" style="font-size:38px;line-height:1;letter-spacing:-1px">2</span><span style="font-size:14px;font-weight:700">dias</span></span><span class="num" style="font-size:16px;font-weight:700">05:20:11</span><span class="peq">sem recaída</span>'
def _cartao(letra, nome, corpo):
    return f'<div class="card" style="display:flex;flex-direction:column;gap:10px;align-items:stretch"><span style="font-weight:800;font-size:15px">{letra} · {nome}</span>{corpo}</div>'
_trilha=''.join(f'<span style="display:flex;flex-direction:column;align-items:center;gap:3px"><i style="width:{12 if i==3 else 9}px;height:{12 if i==3 else 9}px;border-radius:9px;background:{"var(--amb)" if i==3 else ("var(--ac)" if i<3 else "var(--lin)")}"></i><span class="peq" style="font-size:11px;{"font-weight:800;color:var(--tx)" if i==3 else ""}">{n}</span></span>' for i,n in enumerate(["1 h","6 h","1 d","3 d","7 d"]))
_A=_cartao("A","Anel por meta + \"faltam\"", _anel(48.7/72)+'<div style="text-align:center"><div style="font-size:15px;font-weight:700;color:var(--ac)">Próxima meta: 3 dias</div><div class="peq">faltam 18 h 40 min</div></div>')
_B=_cartao("B","Anel por meta + trilha de metas", _anel(48.7/72)+'<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:0 6px">'+_trilha+'</div><div style="text-align:center"><div style="font-size:15px;font-weight:700;color:var(--ac)">Próxima meta: 3 dias</div><div class="peq">faltam 18 h 40 min</div></div>')
_C=_cartao("C","Anel do dia (24 h) + meta em texto", _anel(5.33/24)+'<div style="text-align:center"><div class="peq">O anel completa a cada dia</div><div style="font-size:15px;font-weight:700;color:var(--ac);margin-top:2px">3 dias em 18 h 40 min</div></div>')
tela('anelopcoes', f'{titulo("Anel do Início: 3 jeitos","go.inicio")}<div class="corpo" style="gap:14px"><p>Mesmo contador (2 dias e 5 h) nos três. Escolha o que mais combina.</p>{_A}{_B}{_C}</div>')

tela('sair', f'<div class="corpo centro" style="gap:14px"><span class="medalha" aria-hidden="true">{sv("sair",44)}</span><h1>Sair da conta?</h1><p style="text-align:center">Os dados deste iPhone serão removidos. Eles continuam na sua conta e voltam quando você entrar de novo.</p><p class="peq" style="text-align:center">Sua chave de recuperação está guardada?</p>{txt("Ver minha chave","go.chaveconta")}</div><div class="rodape">{pri("Continuar logado","go.conta")}{txt("Sair","go.entrar")}</div>')
tela('excluirconta', f'<div class="corpo centro" style="gap:14px"><span class="medalha" aria-hidden="true">@@lixo</span><h1>Excluir conta?</h1><p style="text-align:center">Sua conta e seus registros serão apagados, também deste iPhone. Esta ação é permanente.</p><p class="peq" style="text-align:center">Quer uma cópia? Exporte antes, em Conta e dados.</p><p class="peq" style="text-align:center">Sua chave de recuperação está guardada?</p>{txt("Ver minha chave","go.chaveconta")}</div><div class="rodape">{pri("Manter minha conta","go.conta")}{txt("Excluir minha conta","apagarTudo")}</div>')
tela('excluirerro', f'<div class="corpo centro" style="gap:14px"><span class="medalha" aria-hidden="true">@@lixo</span><h1>Excluir conta?</h1><p style="text-align:center">Sua conta e seus registros serão apagados, também deste iPhone. Esta ação é permanente.</p><p class="peq" style="text-align:center">Quer uma cópia? Exporte antes, em Conta e dados.</p><p class="peq" style="text-align:center">Sua chave de recuperação está guardada?</p>{txt("Ver minha chave","go.chaveconta")}<span class="aviso-c" role="alert">Não deu para excluir agora. Confira a conexão. Nada foi apagado.</span></div><div class="rodape">{pri("Manter minha conta","go.conta")}{txt("Excluir minha conta","apagarTudo")}</div>')
def ponto(t, d): return f'<div class="card" style="gap:4px"><h2>{t}</h2><span class="peq" style="font-size:14.5px;color:var(--tx)">{d}</span></div>'
tela('termos', f'{titulo("Termos de Uso","voltarTermos")}<div class="corpo" style="gap:10px"><span class="peq" style="padding-left:4px">Resumo · versão 1 · aceito em 18/12/2026</span>{ponto("O que é o Limiar","Um app de apoio para acompanhar hábitos e atravessar momentos de vontade. Não substitui acompanhamento profissional.")}{ponto("Sua conta","Você é responsável por manter o acesso à sua conta em segurança.")}{ponto("O que você registra","Seus registros são seus. Você pode exportar e excluir quando quiser.")}{ponto("Mudanças","Se os termos mudarem, pedimos um novo aceite antes de continuar.")}{btn("sec","Ler texto completo","nada")}</div>')
tela('privacidade', f'{titulo("Política de Privacidade","voltarTermos")}<div class="corpo" style="gap:10px"><span class="peq" style="padding-left:4px">Resumo · versão 1 · 18/12/2026</span>{ponto("Dados que guardamos","O que você registra no app (contadores, anotações, humor, planos e escolhas) e o e-mail da conta.")}{ponto("Para que usamos","Somente para o app funcionar e sincronizar entre os seus aparelhos.")}{ponto("Quem tem acesso","Só você. Não vendemos nem compartilhamos seus dados.")}{ponto("Seus direitos","Exportar, corrigir e excluir seus dados e sua conta, dentro do app.")}{btn("sec","Ler texto completo","nada")}</div>')
tela('novostermos', f'<div class="topo"></div><div class="corpo" style="gap:18px">{hero("check","Atualizamos nossos termos","Para continuar, leia e aceite a versão mais recente.")}<div class="lista">{linha("caderno","Termos de Uso","v2 ›","abrirTermos")}{linha("cadeado","Política de Privacidade","v2 ›","abrirPriv")}</div>{ACEITE}{ERRO}</div><div class="rodape"><button class="{{{{ clsPri }}}}" onClick="{{{{ continuarTermos }}}}">Continuar</button>{txt("Sair da conta","go.entrar")}</div>')
tela('bloqueio', f'<div class="corpo centro">{logo(150)}<span style="font-family:Sora,Inter,sans-serif;font-weight:700;font-size:40px;color:var(--ac);letter-spacing:-1px">Limiar</span></div>{mar(pri("Entrar com Face ID","go.inicio"))}')

import re
S = re.sub(r'@@(\w+)', lambda m: sv(m.group(1), 60, 1.2), S)

JS = r'''
class Component extends DCLogic {
  state = { boas: [], extras: [], nova: '',  sel: { habitos: ['Redes sociais','Pornografia'], motivos: ['Dormir melhor','Estar presente'], onde: [], quem: [], emocao: [], precisa: [], horarios: ['Noite'], locais: [], gatilhos: ['Tédio'], alivio: ['Respirar','Mudar de cômodo'] }, nivel: 2, sw: { nome: false, discreto: true, face: false, lembrete: true, frase: true, p1: true, p2: true, venci: false }, feitas: [] };
  get fixo(){ const f = this.props.fixo; return f === true || f === 'true'; }
  componentDidMount(){
    this.base = Date.now() - (3*86400+7*3600+12*60)*1000; this.t0 = Date.now();
    if (!this.fixo) { try { const r = JSON.parse(localStorage.getItem('limiar.proto.v1') || 'null'); if (r && typeof r === 'object') this.setState({ ...r, t0: Date.now() }); } catch (e) {} }
    if (!this.fixo) { try { window.claude && window.claude.use('db').then((db) => { if (!db) return; this.ref = db.doc('pieces/estado'); this.ref.get().then((sn) => { const d = sn.exists ? sn.data() : null; let loc = 0; try { loc = +localStorage.getItem('limiar.proto.em') || 0; } catch (e) {} if (d && d.estado && (d.em || 0) > loc) { try { this.setState({ ...JSON.parse(d.estado), t0: Date.now() }); } catch (e) {} } this.dbPronto = true; }).catch(() => {}); }).catch(() => {}); } catch (e) {} }
    this.timer = setInterval(() => { this.guardar(); this.forceUpdate(); }, 1000);
    this.guardarJa = () => this.guardar(); window.addEventListener('pagehide', this.guardarJa);
  }
  guardar(){
    if (this.fixo) return;
    try { const { t0, salvou, salvouM, comemora, copiado, aberto, mudo, ...resto } = this.state; const j = JSON.stringify(resto); if (j !== this.ult) { this.ult = j; const em = Date.now(); try { localStorage.setItem('limiar.proto.v1', j); localStorage.setItem('limiar.proto.em', String(em)); } catch (e) {} if (this.ref && this.dbPronto) { this.ref.set({ estado: j, em }).catch(() => {}); } } } catch (e) {}
  }
  componentWillUnmount(){ clearInterval(this.timer); this.guardar(); window.removeEventListener('pagehide', this.guardarJa); this.calar(); }
  calar(){ if (this.fonte) { try { this.fonte.stop(); } catch (e) {} this.fonte = null; } }
  soar(t0){
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return false;
    this.calar();
    const c = this.ac || (this.ac = new AC()); c.resume();
    const buf = c.createBuffer(1, c.sampleRate * 2, c.sampleRate), d = buf.getChannelData(0);
    let v = 0; for (let i = 0; i < d.length; i++) { v = (v + 0.04 * (Math.random() * 2 - 1)) / 1.02; d[i] = v * 3; }
    const src = c.createBufferSource(), f = c.createBiquadFilter(), g = c.createGain();
    src.buffer = buf; src.loop = true; f.type = 'lowpass'; g.gain.value = 0.0001;
    src.connect(f); f.connect(g); g.connect(c.destination);
    const ini = c.currentTime - (((Date.now() - t0) / 1000) % 10);
    const em = (param, val, t) => { if (t > c.currentTime) param.linearRampToValueAtTime(val, t); };
    g.gain.setValueAtTime(0.0001, c.currentTime); f.frequency.setValueAtTime(500, c.currentTime);
    for (let i = 0; i < 12; i++) { const t = ini + i * 10;
      em(g.gain, 0.0001, t); em(f.frequency, 400, t);
      em(g.gain, 0.6, t + 3.2); em(f.frequency, 1600, t + 3.6); em(g.gain, 0.0001, t + 4.1);
      em(g.gain, 0.4, t + 5.4); em(f.frequency, 900, t + 5.4); em(g.gain, 0.0001, t + 9.8); em(f.frequency, 300, t + 9.8); }
    src.start(); this.fonte = src; return true;
  }
  renderVals(){
    const st = this.state;
    const ICONES = __ICONES__;
    const tela = st.tela || this.props.inicio || 'bem';
    const tema = st.tema || this.props.tema || 'claro';
    const marca = st.marca || this.props.marca || 'mare';
    const desfazivel = !!st.anterior && Date.now() - (st.recaiEm || 0) < 8000;
    const nomeBruto = (st.nome || '').trim();
    const nomeCurto = nomeBruto.length <= 12 ? nomeBruto : nomeBruto.split(/\s+/)[0];
    const nomeUso = st.sw.nome ? '' : nomeCurto;
    const sNome = nomeUso ? ', ' + nomeUso : '';
    const ir = (n, mais) => this.calar() || this.setState({ tela: n, t0: Date.now(), salvou: false, salvouM: false, sug: false, comemora: false, info: null, erroConta: '', ver: false, ...mais });
    const info = {};
    ['total','recorde','venc','melhores','marcos'].forEach((k) => { const on = st.info === k; const K = k[0].toUpperCase() + k.slice(1); info['info' + K + 'On'] = on; info['info' + K + 'Cls'] = on ? 'card on' : 'card'; info['info' + K + 'Tap'] = () => this.setState({ info: on ? null : k }); });
    const nomes = __TELAS__;
    const t = {}, go = {};
    nomes.forEach((n) => { t[n] = n === tela; go[n] = () => ir(n); });
    const opts = {
      horarios: [['','Manhã'],['','Tarde'],['','Noite'],['','Madrugada']],
      habitos: [['celular','Redes sociais'],['olho-off','Pornografia'],['dado','Jogos e apostas'],['sacola','Compras'],['controle','Videogame'],['mais','Outro']],
      motivos: [['lua','Dormir melhor'],['pessoas','Estar presente'],['alvo','Ter mais foco'],['coracao','Cuidar de mim'],['moeda','Economizar'],['raio','Ter energia']],
      onde: [['','Casa'],['','Trabalho'],['','Rua'],['','Cama']],
      quem: [['','Sozinho'],['','Acompanhado']],
      emocao: [['','Tédio'],['','Ansiedade'],['','Estresse'],['','Solidão'],['','Cansaço'],['','Tristeza'],['','Raiva'],['','Euforia']],
      precisa: [['','Descanso'],['','Companhia'],['','Diversão'],['','Alívio']],
      locais: [['','Cama'],['','Casa'],['','Trabalho'],['','Rua'],['','Banheiro']],
      gatilhos: [['','Tédio'],['','Ansiedade'],['','Estresse'],['','Solidão'],['','Cansaço'],['','Tristeza'],['','Raiva'],['','Euforia']],
      alivio: [['vento','Respirar'],['passo','Caminhar'],['gota','Beber água'],['sol','Tomar um banho'],['telefone','Falar com alguém'],['casa','Mudar de cômodo'],['balao','Ouvir música'],['livro','Ler']] };
    const g = {};
    Object.keys(opts).forEach((k) => { g[k] = opts[k].map(([ico, texto]) => { const on = st.sel[k].includes(texto); return { d: ICONES[ico] || '', texto, label: texto, sel: on, cls: on ? 'chip on' : 'chip', bcls: on ? 'bloco on' : 'bloco', tap: () => this.setState({ sel: { ...st.sel, [k]: on ? st.sel[k].filter((x) => x !== texto) : [...st.sel[k], texto] } }) }; }); });
    const faces = ['Calma','Leve','Média','Forte','Demais'].map((l, i) => ({ d: ICONES['f' + i], l, sel: st.nivel === i, cls: st.nivel === i ? 'on' : '', tap: () => this.setState({ nivel: i }) }));
    const nomesV = ['Calma','Leve','Média','Forte','Demais'];
    const faces2 = nomesV.map((l, i) => ({ d: ICONES['f' + i], l, sel: st.depois === i, cls: st.depois === i ? 'on' : '', tap: () => this.setState({ depois: i }) }));
    const recados = ['Ótimo. Fique mais um instante com essa calma.','Está baixando. Continue só observando.','Onde você sente? Peito, barriga, mãos?','Está no alto. O pico passa, respire fundo.','Está difícil mesmo. Um minuto de cada vez.'];
    const respostas = ['Que bom. Aproveite esse momento.','Boa. Um passo de cada vez.','Tudo bem estar assim.','Seu plano está aqui se precisar.','Dia pesado. Que tal respirar agora?'];
    const humor = ['Ótimo','Bem','Mais ou menos','Mal','Muito mal'].map((l, i) => ({ d: ICONES['f' + i], l, sel: st.humor === i, fundo: st.humor === i ? ['var(--v-t)','color-mix(in srgb,var(--ac) 20%,var(--card))','var(--s-t)','var(--quente)','var(--rec-t)'][i] : 'transparent', cor: st.humor === i ? ['var(--v-ink)','var(--ac)','var(--s-ink)','var(--amb-ink)','var(--rec-ink)'][i] : 'var(--tx)', tap: () => this.setState({ humor: i, humorEm: Date.now() }) }));
    const sw = {};
    Object.keys(st.sw).forEach((k) => { sw[k] = { on: st.sw[k], cls: st.sw[k] ? 'sw on' : 'sw', tap: () => this.setState({ sw: { ...st.sw, [k]: !st.sw[k] } }) }; });
    const ideias = [['Noite','eu deitar com o celular','deixar o celular na sala'],['Tédio','eu ficar sem nada para fazer','caminhar por 5 minutos'],['Ansiedade','eu me sentir ansioso','respirar 6 vezes']].map(([l, se, entao]) => ({ l, cls: st.novoSe === se ? 'chip on' : 'chip', tap: () => this.setState({ novoSe: se, novoEntao: entao }) }));
    const acoes = opts.alivio.filter(([, l]) => st.sel.alivio.includes(l)).concat(opts.alivio.filter(([, l]) => !st.sel.alivio.includes(l))).slice(0, 4).map(([ico, l]) => { const on = st.feitas.includes(l); return { d: ICONES[ico], l, sel: on, cls: on ? 'bloco on' : 'bloco', tap: () => this.setState({ feitas: on ? st.feitas.filter((x) => x !== l) : [...st.feitas, l] }) }; });
    const primeiro = (k, padrao) => st.sel[k][0] || padrao;
    const FAZER = { 'Respirar': 'respirar 6 vezes', 'Caminhar': 'caminhar por 5 minutos', 'Beber água': 'beber um copo de água', 'Tomar um banho': 'tomar um banho', 'Falar com alguém': 'chamar alguém', 'Mudar de cômodo': 'mudar de cômodo', 'Ouvir música': 'ouvir uma música', 'Ler': 'ler uma página' };
    const HORA = { 'Manhã': '07:30', 'Tarde': '14:00', 'Noite': '21:30', 'Madrugada': '23:30' };
    const sugSe = 'for de ' + primeiro('horarios', 'Noite').toLowerCase() + ' e eu sentir ' + primeiro('gatilhos', 'Tédio').toLowerCase();
    const sugEntao = FAZER[primeiro('alivio', 'Respirar')];
    const horas = opts.horarios.map((x) => x[1]).filter((h) => st.sel.horarios.includes(h)).map((h) => HORA[h]);
    const doCostume = (mais) => ({ sel: { ...st.sel, emocao: st.sel.gatilhos.slice(0, 1), onde: st.sel.locais.filter((x) => x !== 'Banheiro').slice(0, 1), quem: [], precisa: [] }, mais: false, ...mais });
    const base = st.base || this.base || (Date.now() - 285120000);
    const agora = Date.now();
    const s = Math.max(0, Math.floor((agora - base) / 1000));
    const d = Math.floor(s / 86400), p = (n) => String(n).padStart(2, '0');
    const marcos = [[3600,'1 hora'],[10800,'3 horas'],[21600,'6 horas'],[43200,'12 horas']].concat([1,2,3,5,7,10,14,21,30,45,60,90].map((n) => [n*86400, n === 1 ? '1 dia' : n + ' dias']));
    const m = marcos.find((x) => x[0] > s) || marcos[marcos.length - 1];
    const seg = Math.max(0, Math.floor((agora - (st.t0 || this.t0 || agora)) / 1000));
    const q = st.fim5 ? Math.max(0, Math.ceil((st.fim5 - agora) / 1000)) : 300;
    const fez1 = st.humor !== undefined, fez2 = st.boas.length >= 1, fez3 = !!st.respirou;
    const missoes = [['f1','Dizer como você está', fez1, 'inicio'],['estrela','Marcar um bom hábito', fez2, 'boas'],['vento','Respirar uma vez', fez3, 'sos1']].map(([ico, l, ok, to]) => ({ d: ICONES[ico], l, cls: ok ? 'marca on' : 'marca', marca: ok ? '✓' : '', tap: () => ir(to, to === 'sos1' ? { respirou: true } : {}) }));
    return {
      comemora: !!st.comemora && !desfazivel, missoes, feitas3: [fez1, fez2, fez3].filter(Boolean).length, ofensiva: fez1 || fez2 || fez3 ? 9 : 8, hojeMarca: fez1 || fez2 || fez3 ? '✓' : '',
      t, go, g, faces, faces2, temDepois: st.depois !== undefined, antesNome: nomesV[st.nivel === undefined ? 2 : st.nivel], depoisNome: nomesV[st.depois === undefined ? 0 : st.depois], humor, sw, ideias, acoes,
      ...(() => {
        const base = [['maleta','Trabalhei ou estudei'],['gota','Bebi água'],['halter','Movimentei o corpo'],['lua','Dormi bem'],['maos','Ajudei alguém'],['casa','Cuidei da casa'],['balao','Conversei com alguém'],['livro','Li ou aprendi algo']];
        const proprias = st.extras.map((l) => ['estrela', l]);
        const todas = base.concat(proprias).filter(([, l]) => !(st.ocultas || []).includes(l));
        const editaveis = base.concat(proprias).map(([, l]) => { const propria = st.extras.includes(l), oculta = (st.ocultas || []).includes(l); return { l, acao: propria ? 'Remover' : oculta ? 'Mostrar' : 'Ocultar', tap: () => this.setState(propria ? { extras: st.extras.filter((x) => x !== l), boas: st.boas.filter((x) => x !== l) } : { ocultas: oculta ? st.ocultas.filter((x) => x !== l) : [...(st.ocultas || []), l] }) }; });
        const boasLista = todas.map(([ico, l]) => { const on = st.boas.includes(l); return { d: ICONES[ico], l, sel: on, cls: on ? 'marca on' : 'marca', marca: on ? '✓' : '', tap: () => this.setState({ boas: on ? st.boas.filter((x) => x !== l) : [...st.boas, l] }) }; });
        const n = st.boas.length;
        return { editaveis, boasLista, qtBoas: n, fraseBoas: n === 0 ? 'O dia ainda está começando.' : n < 3 ? 'Bom começo hoje.' : 'Um dia cheio de bons hábitos.', resumoBoas: n ? st.boas.join(' · ') : 'Voltar aqui já é uma delas.', nova: st.nova, mudaNova: (e) => this.setState({ nova: e.target.value }), addBoa: () => { const v = st.nova.trim(); if (v) this.setState({ extras: [...st.extras, v], boas: [...st.boas, v], nova: '', tela: 'boas', t0: Date.now() }); else this.setState({ tela: 'boas', t0: Date.now() }); } };
      })(),
      ...(() => {
        const sel = st.dia || 17;
        const com = [3, 4, 5, 7, 8, 9, 10, 11, 14, 15, 16, 17], rec = [9];
        const cal = Array.from({ length: 31 }, (_, i) => i + 1).map((n) => ({ n, sel: sel === n, fundo: sel === n ? 'var(--soft)' : 'transparent', anel: sel === n ? 'inset 0 0 0 1.5px var(--ac)' : 'none', op: n > 17 ? '.35' : '1', ponto: com.includes(n) ? 'var(--ac)' : 'transparent', tap: () => n <= 17 && this.setState({ dia: n }) }));
        const nomesH = ['Ótimo','Bem','Mais ou menos','Mal','Muito mal'];
        const humor = sel === 17 ? (st.humor === undefined ? null : nomesH[st.humor]) : com.includes(sel) ? 'Bem' : null;
        const boas = sel === 17 ? st.boas.length : com.includes(sel) ? 2 : 0;
        const partes = [humor, boas ? boas + (boas === 1 ? ' bom hábito' : ' bons hábitos') : null, sel === 17 ? (st.respirou ? 'respirou' : null) : null, com.includes(sel) && sel !== 17 ? 'plano feito' : null].filter(Boolean);
        const momentos = sel === 17 ? [['22:40', 'Vontade vencida · tédio']] : com.includes(sel) ? [rec.includes(sel) ? ['23:15', 'Recomeçou · ansiedade'] : ['14:05', 'Atravessou · cansaço']] : [];
        const notas = sel === 17 ? [['18:10', 'Dia puxado, mas segui firme.']] : [9, 14, 16].includes(sel) ? [['21:30', 'Lembrei dos meus motivos.']] : [];
        const nomeDia = new Date(2026, 11, sel).toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long' });
        return { cal, diaTitulo: nomeDia.charAt(0).toUpperCase() + nomeDia.slice(1), temResumo: partes.length > 0, diaResumo: partes.join(' · '), diaResumoIco: humor ? ICONES['f' + nomesH.indexOf(humor)] : ICONES.check, temMomentos: momentos.length > 0, diaMomentos: momentos.map(([r, v]) => ({ r, v, d: /Recomeçou/.test(v) ? ICONES.refazer : ICONES.onda })), temNotas: notas.length > 0, diaNotas: notas.map(([r, v]) => ({ r, v, d: ICONES.lapis })), diaVazio: !partes.length && !momentos.length && !notas.length, mesDias: com.length };
      })(),
      classe: 'tela ' + marca + ' ' + tema,
      marcaNome: { mare: 'Maré', portal: 'Portal', aurora: 'Aurora' }[marca],
      mc: Object.fromEntries(['mare','portal','aurora'].map((k) => [k, k === marca ? 'card escolhido' : 'card'])),
      usar: Object.fromEntries(['mare','portal','aurora'].map((k) => [k, () => this.setState({ marca: k })])),
      tc: { claro: tema === 'claro' ? 'chip on' : 'chip', escuro: tema === 'escuro' ? 'chip on' : 'chip' },
      temaClaro: () => this.setState({ tema: 'claro' }), temaEscuro: () => this.setState({ tema: 'escuro' }), temaAuto: () => this.setState({ tema: null }),
      habito: st.sw.nome ? 'Meu foco' : (st.sel.habitos.includes(st.habito) ? st.habito : st.sel.habitos[0] || 'Meu foco'),
      trocar: () => { const h = st.sel.habitos; if (h.length) this.setState({ habito: h[(Math.max(0, h.indexOf(st.habito)) + 1) % h.length] }); },
      dias: d, diasRotulo: d === 1 ? 'dia' : 'dias',
      relogio: p(Math.floor(s / 3600) % 24) + ':' + p(Math.floor(s / 60) % 60) + ':' + p(s % 60),
      metaTxt: 'Próxima meta: ' + m[1], anel: (678.6 * (1 - Math.min(1, s / m[0]))).toFixed(1), pontaX: (118 + 108 * Math.sin(2 * Math.PI * Math.min(1, s / m[0]))).toFixed(1), pontaY: (118 - 108 * Math.cos(2 * Math.PI * Math.min(1, s / m[0]))).toFixed(1),
      pergunta: st.humor === undefined ? 'Como você está hoje?' : 'Hoje está ' + ['ótimo','bem','mais ou menos','difícil','pesado'][st.humor],
      linkResp: st.humor === 3, linkAjuda: st.humor === 4,
      ajudaInicio: () => ir('ajuda', { origem: 'inicio' }),
      recado: recados[st.nivel],
      fase: seg % 10 < 4 ? 'Puxe o ar' : 'Solte', ciclo: Math.min(6, Math.floor(seg / 10) + 1),
      resta: p(Math.floor(q / 60)) + ':' + p(q % 60), anel5: (427.3 * (1 - q / 300)).toFixed(1),
      comecarRespirar: () => { ir('respirar', { respirou: true }); if (!st.mudo && this.soar(Date.now())) this.forceUpdate(); },
      motivosInicio: () => ir('meusmotivos', { origemMot: 'inicio' }), voltarMotivos: () => ir(st.origemMot || 'ajustes', { origemMot: null }),
      comecarSos: () => { ir('sos1', { respirou: true, feito: false, feitas: [], nivel: 2, depois: undefined }); if (!st.mudo && this.soar(Date.now())) this.forceUpdate(); },
      tocando: !!this.fonte, somTxt: this.fonte ? 'Som ligado' : 'Ligar som',
      alternarSom: () => { if (this.fonte) { this.calar(); this.setState({ mudo: true }); } else { this.soar(st.t0 || this.t0 || Date.now()); this.setState({ mudo: false }); } },
      maisCinco: () => ir('mais5', { fim5: Date.now() + 300000 }),
      feito: !!st.feito, feitoCls: st.feito ? 'chip on' : 'chip', feitoTxt: st.feito ? '✓ Feito' : 'Marcar como feito', marcarFeito: () => this.setState({ feito: !st.feito }),
      meusMotivos: g.motivos.filter((x) => x.sel).slice(0, 3),
      ...info, nome: st.nome || '', mudaNome: (e) => this.setState({ nome: e.target.value }), sNome, tituloVit: nomeUso ? 'Você venceu, ' + nomeUso : 'Você venceu a vontade', tituloSos1: 'Respire comigo' + sNome, tituloPronto: 'Tudo pronto' + sNome, nomeRotulo: nomeBruto ? nomeCurto : 'Não informado', nomeAvancar: () => ir('habitos'), pularNome: () => ir('habitos', { nome: '' }),
      planosNovos: st.planosNovos || [], novoSe: st.novoSe || '', novoEntao: st.novoEntao || '', mudaNovoSe: (e) => this.setState({ novoSe: e.target.value }), mudaNovoEntao: (e) => this.setState({ novoEntao: e.target.value }), salvarNovo: () => { const a = (st.novoSe || '').trim(), b = (st.novoEntao || '').trim(); if (a && b) ir('planos', { planosNovos: [...(st.planosNovos || []), { se: a, entao: b }], novoSe: '', novoEntao: '' }); }, se: st.se ?? sugSe, entao: st.entao ?? sugEntao, horaRisco: horas[0] || '21:30', horasAviso: horas.join(' e ') || '21:30', resumoRisco: [st.sel.horarios[0] || 'Noite', primeiro('gatilhos', 'Tédio').toLowerCase()].join(' · '), mudaSe: (e) => this.setState({ se: e.target.value }), mudaEntao: (e) => this.setState({ entao: e.target.value }),
      qtHabitos: st.sel.habitos.length, qtMotivos: st.sel.motivos.length,
      ajudaSos: () => ir('ajuda', { origem: 'mais5' }), ajudaAjustes: () => ir('ajuda', { origem: 'ajustes' }),
      voltarAjuda: () => ir(st.origem || 'ajustes'), daInicio: st.origem === 'inicio',
      dob: Object.fromEntries(['horarios','gatilhos','alivio'].map((k) => [k, { aberto: st.aberto === k, sinal: st.aberto === k ? '▲' : '▼', resumo: (st.sel[k] || []).join(', ') || 'Escolher', tap: () => this.setState({ aberto: st.aberto === k ? null : k }) }])),
      msgTxt: st.copiado ? '✓ Mensagem copiada' : 'Copiar mensagem', copiar: () => this.setState({ copiado: true }), nada: () => {},
      aceite: !!st.aceite, cxCls: st.aceite ? 'on' : '', clsApl: st.aceite ? 'apl' : 'apl off', clsGoo: st.aceite ? 'goo' : 'goo off', clsPri: st.aceite ? 'pri' : 'pri off',
      tocaAceite: () => this.setState({ aceite: !st.aceite, erroConta: '' }), abrirTermos: () => ir('termos', { de: tela }), abrirPriv: () => ir('privacidade', { de: tela }), voltarTermos: () => ir(st.de || 'entrar'),
      entrarApplePortao: () => st.aceite ? ir('sincronizando', { novaConta: false }) : this.setState({ erroConta: 'Aceite os termos para continuar.' }), irEmailPortao: () => st.aceite ? ir('entraremail', { daPortao: true }) : this.setState({ erroConta: 'Aceite os termos para continuar.' }), voltarEmailConta: () => st.daPortao ? ir('portao') : ir('entrar'),
      irEmail: () => st.aceite ? ir('entraremail') : this.setState({ erroConta: 'Aceite os termos para continuar.' }),
      continuarTermos: () => st.aceite ? ir('inicio') : this.setState({ erroConta: 'Aceite os termos para continuar.' }),
      senha2: st.senha2 || '', mudaSenha2: (e) => this.setState({ senha2: e.target.value }), tipoSenha: st.ver ? 'text' : 'password', rotVer: st.ver ? 'Ocultar' : 'Mostrar', verSenha: () => this.setState({ ver: !st.ver }),
      email: st.email || '', senha: st.senha || '', codigo: st.codigo || '', emailMostrado: st.email || 'voce@email.com', erroConta: st.erroConta || '', temErro: !!st.erroConta,
      mudaEmail: (e) => this.setState({ email: e.target.value }), mudaSenha: (e) => this.setState({ senha: e.target.value }), mudaCodigo: (e) => this.setState({ codigo: e.target.value.replace(/\D/g, '').slice(0, 6) }),
      entrarApple: () => st.aceite ? ir('sincronizando', { novaConta: true }) : this.setState({ erroConta: 'Aceite os termos para continuar.' }), entrarGoogle: () => st.aceite ? ir('sincronizando', { novaConta: true }) : this.setState({ erroConta: 'Aceite os termos para continuar.' }), fimSync: () => st.novaConta ? ir('nome') : ir('inicio'),
      entrarEmail: () => (/\S+@\S+\.\S+/.test(st.email || '') && (st.senha || '').length > 0) ? ir('sincronizando', { novaConta: false }) : this.setState({ erroConta: 'Confira o e-mail e a senha.' }),
      criarConta: () => !/\S+@\S+\.\S+/.test(st.email || '') ? this.setState({ erroConta: 'Digite um e-mail válido.' }) : (st.senha || '').length < 8 ? this.setState({ erroConta: 'A senha precisa ter pelo menos 8 caracteres.' }) : (st.senha || '') !== (st.senha2 || '') ? this.setState({ erroConta: 'As senhas não são iguais.' }) : ir('codigo', { recup: false }),
      enviarRecup: () => /\S+@\S+\.\S+/.test(st.email || '') ? ir('codigo', { recup: true }) : this.setState({ erroConta: 'Digite um e-mail válido.' }),
      confirmarCodigo: () => (st.codigo || '').length === 6 ? (st.recup ? ir('novasenha') : ir('nome')) : this.setState({ erroConta: 'O código tem 6 números.' }),
      salvarSenha: () => (st.senha || '').length < 8 ? this.setState({ erroConta: 'A senha precisa ter pelo menos 8 caracteres.' }) : (st.senha || '') !== (st.senha2 || '') ? this.setState({ erroConta: 'As senhas não são iguais.' }) : ir('sincronizando', { novaConta: false }),
      comecar: () => ir('inicio', { base: Date.now() }),
      recair: () => ir('registro', doCostume({ anterior: base, base: Date.now(), recaiEm: Date.now(), tipo: 'recaida' })),
      anotarVitoria: () => ir('registro', doCostume({ tipo: 'vitoria' })),
      novoRegistro: () => ir('anotacao'),
      novaComSugestao: () => ir('anotacao', { sug: true }),
      anotRotulo: st.sug ? 'Uma coisa boa de hoje' : 'Sua anotação',
      ehNovo: st.tipo === 'novo', ehRecaida: st.tipo === 'recaida', vencidaCls: st.sw.venci ? 'chip on' : 'chip', pularTxt: 'Pular', regTitulo: 'Como foi?',
      notaTitulo: st.tipo === 'vitoria' ? 'O que ajudou?' : 'O que passou pela cabeça?',
      notaEx: st.tipo === 'vitoria' ? 'Ex.: saí para caminhar' : st.tipo === 'novo' ? 'Ex.: dia puxado, mas segui firme' : 'Ex.: só hoje não tem problema',
      fimRegistro: () => ir('inicio'),
      fimAnotacao: () => ir('diario'),
      salvarRegistro: () => this.setState({ tela: 'inicio', salvouM: true }),
      salvarAnotacao: () => this.setState({ tela: 'diario', salvou: true }),
      salvouM: !!st.salvouM,
      salvou: !!st.salvou,
      mais: !!st.mais, menos: !st.mais, abrirMais: () => this.setState({ mais: true }),
      desfazivel, semAviso: !desfazivel && !(!!st.comemora),
      desfazer: () => this.setState({ base: st.anterior, anterior: null }),
      apagarTudo: () => ir('bem', { boas: [], extras: [], anterior: null, base: null, humor: undefined, se: undefined, entao: undefined, planosNovos: [], novoSe: '', novoEntao: '', nome: '', sel: { habitos: [], motivos: [], onde: [], quem: [], emocao: [], precisa: [], horarios: [], locais: [], gatilhos: [], alivio: [] } }),
    };
  }
}
'''.replace('__TELAS__', json.dumps(TELAS)).replace('__ICONES__', json.dumps(IC))

JS_ARRASTO = r'''(function(){var el,x0,y0;document.addEventListener("pointerdown",function(e){el=e.target.closest&&e.target.closest(".toast,.pill");if(el){x0=e.clientX;y0=e.clientY;el.style.transition="none";}});document.addEventListener("pointermove",function(e){if(!el)return;var dx=e.clientX-x0,dy=Math.max(0,e.clientY-y0);el.style.transform="translate("+dx+"px,"+dy+"px)";el.style.opacity=1-Math.min(.6,Math.max(Math.abs(dx),dy)/200);});document.addEventListener("pointerup",function(e){if(!el)return;var dx=e.clientX-x0,dy=e.clientY-y0;if(dy>40||Math.abs(dx)>60){el.style.transition="opacity .25s";el.style.opacity=0;var a=el;setTimeout(function(){a.style.display="none"},250);}else{el.style.transition="transform .2s, opacity .2s";el.style.transform="";el.style.opacity="";}el=null;});})();'''

def doc(title, body, props, js):
    return f'<!doctype html>\n<html lang="pt-BR">\n<head>\n<meta charset="utf-8">\n<title>{title}</title>\n<script src="./support.js"></script>\n</head>\n<body>\n<x-dc>\n{body}\n</x-dc>\n<script type="text/x-dc" data-dc-script data-props=\'{json.dumps(props, ensure_ascii=False)}\'>\n{js}\n</script>\n<script>{JS_ARRASTO}</script>\n</body>\n</html>\n'
EMPTY = 'class Component extends DCLogic { renderVals() { return {}; } }'
props = {"inicio": {"editor": "enum", "options": TELAS, "default": "bem"}, "tema": {"editor": "enum", "options": ["claro", "escuro"], "default": "claro"}, "marca": {"editor": "enum", "options": ["mare", "portal", "aurora"], "default": "mare"}, "fixo": {"editor": "boolean", "default": False}, "$preview": {"width": 390, "height": 844}}
open(f'{D}/Main.dc.html', 'w').write(doc('Limiar: protótipo navegável', f'<helmet>{FONT}<style>{CSS}</style></helmet>\n<div class="{{{{ classe }}}}">\n{S}</div>', props, JS))

# ---------- mapa do fluxo ----------
def bloco(t, l): return f'<div style="background:#181F1D;border:1px solid #2A3431;border-radius:14px;padding:14px 16px;display:flex;flex-direction:column;gap:4px"><strong style="font-size:16px;color:#52D6B2">{t}</strong><span style="font-size:15px;line-height:1.45">{l}</span></div>'
mapa = ('<helmet>' + FONT + '<style>body{margin:0}</style></helmet><div style="width:520px;height:1520px;box-sizing:border-box;padding:32px;background:#0D1110;color:#EEF5F2;font-family:Inter,sans-serif;display:flex;flex-direction:column;gap:12px"><h1 style="margin:0 0 8px;font-size:28px">O que você informa e onde volta</h1>'
    + bloco('Guia e Ajustes', 'Nome (opcional) → frases da Vitória, Recaída, SOS 1, Tudo pronto e aviso da manhã<br>Hábitos → contadores<br>Motivos → SOS passo 3<br>Horários → avisos e plano<br>Sentimentos → plano e registro<br>O que ajuda → SOS (mais 5 min) e plano')
    + bloco('Início', 'Humor → calendário e dias seguidos; difícil → Respirar, pesado → Falar com alguém (que oferece Respirar antes)<br>Respirar → calendário e dias seguidos<br>Meta alcançada → no lugar da próxima meta<br>Recaída → contador, Diário, Padrões (Desfazer por 15 s)')
    + bloco('SOS', 'Histórico → linha no passo 1 e 3 (3 níveis)<br>“A vontade passou?” → vontades vencidas, Diário, calendário<br>Plano feito → calendário<br>Ações que ajudaram → ordem das sugestões')
    + bloco('Momentos (recaída e vitória)', 'Como foi? (sentimento, lugar e texto) → Calendário (Momentos), Padrões e sugestões do SOS<br>Não aparece no Diário')
    + bloco('Bons hábitos', 'Marcas → dias seguidos, recaída e calendário<br>Novo bom hábito (+) → lista de hoje e calendário<br>Editar lista → o que aparece')
    + bloco('Conta', 'Ajustes > Conta e dados reúne e-mail, Exportar, Importar, Termos, Política, Sair e Excluir<br>Entrar (Apple, Google ou e-mail) → conta no servidor<br>Dados deste iPhone → sobem na primeira entrada<br>Cada mudança → fila local → conta quando houver internet<br>Sair → remove os dados deste iPhone (ficam na conta)<br>Abrir o app sem sessão e com dados → Entrar obrigatório (sem Voltar) → Guardando seus dados → Início<br>Usar outra conta (Boas-vindas, já logado) → sai e abre Entrar<br>Excluir conta e dados (único jeito de apagar) → confirmação; apaga a conta e os dados do servidor e deste iPhone, e volta às Boas-vindas; sem internet, avisa e não apaga nada<br>Termos: caixa marcada antes de criar a conta → aceite guardado (versão, data) e visível em Conta<br>Termos novos → pede novo aceite antes de continuar')
    + bloco('Diário', 'Anotação livre (só texto) → Diário e Calendário (Anotações)<br>Calendário: resumo do dia, Momentos e Anotações separados (só aparecem se houver)<br>Sugestão para hoje, Dias em que você escreveu e Há um mês → Nova anotação e Calendário') + bloco('Progresso e widget', 'Cartões e títulos → explicação curta<br>Padrões (dos Momentos) → Novo plano → SOS<br>Vencidas → Ver no Diário<br>Widget (pílula SOS) → abre o SOS') + '</div>')
open(f'{D}/Fluxo.dc.html', 'w').write(doc('Limiar: mapa do fluxo', mapa, {"$preview": {"width": 520, "height": 1520}}, EMPTY))

# ---------- galeria ----------
NOMES = {'bem':'Boas-vindas','bemlogado':'Boas-vindas (já logado)','portao':'Entrar (obrigatório)','habitos':'Hábitos','motivos':'Motivos','parado':'Início parado','inicio':'Início','calendario':'Calendário','editarboas':'Editar bons hábitos','sos1':'SOS 1 Respirar','respirar':'Só respirar','sos2':'SOS 2 Surfar','sos3':'SOS 3 Lembrar','sos4':'SOS 4 Escolher','mais5':'Mais 5 minutos','vitoria':'Vitória','recai':'Confirmar recaída','registro':'Como foi? (recaída e vitória)','anotacao':'Nova anotação','diario':'Diário','diariovazio':'Diário vazio','padroes':'Padrões','planos':'Planos','novoplano':'Novo plano','editarplano':'Editar plano','progresso':'Progresso','ajustes':'Ajustes','meushabitos':'O que quero mudar','meusmotivos':'Meus motivos','ajuda':'Falar com alguém','bloqueio':'Bloqueio','boas':'Bons hábitos','ofensiva':'Dias seguidos','vontadepassou':'A vontade passou?','exportar':'Exportar dados','iniciocomconvite':'Início com convite','iniciometa':'Início com meta','notificacoes':'Notificações','momentos':'Momentos difíceis','aparencia':'Aparência','gatilhos':'Gatilhos','meusmomentos':'Meus momentos','lembretes':'Lembretes','nome':'Seu nome (guia)','meunome':'Seu nome (Ajustes)','importar':'Importar backup','novaboa':'Novo bom hábito','entrar':'Criar conta','entraremail':'Entrar com e-mail','criarconta':'Criar conta com e-mail','codigo':'Código de confirmação','recuperar':'Recuperar senha','novasenha':'Nova senha','sincronizando':'Guardando dados','semconexao':'Sem internet','conta':'Conta e dados (Ajustes)','anelopcoes':'Anel do Início (3 jeitos)','chave':'Guarde sua chave','chaveconta':'Chave de recuperação','chaveentrar':'Digitar a chave (aparelho novo)','sair':'Sair da conta','excluirconta':'Excluir conta','excluirerro':'Excluir conta (sem internet)','termos':'Termos de Uso','privacidade':'Política de Privacidade','novostermos':'Termos atualizados'}
GRUPOS = [('Primeira vez',['bem','bemlogado','nome','habitos','motivos','momentos','parado']),('Início e progresso',['inicio','anelopcoes','respirar','iniciocomconvite','iniciometa','ofensiva','boas','editarboas','novaboa','progresso','bloqueio']),('SOS',['sos1','sos2','sos3','sos4','vontadepassou','mais5','vitoria']),('Recaída e registro',['recai','registro']),('Diário e planos',['diario','anotacao','calendario','diariovazio','padroes','planos','novoplano','editarplano']),('Ajustes',['ajustes','aparencia','lembretes','notificacoes','meunome','meushabitos','meusmotivos','meusmomentos','ajuda','exportar','importar']),('Conta',['portao','entrar','entraremail','criarconta','codigo','recuperar','novasenha','sincronizando','semconexao','conta','chave','chaveconta','chaveentrar','sair','excluirconta','excluirerro','termos','privacidade','novostermos'])]
def quadro(fn, nome, attrs):
    open(f'{D}/{fn}', 'w').write(doc(nome, f'<helmet>{FONT}<style>body{{margin:0}}</style></helmet>\n<dc-import name="Main" {attrs} fixo="true" hint-size="390px,844px"></dc-import>', {"$preview": {"width": 390, "height": 844}}, EMPTY))
boards = {"Main.dc.html": {"x":0,"y":0,"w":390,"h":844,"title":"Protótipo navegável (toque em Play)","is_interactive":True,"page":"claro"}, "Fluxo.dc.html": {"x":470,"y":0,"w":520,"h":900,"title":"Mapa do fluxo","page":"claro"}}
for i, (m, tm, nome) in enumerate([('portal','claro','Tema Portal'),('portal','escuro','Portal escuro'),('aurora','claro','Tema Aurora'),('aurora','escuro','Aurora escuro')]):
    quadro(f'tema-{m}-{tm}.dc.html', nome, f'inicio="inicio" tema="{tm}" marca="{m}"')
    boards[f'tema-{m}-{tm}.dc.html'] = {"x":1070+i*470,"y":0,"w":390,"h":844,"title":nome,"page":"claro"}
notes = {}
for tema, pg, y0 in (('claro','claro',1300), ('escuro','escuro',300)):
    y = y0
    for gi, (gn, ks) in enumerate(GRUPOS):
        notes[f'{tema}{gi}'] = {"x":0,"y":y-240,"text":gn,"kind":"title1","maxW":1200,"page":pg}
        for i, k in enumerate(ks):
            fn = f'{tema}-{k}.dc.html'
            quadro(fn, f'{NOMES[k]} ({tema})', f'inicio="{k}" tema="{tema}"')
            boards[fn] = {"x":i*470,"y":y,"w":390,"h":844,"title":NOMES[k],"page":pg}
        y += 844 + 340
json.dump({"v":3,"createdOnFiles":{"v":1,"at":"2026-12-17T05:50:00Z"},"title":"Limiar: protótipo do app","launch":{"view":"focused","file":"Main.dc.html"},"pages":[{"id":"claro","name":"Tema claro"},{"id":"escuro","name":"Tema escuro"}],"boards":boards,"order":list(boards),"notes":notes,"designSystems":[]}, open(f'{D}/canvas.json','w'), ensure_ascii=False)
print(len(boards), len(TELAS))
