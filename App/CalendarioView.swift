import SwiftUI

/// Mês a mês: o que foi informado em cada dia volta aqui.
struct CalendarioView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var mes = Date()
    @State private var dia = Date()

    private var calendario: Calendar {
        var c = Calendar.current
        c.firstWeekday = 2
        return c
    }

    private var dias: [Date] {
        guard let intervalo = calendario.dateInterval(of: .month, for: mes),
              let total = calendario.range(of: .day, in: .month, for: mes)?.count else { return [] }
        return (0..<total).compactMap { calendario.date(byAdding: .day, value: $0, to: intervalo.start) }
    }

    /// Casas vazias antes do dia 1 (semana começando na segunda).
    private var vazias: Int {
        guard let primeiro = dias.first else { return 0 }
        return (calendario.component(.weekday, from: primeiro) + 5) % 7
    }

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Calendário") { nav.fluxo = nil; nav.aba = .diario }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    grade
                    Text(resumoDoMes).modifier(Apoio())
                    Text(dia.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "pt_BR"))))
                        .font(.headline).foregroundStyle(Color.texto)
                    detalhes
                }
                .padding(18)
            }
        }
    }

    private var grade: some View {
        VStack(spacing: 6) {
            HStack {
                BotaoIcone(icone: "chevron.left", nome: "Mês anterior") { mudarMes(-1) }
                Spacer()
                Text(mes.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "pt_BR"))))
                    .font(.headline).foregroundStyle(Color.texto)
                Spacer()
                BotaoIcone(icone: "chevron.right", nome: "Próximo mês") { mudarMes(1) }
                    .disabled(calendario.isDate(mes, equalTo: Date(), toGranularity: .month))
                    .opacity(calendario.isDate(mes, equalTo: Date(), toGranularity: .month) ? 0.3 : 1)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 2) {
                ForEach(0..<7, id: \.self) { i in
                    Text(["S", "T", "Q", "Q", "S", "S", "D"][i]).font(.caption).foregroundStyle(Color.apagado)
                }
                ForEach(0..<vazias, id: \.self) { _ in Color.clear.frame(height: 44) }
                ForEach(dias, id: \.self) { d in casa(d) }
            }
        }
        .modifier(Caixa())
    }

    private func casa(_ d: Date) -> some View {
        let escolhido = calendario.isDate(d, inSameDayAs: dia)
        let futuro = d > Date()
        let marcado = temAlgo(d)
        return Button { dia = d } label: {
            VStack(spacing: 3) {
                Text("\(calendario.component(.day, from: d))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.texto)
                Circle().fill(marcado ? Color.destaque : .clear).frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(escolhido ? Color.suave : .clear, in: RoundedRectangle(cornerRadius: 14))
        }
        .disabled(futuro)
        .opacity(futuro ? 0.35 : 1)
        .accessibilityLabel(d.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "pt_BR"))))
        .accessibilityValue(marcado ? "com atividade" : "")
        .accessibilityAddTraits(escolhido ? .isSelected : [])
    }

    private func mudarMes(_ passo: Int) {
        guard let novo = calendario.date(byAdding: .month, value: passo, to: mes),
              let inicio = calendario.dateInterval(of: .month, for: novo)?.start else { return }
        mes = inicio
        dia = calendario.isDate(novo, equalTo: Date(), toGranularity: .month) ? Date() : inicio
    }

    private func registros(_ d: Date) -> [Registro] {
        (loja.dados.registros ?? []).filter { calendario.isDate($0.data, inSameDayAs: d) }.sorted { $0.data < $1.data }
    }

    /// Linhas do dia: rótulo e valor, só do que existe.
    private func linhas(_ d: Date) -> [(String, String)] {
        let chave = Dia.chave(d)
        let dados = loja.dados
        var saida: [(String, String)] = []
        let nomes = ["Ótimo", "Bem", "Mais ou menos", "Mal", "Muito mal"]
        if let nivel = dados.humor?[chave], nomes.indices.contains(nivel) { saida.append(("Como você estava", nomes[nivel])) }
        if let boas = dados.boas?[chave], !boas.isEmpty { saida.append(("Bons hábitos", boas.joined(separator: ", "))) }
        if dados.diasRespirados?.contains(chave) == true { saida.append(("Respiração", "Feita")) }
        if dados.planoFeito?.contains(chave) == true { saida.append(("Plano", "Feito")) }
        if let usado = dados.alivioUsado?[chave], !usado.isEmpty { saida.append(("O que você fez", usado.joined(separator: ", "))) }
        return saida
    }

    private func temAlgo(_ d: Date) -> Bool { !linhas(d).isEmpty || !registros(d).isEmpty }

    private var resumoDoMes: String {
        let comAlgo = dias.filter(temAlgo).count
        let ondas = (loja.dados.ondas ?? []).filter { calendario.isDate($0, equalTo: mes, toGranularity: .month) }.count
        var texto = "No mês: \(comAlgo) \(comAlgo == 1 ? "dia" : "dias") com atividade · \(ondas) \(ondas == 1 ? "vontade vencida" : "vontades vencidas")"
        let boas = dias.flatMap { loja.dados.boas?[Dia.chave($0)] ?? [] }
        let contagem = Dictionary(grouping: boas, by: { $0 }).mapValues(\.count)
        if let maior = contagem.max(by: { ($0.value, $1.key) < ($1.value, $0.key) }) {
            texto += " · bom hábito mais marcado: \(maior.key)"
        }
        return texto
    }

    @ViewBuilder private var detalhes: some View {
        let doDia = linhas(dia)
        let anotados = registros(dia)
        if doDia.isEmpty && anotados.isEmpty {
            Text("Nada marcado neste dia.").modifier(Apoio())
        } else {
            Cartao {
                ForEach(doDia, id: \.0) { rotulo, valor in
                    item(rotulo, valor)
                }
                ForEach(anotados) { registro in
                    Button { nav.fluxo = .registro(registro, novo: false) } label: {
                        item(cabecalho(registro), resumo(registro))
                    }
                }
            }
        }
    }

    private func item(_ rotulo: String, _ valor: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(rotulo).font(.footnote).foregroundStyle(Color.apagado)
            Text(valor).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
    }

    private func cabecalho(_ r: Registro) -> String {
        let nome = switch r.tipo {
        case .vitoria: "Venceu a vontade"
        case .recaida: "Recaída"
        case .novo: "Anotação"
        }
        return "\(r.data.formatted(.dateTime.hour().minute().locale(Locale(identifier: "pt_BR")))) · \(nome)"
    }

    private func resumo(_ r: Registro) -> String {
        var partes = r.emocao + r.onde + (r.pensamento.isEmpty ? [] : ["“\(r.pensamento)”"])
        if let resposta = r.resposta, !resposta.isEmpty { partes.append("Resposta: “\(resposta)”") }
        if let antes = r.antes, let depois = r.depois {
            partes.append("Vontade: \(Intensidade.nomes[antes]) → \(Intensidade.nomes[depois])")
        }
        partes += r.ajudou ?? []
        return partes.isEmpty ? "Sem detalhes" : partes.joined(separator: " · ")
    }
}
