import SwiftUI

struct ProgressoView: View {
    @EnvironmentObject private var loja: Loja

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
        let recorde = contagem.recorde(em: agora)
        let feitos = Marcos.todos.filter { $0.segundos <= recorde }.suffix(2)
        let proximos = Marcos.todos.filter { $0.segundos > recorde }.prefix(3)
        return feitos.map { ($0, "feito") } + proximos.enumerated().map { ($0.element, $0.offset == 0 ? "o próximo" : "") }
    }

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Progresso", voltar: voltar)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 10) {
                        numero("clock", Duracao.curta(contagem.total(em: agora)), "somado")
                        numero("trophy", Duracao.curta(contagem.recorde(em: agora)), "recorde")
                        numero("water.waves", "\(loja.dados.ondas?.count ?? 0)", "vencidas")
                    }

                    titulo("Seus melhores tempos")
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

                    titulo("Marcos")
                    Cartao {
                        ForEach(marcos, id: \.0.nome) { marco, estado in
                            Linha(icone: estado == "feito" ? "checkmark" : "target", nome: marco.nome, valor: estado)
                        }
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

    private func titulo(_ texto: String) -> some View {
        Text(texto)
            .font(.headline)
            .foregroundStyle(Color.texto)
            .accessibilityAddTraits(.isHeader)
    }

    private func numero(_ icone: String, _ valor: String, _ nome: String) -> some View {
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
        .accessibilityElement(children: .combine)
    }
}
