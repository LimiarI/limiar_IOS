import SwiftUI

/// Traço da marca: a onda que perde força. Coordenadas do desenho de 100 x 100.
struct Onda: Shape {
    func path(in r: CGRect) -> Path {
        let e = r.width / 100
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.minX + x * e, y: r.minY + (y - 12) * e)
        }
        var c = Path()
        c.move(to: p(8, 50))
        c.addCurve(to: p(31, 50), control1: p(13, 12), control2: p(25, 12))
        c.addCurve(to: p(51, 50), control1: p(37, 88), control2: p(45, 78))
        c.addCurve(to: p(67, 50), control1: p(57, 22), control2: p(61, 36))
        return c
    }
}

/// Final calmo da onda, em âmbar.
struct Calmaria: Shape {
    func path(in r: CGRect) -> Path {
        let e = r.width / 100
        var c = Path()
        c.move(to: CGPoint(x: r.minX + 67 * e, y: r.minY + 38 * e))
        c.addLine(to: CGPoint(x: r.minX + 92 * e, y: r.minY + 38 * e))
        return c
    }
}

struct Logo: View {
    var largura: CGFloat

    var body: some View {
        let traco = StrokeStyle(lineWidth: largura * 0.07, lineCap: .round, lineJoin: .round)
        ZStack {
            Onda().stroke(Color.destaque, style: traco)
            Calmaria().stroke(Color.ambar, style: traco)
        }
        .frame(width: largura, height: largura * 0.76)
        .accessibilityHidden(true)
    }
}

/// Mar do rodapé: um desenho só, do topo da onda até o fim da tela (sem emenda).
struct Mar: Shape {
    var fechado = true

    func path(in r: CGRect) -> Path {
        let meio = r.minY + 30
        let passo = r.width / 4
        var c = Path()
        c.move(to: CGPoint(x: r.minX, y: meio))
        for i in 0..<4 {
            let x = r.minX + CGFloat(i) * passo
            c.addQuadCurve(to: CGPoint(x: x + passo, y: meio),
                           control: CGPoint(x: x + passo / 2, y: meio + (i % 2 == 0 ? -26 : 26)))
        }
        if fechado {
            c.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            c.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            c.closeSubpath()
        }
        return c
    }
}

/// Mar que corre para o lado, com a bolinha boiando na onda. Com "Reduzir movimento", fica parado.
struct MarVivo: View {
    @Environment(\.accessibilityReduceMotion) private var reduzir

    var body: some View {
        TimelineView(.animation(paused: reduzir)) { linha in
            let t = reduzir ? 0 : linha.date.timeIntervalSinceReferenceDate
            GeometryReader { g in
                let w = g.size.width
                let fase = CGFloat(t) * 0.9
                let altura: (CGFloat) -> CGFloat = { x in 50 - 20 * sin(x / (w / 2) * 2 * .pi - fase) }
                let linhaDaOnda = Path { p in
                    p.move(to: CGPoint(x: 0, y: altura(0)))
                    stride(from: CGFloat(4), through: w, by: 4).forEach { p.addLine(to: CGPoint(x: $0, y: altura($0))) }
                }
                ZStack {
                    Path { p in
                        p.addPath(linhaDaOnda)
                        p.addLine(to: CGPoint(x: w, y: g.size.height))
                        p.addLine(to: CGPoint(x: 0, y: g.size.height))
                        p.closeSubpath()
                    }
                    .fill(Color.destaque.opacity(0.22))
                    linhaDaOnda.stroke(Color.destaque, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    Circle().fill(Color.sos).frame(width: 28, height: 28)
                        .position(x: w / 2, y: altura(w / 2))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
