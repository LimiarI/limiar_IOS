import SwiftUI

struct ProgressoView: View {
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
            HStack(spacing: 14) {
                Button(action: voltar) {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Color.texto)
                        .frame(width: 44, height: 44)
                        .background(Color.cartao, in: Circle())
                }
                .accessibilityLabel("Voltar")
                Text("Progresso")
                    .font(.title2.bold())
                    .foregroundStyle(Color.texto)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 10) {
                        numero("clock", Duracao.curta(contagem.total(em: agora)), "total")
                        numero("trophy", Duracao.curta(contagem.recorde(em: agora)), "recorde")
                    }

                    titulo("Seus melhores tempos")
                    Cartao {
                        ForEach(Array(melhores.enumerated()), id: \.offset) { posicao, periodo in
                            HStack(spacing: 12) {
                                Text(["🥇", "🥈", "🥉"][posicao]).font(.title2)
                                Text(Duracao.curta(periodo.duracao)).font(.headline)
                                Spacer()
                                Text(periodo.inicio.formatted(.dateTime.month(.wide).locale(Locale(identifier: "pt_BR"))))
                                    .font(.caption)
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
                }
                .padding(18)
            }
        }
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
            Text(nome).font(.caption).foregroundStyle(Color.apagado)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.cartao, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}
