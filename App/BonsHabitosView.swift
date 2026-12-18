import SwiftUI

struct BonsHabitosView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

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

                    Text("Marque o que você fez hoje.").modifier(Apoio())

                    Cartao {
                        ForEach(loja.dados.boasVisiveis) { item in
                            linha(item)
                        }
                    }

                    // Espaço para o botão flutuante não cobrir o último item.
                    Color.clear.frame(height: 72)
                }
                .padding(18)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            BotaoFlutuante(icone: "plus", nome: "Novo bom hábito") { nav.fluxo = .novaBoa }
        }
    }

    private var frase: String {
        switch feitos.count {
        case 0: "Nenhum marcado hoje"
        case 1: "marcado hoje"
        default: "marcados hoje"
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
}

/// Tela para criar um bom hábito próprio.
struct NovoBomHabitoView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var nome = ""
    @FocusState private var foco: Bool

    private var vazio: Bool { nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Novo bom hábito") { nav.fluxo = nil }
            VStack(alignment: .leading, spacing: 12) {
                Text("Algo simples que você fez ou quer fazer hoje.").modifier(Apoio())
                TextField("Ex.: caminhar 10 minutos", text: $nome)
                    .foregroundStyle(Color.texto)
                    .focused($foco)
                    .submitLabel(.done)
                    .onSubmit(adicionar)
                    .modifier(Caixa())
            }
            .padding(18)
            Spacer()
            BotaoPrincipal(titulo: "Adicionar", acao: adicionar)
                .opacity(vazio ? 0.45 : 1)
                .disabled(vazio)
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .onAppear { foco = true }
    }

    private func adicionar() {
        guard !vazio else { return }
        loja.dados.adicionarBoa(nome)
        loja.avisar("Adicionado e marcado hoje.")
        nav.fluxo = nil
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
