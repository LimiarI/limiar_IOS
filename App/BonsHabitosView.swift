import SwiftUI

struct BonsHabitosView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var nova = ""

    private var feitos: [String] { loja.dados.boasDeHoje() }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Bons hábitos").font(.title.bold()).foregroundStyle(Color.texto)
                Spacer()
                Button("Editar lista") { nav.fluxo = .editarBoas }.modifier(Link2())
            }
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
                        ForEach(loja.dados.boasVisiveis) { item in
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
        return Button {
            loja.dados.alternarBoa(item.nome)
            if !marcado { loja.avisar("Marcado. Fica no seu calendário.") }
        } label: {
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
        guard !nova.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        loja.dados.adicionarBoa(nova)
        loja.avisar("Adicionado e marcado hoje.")
        nova = ""
    }
}

struct EditarBoasView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Editar lista") { nav.fluxo = nil }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Oculte o que não usa. O que já foi marcado continua no calendário.").modifier(Apoio())
                    Cartao {
                        ForEach(Opcoes.boas) { item in
                            let oculta = loja.dados.boasOcultas?.contains(item.nome) == true
                            linha(item.nome, acao: oculta ? "Mostrar" : "Ocultar") {
                                loja.dados.alternarOculta(item.nome)
                                loja.avisar(oculta ? "De volta à sua lista." : "Oculto. Pode mostrar de novo aqui.")
                            }
                        }
                        ForEach(loja.dados.boasExtras ?? [], id: \.self) { nome in
                            linha(nome, acao: "Remover") {
                                loja.dados.removerBoa(nome)
                                loja.avisar("Removido. O que foi marcado continua no calendário.")
                            }
                        }
                    }
                }
                .padding(18)
            }
            BotaoPrincipal(titulo: "Pronto") { nav.fluxo = nil }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
    }

    private func linha(_ nome: String, acao: String, tocar: @escaping () -> Void) -> some View {
        HStack {
            Text(nome).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
            Spacer()
            Button(acao, action: tocar).modifier(Link2())
                .accessibilityLabel("\(acao) \(nome)")
        }
        .frame(minHeight: 50)
    }
}
