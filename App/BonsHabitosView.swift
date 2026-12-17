import SwiftUI

struct BonsHabitosView: View {
    @EnvironmentObject private var loja: Loja
    @State private var nova = ""

    private var feitos: [String] { loja.dados.boasDeHoje() }

    var body: some View {
        VStack(spacing: 0) {
            Text("Bons hábitos")
                .font(.title.bold())
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 14) {
                        Text("\(feitos.count)")
                            .font(.system(size: 40, weight: .bold))
                        Text(frase).font(.headline)
                        Spacer()
                    }
                    .foregroundStyle(Color.texto)
                    .padding(14)
                    .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))

                    Text("Os simples também contam. Marque o que você fez hoje.").modifier(Apoio())

                    Cartao {
                        ForEach(Opcoes.boas + (loja.dados.boasExtras ?? []).map { Opcao(nome: $0, icone: "star") }) { item in
                            linha(item)
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("Outro bom hábito", text: $nova)
                            .foregroundStyle(Color.texto)
                            .submitLabel(.done)
                            .onSubmit(adicionar)
                            .modifier(Caixa())
                        Button(action: adicionar) {
                            Image(systemName: "plus")
                                .foregroundStyle(Color.sobreDestaque)
                                .frame(width: 52, height: 52)
                                .background(Color.destaque, in: Circle())
                        }
                        .accessibilityLabel("Adicionar")
                    }
                }
                .padding(18)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var frase: String {
        switch feitos.count {
        case 0: "O dia ainda está começando."
        case 1, 2: "Bom começo hoje."
        default: "Um dia cheio de bons hábitos."
        }
    }

    private func linha(_ item: Opcao) -> some View {
        let marcado = feitos.contains(item.nome)
        return Button { loja.dados.alternarBoa(item.nome) } label: {
            HStack(spacing: 12) {
                Selo(icone: item.icone)
                Text(item.nome).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                Spacer()
                Image(systemName: marcado ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(marcado ? Color.destaque : Color.linha)
            }
            .frame(minHeight: 50)
        }
        .accessibilityAddTraits(marcado ? .isSelected : [])
    }

    private func adicionar() {
        loja.dados.adicionarBoa(nova)
        nova = ""
    }
}
