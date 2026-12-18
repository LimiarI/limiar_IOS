import re, math, sys
sys.path.insert(0,'/home/claude/limiar_ios/design')
src=open('/home/claude/limiar_ios/design/gerar.py').read()
i=src.index('TABIC = {'); j=src.index('def tabic')
ns={}; exec(src[i:j],ns); TABIC=ns['TABIC']

def tokens(d):
    return re.findall(r'[MmLlHhVvAaCcZz]|-?\d*\.?\d+(?:e-?\d+)?',d)

def arc(x1,y1,rx,ry,phi,fa,fs,x2,y2):
    # endpoint -> center (SVG spec F.6.5), phi=0 only
    if rx==0 or ry==0: return [('L',x2,y2)]
    dx=(x1-x2)/2; dy=(y1-y2)/2
    lam=(dx*dx)/(rx*rx)+(dy*dy)/(ry*ry)
    if lam>1: s=math.sqrt(lam); rx*=s; ry*=s
    num=rx*rx*ry*ry-rx*rx*dy*dy-ry*ry*dx*dx
    den=rx*rx*dy*dy+ry*ry*dx*dx
    co=math.sqrt(max(0,num/den)) if den else 0
    if fa==fs: co=-co
    cxp=co*rx*dy/ry; cyp=-co*ry*dx/rx
    cx=cxp+(x1+x2)/2; cy=cyp+(y1+y2)/2
    th1=math.atan2((dy-cyp)/ry,(dx-cxp)/rx)
    th2=math.atan2((-dy-cyp)/ry,(-dx-cxp)/rx)
    d=th2-th1
    if fs==0 and d>0: d-=2*math.pi
    if fs==1 and d<0: d+=2*math.pi
    n=max(1,int(math.ceil(abs(d)/(math.pi/2)-1e-9)))
    out=[]; step=d/n
    t=4/3*math.tan(step/4)
    for k in range(n):
        a=th1+k*step; b=a+step
        p1=(cx+rx*math.cos(a),cy+ry*math.sin(a))
        p2=(cx+rx*math.cos(b),cy+ry*math.sin(b))
        c1=(p1[0]-t*rx*math.sin(a),p1[1]+t*ry*math.cos(a))
        c2=(p2[0]+t*rx*math.sin(b),p2[1]-t*ry*math.cos(b))
        out.append(('C',c1[0],c1[1],c2[0],c2[1],p2[0],p2[1]))
    return out

def parse(d):
    t=tokens(d); i=0; cmd=None; x=y=sx=sy=0; out=[]
    def num():
        nonlocal i; v=float(t[i]); i+=1; return v
    while i<len(t):
        if re.match(r'[A-Za-z]',t[i]): cmd=t[i]; i+=1
        rel=cmd.islower(); c=cmd.upper()
        if c=='Z': out.append(('Z',)); x,y=sx,sy; continue
        if c=='M':
            nx,ny=num(),num()
            if rel: nx+=x; ny+=y
            x,y=nx,ny; sx,sy=x,y; out.append(('M',x,y)); cmd='l' if rel else 'L'
        elif c=='L':
            nx,ny=num(),num()
            if rel: nx+=x; ny+=y
            x,y=nx,ny; out.append(('L',x,y))
        elif c=='H':
            nx=num(); x=nx+x if rel else nx; out.append(('L',x,y))
        elif c=='V':
            ny=num(); y=ny+y if rel else ny; out.append(('L',x,y))
        elif c=='C':
            v=[num() for _ in range(6)]
            if rel: v=[v[k]+(x if k%2==0 else y) for k in range(6)]
            out.append(('C',*v)); x,y=v[4],v[5]
        elif c=='A':
            rx,ry,ph,fa,fs=[num() for _ in range(5)]; nx,ny=num(),num()
            if rel: nx+=x; ny+=y
            out+=arc(x,y,rx,ry,ph,int(fa),int(fs),nx,ny); x,y=nx,ny
    return out

def multi(d):
    # fill path may hold several subpaths via M; parse handles
    return parse(d)

def swift(cmds):
    o=[]
    for c in cmds:
        if c[0]=='Z': o.append('Z')
        else: o.append(c[0]+' '+' '.join(f'{v:g}' for v in [round(x,3) for x in c[1:]]))
    return '"'+' '.join(o)+'"'

import json
json.dump({k:{'fill':multi(v[0]),'tracos':[parse(d) for d in v[1]]} for k,v in TABIC.items()},open('/tmp/ic/ic.json','w'))
out='''import SwiftUI

// Ícones do menu inferior: desenhos do Tabler Icons (licença MIT, ver docs/licencas.md),
// convertidos em caminhos simples (M, L, C, Z) na grade 24 x 24.
// Gerado por design/gerar_icones_aba.py; não editar à mão.

struct FormaSVG: Shape {
    let d: String

    func path(in r: CGRect) -> Path {
        let e = min(r.width, r.height) / 24
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: r.minX + CGFloat(x) * e, y: r.minY + CGFloat(y) * e) }
        var caminho = Path()
        var n: [Double] = []
        var cmd: Character = "M"
        func fechar() {
            switch cmd {
            case "M" where n.count >= 2: caminho.move(to: p(n[0], n[1]))
            case "L" where n.count >= 2: caminho.addLine(to: p(n[0], n[1]))
            case "C" where n.count >= 6: caminho.addCurve(to: p(n[4], n[5]), control1: p(n[0], n[1]), control2: p(n[2], n[3]))
            case "Z": caminho.closeSubpath()
            default: break
            }
            n = []
        }
        for t in d.split(separator: " ") {
            if let c = t.first, c.isLetter {
                fechar()
                cmd = c
            } else if let v = Double(t) {
                n.append(v)
            }
        }
        fechar()
        return caminho
    }
}

extension Aba {
    /// Miolo que aparece quando a aba está ativa.
    var preenchimento: String {
        switch self {
'''
for k in ['inicio','planos','diario','boas','ajustes']:
    out+=f'        case .{k}: return {swift(multi(TABIC[k][0]))}\n'
out+='        }\n    }\n\n    var tracos: [String] {\n        switch self {\n'
for k in ['inicio','planos','diario','boas','ajustes']:
    out+=f'        case .{k}: return ['+', '.join(swift(parse(d)) for d in TABIC[k][1])+']\n'
out+='        }\n    }\n}\n'
open('/home/claude/limiar_ios/App/IconesAba.swift','w').write(out)
print(len(out))
