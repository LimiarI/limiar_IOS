import SwiftUI

struct BoasVindasView: View {
    let comecar: () -> Void

    private let itens = [
        ("clock", "Veja seu tempo livre crescer"),
        ("water.waves", "Ajuda na hora da vontade"),
        ("safari", "Descubra seus gatilhos"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)
            VStack(spacing: 6) {
                Logo(largura: 124)
                Text("limiar")
                    .font(.system(size: 38, weight: .bold))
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

            RodapeMar(titulo: "Vamos começar", acao: comecar)
        }
        .background(Color.fundo.ignoresSafeArea())
    }
}
