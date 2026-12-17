import SwiftUI

/// Confete da vitória: cai uma vez e some. Não aparece com "Reduzir movimento".
struct Confete: View {
    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var caiu = false

    private let pecas: [(x: CGFloat, cor: Int, atraso: Double)] = [
        (0.06, 0, 0), (0.17, 1, 0.5), (0.29, 2, 0.2), (0.40, 0, 0.8),
        (0.52, 1, 0.1), (0.64, 2, 0.6), (0.76, 0, 0.3), (0.89, 1, 0.9),
        (0.12, 2, 1.2), (0.46, 0, 1.4), (0.70, 1, 1.1), (0.94, 2, 1.3),
    ]

    var body: some View {
        if !reduzir {
            GeometryReader { area in
                ForEach(Array(pecas.enumerated()), id: \.offset) { _, peca in
                    RoundedRectangle(cornerRadius: 2)
                        .fill([Color.ambar, Color.destaque, Color.sos][peca.cor])
                        .frame(width: 9, height: 15)
                        .rotationEffect(.degrees(caiu ? 540 : 0))
                        .position(x: area.size.width * peca.x, y: caiu ? area.size.height + 30 : -30)
                        .animation(.easeIn(duration: 2.4).delay(peca.atraso), value: caiu)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { caiu = true }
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
