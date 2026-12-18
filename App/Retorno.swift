import SwiftUI

/// Retorno do que a pessoa informou. Um só formato no app inteiro, no alto da tela.
struct RetornoView: View {
    @EnvironmentObject private var loja: Loja
    /// Quanto a pessoa já arrastou o aviso (para baixo ou para os lados).
    @State private var arrasto: CGSize = .zero

    private func dispensar() { withAnimation(.easeOut(duration: 0.25)) { loja.retorno = nil } }

    var body: some View {
        VStack {
            Spacer()
            if let retorno = loja.retorno {
                VStack(spacing: 2) {
                    Text(retorno.texto).font(.subheadline.weight(.semibold))
                    if let extra = retorno.extra {
                        Text(extra).font(.caption.weight(.bold)).foregroundStyle(Color.destaque)
                    }
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.texto)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(minHeight: 44)
                .background(Color.cartao, in: Capsule())
                .overlay(Capsule().stroke(Color.destaque.opacity(0.45), lineWidth: 1))
                .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
                .padding(.horizontal, 28)
                // Acima do menu inferior, sem empurrar nada.
                .padding(.bottom, 96)
                .offset(arrasto)
                .opacity(1 - min(0.6, Double(max(abs(arrasto.width), arrasto.height)) / 200))
                .gesture(DragGesture(minimumDistance: 8)
                    .onChanged { v in arrasto = CGSize(width: v.translation.width, height: max(0, v.translation.height)) }
                    .onEnded { v in
                        let sai = v.translation.height > 40 || abs(v.translation.width) > 60
                            || v.predictedEndTranslation.height > 100 || abs(v.predictedEndTranslation.width) > 160
                        if sai {
                            dispensar()
                        } else {
                            withAnimation(.easeOut(duration: 0.2)) { arrasto = .zero }
                        }
                    })
                .onTapGesture { dispensar() }
                .accessibilityAction(named: "Dispensar") { dispensar() }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .accessibilityElement(children: .combine)
                .task(id: retorno.id) {
                    UIAccessibility.post(notification: .announcement,
                                         argument: [retorno.texto, retorno.extra].compactMap { $0 }.joined(separator: ". "))
                    try? await Task.sleep(for: .seconds(3))
                    if !Task.isCancelled { loja.retorno = nil }
                }
            }
        }
        .animation(.easeOut(duration: 0.25), value: loja.retorno?.id)
        .onChange(of: loja.retorno?.id) { _, _ in arrasto = .zero }
        .allowsHitTesting(loja.retorno != nil)
    }
}

/// As cinco intensidades da vontade.
struct Intensidade: View {
    static let nomes = ["Calma", "Leve", "Média", "Forte", "Demais"]

    let marcado: Int?
    let tocar: (Int) -> Void

    var body: some View {
        HStack {
            ForEach(0..<5, id: \.self) { i in
                Button { tocar(i) } label: {
                    VStack(spacing: 4) {
                        Rosto(nivel: i)
                            .stroke(marcado == i ? Escala.tinta(i) : Color.texto, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                            .frame(width: 30, height: 30)
                        Text(Intensidade.nomes[i]).font(.caption).foregroundStyle(Color.texto)
                    }
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(marcado == i ? Escala.fundo(i) : .clear, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(marcado == i ? Escala.borda(i) : .clear, lineWidth: 1.5))
                }
                .accessibilityAddTraits(marcado == i ? .isSelected : [])
            }
        }
    }
}

/// Texto que a pessoa escreve com as próprias palavras (hábito ou motivo).
struct CampoProprio: View {
    @EnvironmentObject private var loja: Loja
    let exemplo: String
    let campo: WritableKeyPath<Dados, String?>

    var body: some View {
        TextField(exemplo, text: Binding(
            get: { loja.dados[keyPath: campo] ?? "" },
            set: { loja.dados[keyPath: campo] = $0 }))
            .foregroundStyle(Color.texto)
            .submitLabel(.done)
            .modifier(Caixa())
    }
}
