import SwiftUI

struct BoasVindasView: View {
    let comecar: () -> Void
    var importar: (() -> Void)?

    private let itens = [
        ("clock", "Veja seu tempo livre crescer"),
        ("water.waves", "Ajuda na hora da vontade"),
        ("safari", "Veja quando a vontade mais aparece"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)
            VStack(spacing: 6) {
                Logo(largura: 124)
                Text("Limiar")
                    .font(.marca(38))
                    .foregroundStyle(Color.destaque)
                Text("Sua pausa antes de agir.")
                    .font(.callout)
                    .foregroundStyle(Color.apagado)
            }
            .accessibilityElement(children: .combine)

            VStack(spacing: 0) {
                ForEach(Array(itens.enumerated()), id: \.offset) { posicao, item in
                    if posicao > 0 {
                        Divider().overlay(Color.linha).padding(.leading, 46)
                    }
                    HStack(spacing: 12) {
                        Selo(icone: item.0)
                        Text(item.1)
                            .font(.subheadline)
                            .foregroundStyle(Color.texto)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 11)
                }
            }
            .padding(.horizontal, 14)
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 24)
            .padding(.top, 32)

            Spacer(minLength: 24)

            if let importar {
                Button("Já tenho um backup", action: importar)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.apagado)
                    .frame(minHeight: 44)
            }
            RodapeMar(titulo: "Vamos começar", acao: comecar)
        }
        .background(Color.fundo.ignoresSafeArea())
    }
}
