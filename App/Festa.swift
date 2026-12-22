import SwiftUI

/// Confete: cai uma vez e some sozinho (cerca de 4 s). Não aparece com "Reduzir movimento".
/// Peças de formas e tamanhos diferentes, que balançam, giram e esmaecem no fim.
struct Confete: View {
    static let duracao: Double = 4.2

    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var inicio = Date()
    @State private var ativo = true

    private struct Peca {
        let x: Double, balanco: Double, fase: Double, queda: Double
        let atraso: Double, giro: Double, tam: Double
        let cor: Int, forma: Int
    }

    /// Posições e tempos fixos (sem sorteio), para o confete ser igual a cada vez.
    private static let pecas: [Peca] = (0..<42).map { i in
        func r(_ n: Int) -> Double {
            let v = sin(Double(i * 131 + n * 977) * 12.9898) * 43758.5453
            return v - v.rounded(.down)
        }
        return Peca(x: r(1), balanco: 8 + r(2) * 20, fase: r(3) * 6.28, queda: 2.3 + r(4) * 1.0,
                    atraso: r(5) * 0.9, giro: (r(6) - 0.5) * 8, tam: 6 + r(7) * 5,
                    cor: i % 4, forma: i % 3)
    }

    var body: some View {
        if !reduzir && ativo {
            TimelineView(.animation) { relogio in
                let t = relogio.date.timeIntervalSince(inicio)
                Canvas { ctx, area in
                    let cores: [Color] = [Color.ambar, Color.destaque, Color.sos, Color.ambar.opacity(0.6)]
                    for p in Self.pecas {
                        let local = t - p.atraso
                        guard local > 0 else { continue }
                        let q = local / p.queda
                        guard q < 1 else { continue }
                        var c = ctx
                        let x = area.width * p.x + sin(local * 2.2 + p.fase) * p.balanco
                        let y = -20 + (area.height + 40) * pow(q, 1.15)
                        c.translateBy(x: x, y: y)
                        c.rotate(by: .radians(local * p.giro))
                        c.scaleBy(x: 1, y: 0.25 + 0.75 * abs(cos(local * 3 + p.fase)))
                        c.opacity = q > 0.85 ? (1 - q) / 0.15 : 1
                        let caixa = CGRect(x: -p.tam / 2, y: -p.tam * 0.8, width: p.tam, height: p.tam * 1.6)
                        let forma: Path
                        switch p.forma {
                        case 0: forma = Path(roundedRect: caixa, cornerRadius: 2)
                        case 1: forma = Path(ellipseIn: CGRect(x: -p.tam / 2, y: -p.tam / 2, width: p.tam, height: p.tam))
                        default: forma = Path(roundedRect: CGRect(x: -p.tam * 0.18, y: -p.tam, width: p.tam * 0.36, height: p.tam * 2), cornerRadius: 1.5)
                        }
                        c.fill(forma, with: .color(cores[p.cor]))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                try? await Task.sleep(nanoseconds: UInt64(Self.duracao * 1_000_000_000))
                ativo = false
            }
        }
    }
}

/// Pulsar leve para o botão de SOS ser achado sem pressa.
struct Pulsar: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduzir

    func body(content: Content) -> some View {
        content.phaseAnimator(reduzir ? [false] : [false, true]) { botao, maior in
            botao.scaleEffect(maior ? 1.025 : 1)
        } animation: { _ in
            .easeInOut(duration: 1.4)
        }
    }
}
