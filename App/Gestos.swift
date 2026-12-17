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

/// Deslizar para a esquerda mostra o botão de apagar.
struct Deslizavel<Conteudo: View>: View {
    let fundo: Color
    let apagar: () -> Void
    @ViewBuilder let conteudo: Conteudo

    @State private var aberto = false
    @GestureState private var arrasto: CGFloat = 0

    private let largura: CGFloat = 72

    var body: some View {
        let dx = min(0, max(-largura * 1.3, (aberto ? -largura : 0) + arrasto))
        ZStack(alignment: .trailing) {
            if dx < 0 {
                Button {
                    aberto = false
                    apagar()
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(Color.sobreDestaque)
                        .frame(width: largura - 8)
                        .frame(maxHeight: .infinity)
                        .background(Color.destaque, in: RoundedRectangle(cornerRadius: 14))
                }
                .accessibilityLabel("Apagar")
            }
            conteudo
                .background(fundo)
                .disabled(arrasto != 0)
                .offset(x: dx)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 20)
                .updating($arrasto) { valor, estado, _ in
                    guard abs(valor.translation.width) > abs(valor.translation.height) else { return }
                    estado = valor.translation.width
                }
                .onEnded { valor in
                    guard abs(valor.translation.width) > abs(valor.translation.height) else { return }
                    withAnimation(.snappy) { aberto = valor.translation.width < -36 }
                }
        )
        .accessibilityAction(named: "Apagar", apagar)
    }
}

extension View {
    func voltarComGesto(_ acao: (() -> Void)?) -> some View { modifier(VoltarComGesto(acao: acao)) }
    func puxarParaFechar(_ acao: @escaping () -> Void) -> some View { modifier(PuxarParaFechar(acao: acao)) }
}
