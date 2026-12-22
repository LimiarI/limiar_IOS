import SwiftUI

struct ProgressoView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var aberta: String?

    let habito: String
    let contagem: Contagem
    let agora: Date
    let voltar: () -> Void

    /// Do mais longo para o mais curto, contando o período em andamento.
    private var melhores: [Periodo] {
        let todos = contagem.periodos + [Periodo(inicio: contagem.inicio, fim: max(agora, contagem.inicio))]
        return Array(todos.sorted { $0.duracao > $1.duracao }.prefix(3))
    }

    private var marcos: [(Marco, String)] {
        // Seguem a contagem atual, como a próxima meta do Início; o que já foi alcançado fica no recorde e no total.
        let atual = contagem.atual(em: agora)
        let feitos = Marcos.todos.filter { $0.segundos <= atual }.suffix(2)
        let proximos = Marcos.todos.filter { $0.segundos > atual }.prefix(3)
        return feitos.map { ($0, "feito") } + proximos.enumerated().map { ($0.element, $0.offset == 0 ? "o próximo" : "") }
    }

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Progresso", voltar: voltar)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 10) {
                        numero("clock", Duracao.curta(contagem.total(em: agora)), "somado", chave: "total")
                        numero("trophy", Duracao.curta(contagem.recorde(em: agora)), "recorde", chave: "recorde")
                        numero("water.waves", "\(loja.dados.ondas?.count ?? 0)", "vencidas", chave: "vencidas")
                    }
                    explicacao("total", "Tempo total sem recaída, somando todas as contagens. Esse total nunca diminui.")
                    explicacao("recorde", "Sua contagem mais longa até hoje.")
                    explicacao("vencidas", "Vezes em que você sentiu a vontade e não agiu.", atalho: "Ver no Diário") {
                        aberta = nil
                        nav.aba = .diario
                        nav.fluxo = nil
                    }

                    titulo("Seus melhores tempos", chave: "melhores")
                    explicacao("melhores", "Suas três contagens mais longas e o mês em que terminaram.")
                    Cartao {
                        ForEach(Array(melhores.enumerated()), id: \.offset) { posicao, periodo in
                            HStack(spacing: 12) {
                                Text(["🥇", "🥈", "🥉"][posicao]).font(.title2)
                                Text(Duracao.curta(periodo.duracao)).font(.headline)
                                Spacer()
                                Text(periodo.inicio.formatted(.dateTime.month(.wide).locale(Locale(identifier: "pt_BR"))))
                                    .font(.footnote)
                                    .foregroundStyle(Color.apagado)
                            }
                            .foregroundStyle(Color.texto)
                            .padding(.vertical, 11)
                        }
                    }

                    titulo("Marcos", chave: "marcos")
                    explicacao("marcos", "Metas de tempo sem recaída. Quando você recomeça, elas voltam a contar do começo; o que você já alcançou fica no recorde e no total.")
                    Cartao {
                        ForEach(marcos, id: \.0.nome) { marco, estado in
                            Linha(icone: estado == "feito" ? "checkmark" : "target", nome: marco.nome, valor: estado)
                        }
                    }

                    ResumoSemana()

                    Cartao {
                        Button { nav.fluxo = .padroes } label: {
                            HStack {
                                Linha(icone: "safari", nome: "Padrões", valor: "")
                                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.apagado)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    if !contagem.periodos.isEmpty {
                        periodos
                    }
                }
                .padding(18)
            }
        }
    }

    /// Os seis períodos mais recentes, em dias.
    private var periodos: some View {
        let ultimos = (contagem.periodos.map(\.duracao) + [contagem.atual(em: agora)])
            .suffix(6)
            .map { Int($0 / 86_400) }
        let maior = max(1, ultimos.max() ?? 1)
        return VStack(alignment: .leading, spacing: 10) {
            Text("Seus últimos períodos (dias)").font(.footnote).foregroundStyle(Color.apagado)
            HStack(alignment: .bottom) {
                ForEach(Array(ultimos.enumerated()), id: \.offset) { _, dias in
                    VStack(spacing: 6) {
                        Capsule()
                            .fill(dias == maior ? Color.ambar : Color.destaque.opacity(0.35))
                            .frame(width: 22, height: max(6, CGFloat(dias) / CGFloat(maior) * 64))
                        Text("\(dias)").font(.caption).foregroundStyle(Color.apagado)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .modifier(Caixa())
    }

    private func alternar(_ chave: String) {
        withAnimation(.easeOut(duration: 0.22)) { aberta = aberta == chave ? nil : chave }
    }

    /// Explicação curta que abre abaixo do que foi tocado.
    @ViewBuilder private func explicacao(_ chave: String, _ texto: String, atalho: String? = nil,
                                         acao: (() -> Void)? = nil) -> some View {
        if aberta == chave {
            VStack(alignment: .leading, spacing: 6) {
                Text(texto).font(.subheadline).foregroundStyle(Color.texto)
                if let atalho, let acao {
                    Button(atalho, action: acao).modifier(Link2())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.suave, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.destaque.opacity(0.35), lineWidth: 1))
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }

    private func titulo(_ texto: String, chave: String) -> some View {
        Button { alternar(chave) } label: {
            Text("\(texto) ›")
                .font(.headline)
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityAddTraits(.isHeader)
        .accessibilityHint("Mostra o que significa")
    }

    private func numero(_ icone: String, _ valor: String, _ nome: String, chave: String) -> some View {
        Button { alternar(chave) } label: {
            VStack(spacing: 4) {
                Image(systemName: icone)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(Color.destaque)
                Text(valor).font(.title3.bold()).foregroundStyle(Color.texto)
                Text(nome).font(.footnote).foregroundStyle(Color.apagado)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.destaque, lineWidth: aberta == chave ? 2 : 0))
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(EncolheAoToque())
        .accessibilityHint("Mostra o que significa")
    }
}
