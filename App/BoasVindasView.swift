import SwiftUI

struct BoasVindasView: View {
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
                        Image(systemName: item.0)
                            .font(.system(size: 17, weight: .light))
                            .foregroundStyle(Color.destaque)
                            .frame(width: 34, height: 34)
                            .background(Color.suave, in: RoundedRectangle(cornerRadius: 11))
                            .accessibilityHidden(true)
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

            // O guia inicial entra na próxima etapa; por enquanto o botão ainda não abre nada.
            Button {
            } label: {
                Text("Vamos começar")
                    .font(.headline)
                    .foregroundStyle(Color.sobreDestaque)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Color.destaque, in: Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.top, 80)
            .padding(.bottom, 12)
            .background {
                ZStack {
                    Mar().fill(Color.destaque.opacity(0.22))
                    Mar(fechado: false).stroke(Color.destaque, lineWidth: 3)
                }
                .ignoresSafeArea(edges: .bottom)
                .accessibilityHidden(true)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
    }
}
