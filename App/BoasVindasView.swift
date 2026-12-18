import SwiftUI

struct BoasVindasView: View {
    let comecar: () -> Void
    var importar: (() -> Void)?
    /// Com conta aberta e sem dados neste iPhone: mostra qual é e deixa trocar (os Ajustes só existem depois do guia).
    var emailConta: String?
    var trocarConta: (() -> Void)?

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
            .fundoCartao(20)
            .padding(.horizontal, 24)
            .padding(.top, 32)

            if let trocarConta {
                VStack(spacing: 0) {
                    Text((emailConta ?? "").isEmpty ? "Conta conectada" : "Conectado como \(emailConta ?? "")")
                        .font(.footnote)
                        .foregroundStyle(Color.apagado)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button("Usar outra conta", action: trocarConta)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.apagado)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, 24)
                .padding(.top, 14)
            }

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
