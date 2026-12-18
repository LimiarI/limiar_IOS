import SwiftUI

struct OfensivaView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        let ofensiva = loja.dados.ofensiva()
        return VStack(spacing: 0) {
            Cabecalho(titulo: "Dias seguidos") { nav.fluxo = nil }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 16) {
                        Image(systemName: "flame")
                            .font(.system(size: 46, weight: .light))
                            .foregroundStyle(Color.ambar)
                            .frame(width: 96, height: 96)
                            .background(Color.quente, in: Circle())
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("\(ofensiva.dias)").font(.system(size: 56, weight: .heavy)).foregroundStyle(Color.texto)
                            Text(ofensiva.dias == 1 ? "dia" : "dias seguidos").modifier(Apoio())
                        }
                    }
                    .frame(maxWidth: .infinity)

                    semana(ofensiva)

                    let missoes = loja.dados.missoes()
                    Text("Atividades de hoje · \(missoes.filter { $0 }.count) de 3")
                        .font(.headline)
                        .foregroundStyle(Color.texto)
                    Cartao {
                        missao("face.smiling", "Dizer como você está", missoes[0]) {
                            nav.aba = .inicio
                            nav.fluxo = nil
                        }
                        missao("star", "Marcar um bom hábito", missoes[1]) {
                            nav.aba = .boas
                            nav.fluxo = nil
                        }
                        missao("wind", "Respirar uma vez", missoes[2]) { nav.fluxo = .respirar }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Folgas disponíveis: \(ofensiva.folgas)").font(.headline).foregroundStyle(Color.texto)
                        Text("Se você faltar um dia, uma folga cobre e a contagem continua.").modifier(Apoio())
                    }
                    .modifier(Caixa())

                    if let premio = ofensiva.proximoPremio {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Próximo prêmio: \(premio) dias 🏆").font(.headline).foregroundStyle(Color.texto)
                            Text("Qualquer registro no dia conta, inclusive o de recaída.").modifier(Apoio())
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
                    }
                }
                .padding(18)
            }
        }
    }

    private func semana(_ ofensiva: Ofensiva) -> some View {
        var calendario = Calendar.current
        calendario.firstWeekday = 2
        let inicio = calendario.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let dias = (0..<7).map { calendario.date(byAdding: .day, value: $0, to: inicio) ?? inicio }
        let ativos = loja.dados.diasAtivos ?? []
        let folga = dias.first { ofensiva.diasDeFolga.contains(Dia.chave($0)) }

        return VStack(spacing: 10) {
            HStack {
                ForEach(0..<7, id: \.self) { i in
                    let chave = Dia.chave(dias[i])
                    let ativo = ativos.contains(chave)
                    let descanso = ofensiva.diasDeFolga.contains(chave)
                    VStack(spacing: 6) {
                        Text(["S", "T", "Q", "Q", "S", "S", "D"][i]).font(.caption).foregroundStyle(Color.apagado)
                        ZStack {
                            Circle().fill(ativo ? Color.suave : (descanso ? Color.quente : Color.linha.opacity(0.5)))
                            if ativo || descanso {
                                Image(systemName: ativo ? "checkmark" : "wind")
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color.destaque)
                            }
                            if Calendar.current.isDateInToday(dias[i]) {
                                Circle().stroke(Color.ambar, lineWidth: 2)
                            }
                        }
                        .frame(width: 32, height: 32)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            if let folga {
                Text("\(artigo(folga)) você usou uma folga. A contagem continuou.")
                    .font(.footnote)
                    .foregroundStyle(Color.apagado)
            }
        }
        .modifier(Caixa())
    }

    private func artigo(_ data: Date) -> String {
        let dia = Calendar.current.component(.weekday, from: data)
        return ["No domingo", "Na segunda", "Na terça", "Na quarta", "Na quinta", "Na sexta", "No sábado"][dia - 1]
    }

    private func missao(_ icone: String, _ nome: String, _ feita: Bool, acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                Selo(icone: icone)
                Text(nome).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                Spacer()
                Image(systemName: feita ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .light))
                    .foregroundStyle(feita ? Color.destaque : Color.linha)
            }
            .frame(minHeight: 50)
        }
        .accessibilityValue(feita ? "Feita" : "Pendente")
    }
}

/// "Como você está hoje?" no Início. A resposta muda conforme o dia.
struct HumorView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    private let nomes = ["Ótimo", "Bem", "Mais ou menos", "Mal", "Muito mal"]
    private let estados = ["ótimo", "bem", "mais ou menos", "difícil", "pesado"]

    var body: some View {
        let hoje = loja.dados.humor?[Dia.chave(Date())]
        // Altura fixa: o cartão não cresce nem pula quando a pessoa responde.
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(hoje.map { "Hoje está \(estados[$0])" } ?? "Como você está hoje?")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.texto)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                if let hoje, hoje >= 3 {
                    if hoje == 4 || loja.dados.semanaPesada {
                        Button("Falar com alguém ›") { nav.fluxo = .ajuda }
                            .modifier(Link2())
                    } else {
                        Button("Respirar 1 minuto ›") { nav.fluxo = .respirar }
                            .modifier(Link2())
                    }
                }
            }
            .frame(minHeight: 44)
            HStack {
                ForEach(0..<5, id: \.self) { i in
                    Button {
                        loja.dados.anotarHumor(i)
                    } label: {
                        Rosto(nivel: i)
                            .stroke(Color.destaque, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                            .frame(width: 30, height: 30)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(hoje == i ? Color.suave : .clear, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .accessibilityLabel(nomes[i])
                    .accessibilityAddTraits(hoje == i ? .isSelected : [])
                }
            }
        }
        .modifier(Caixa())
        .animation(.easeInOut(duration: 0.2), value: hoje)
    }
}
