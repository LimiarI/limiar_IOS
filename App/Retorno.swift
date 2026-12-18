import SwiftUI

/// Retorno do que a pessoa informou. Um só formato no app inteiro, no alto da tela.
struct RetornoView: View {
    @EnvironmentObject private var loja: Loja

    var body: some View {
        VStack {
            if let retorno = loja.retorno {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(Color.destaque)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(retorno.texto).font(.subheadline.weight(.semibold))
                        if let extra = retorno.extra {
                            Text(extra).font(.caption.weight(.bold)).foregroundStyle(Color.destaque)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Color.texto)
                .padding(14)
                .background(Color.cartao, in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.destaque.opacity(0.5), lineWidth: 1))
                .padding(.horizontal, 14)
                .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
                .padding(.top, 8)
                .onTapGesture { loja.retorno = nil }
                .transition(.move(edge: .top).combined(with: .opacity))
                .accessibilityElement(children: .combine)
                .task(id: retorno.id) {
                    UIAccessibility.post(notification: .announcement,
                                         argument: [retorno.texto, retorno.extra].compactMap { $0 }.joined(separator: ". "))
                    try? await Task.sleep(for: .seconds(3.5))
                    if !Task.isCancelled { loja.retorno = nil }
                }
            }
            Spacer()
        }
        .animation(.snappy, value: loja.retorno)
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
                            .stroke(Color.destaque, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                            .frame(width: 30, height: 30)
                        Text(Intensidade.nomes[i]).font(.caption).foregroundStyle(Color.texto)
                    }
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(marcado == i ? Color.suave : .clear, in: RoundedRectangle(cornerRadius: 14))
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
