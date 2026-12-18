import SwiftUI

/// Arrastar da borda esquerda para voltar, como no resto do iPhone.
private struct VoltarComGesto: ViewModifier {
    let acao: (() -> Void)?
    @GestureState private var dx: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: dx)
            .simultaneousGesture(
                DragGesture(minimumDistance: 15, coordinateSpace: .global)
                    .updating($dx) { valor, estado, _ in
                        guard acao != nil, valor.startLocation.x < 32 else { return }
                        estado = max(0, valor.translation.width)
                    }
                    .onEnded { valor in
                        guard valor.startLocation.x < 32,
                              valor.translation.width > 90 || valor.predictedEndTranslation.width > 220,
                              abs(valor.translation.height) < 100 else { return }
                        acao?()
                    }
            )
    }
}

/// Puxar o topo da tela para baixo para fechar.
private struct PuxarParaFechar: ViewModifier {
    let acao: () -> Void
    @GestureState private var dy: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                Capsule().fill(Color.linha).frame(width: 36, height: 5).accessibilityHidden(true)
            }
            .offset(y: dy)
            .simultaneousGesture(
                DragGesture(minimumDistance: 15)
                    .updating($dy) { valor, estado, _ in
                        guard valor.startLocation.y < 120 else { return }
                        estado = max(0, valor.translation.height)
                    }
                    .onEnded { valor in
                        guard valor.startLocation.y < 120,
                              valor.translation.height > 110,
                              abs(valor.translation.width) < 100 else { return }
                        acao()
                    }
            )
    }
}

extension View {
    func voltarComGesto(_ acao: (() -> Void)?) -> some View { modifier(VoltarComGesto(acao: acao)) }
    func puxarParaFechar(_ acao: @escaping () -> Void) -> some View { modifier(PuxarParaFechar(acao: acao)) }
}
