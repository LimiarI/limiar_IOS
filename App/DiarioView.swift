import SwiftUI

struct DiarioView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var paraApagar: Registro?

    private var registros: [Registro] {
        (loja.dados.registros ?? []).sorted { $0.data > $1.data }
    }

    private var dias: [(dia: Date, itens: [Registro])] {
        Dictionary(grouping: registros) { Calendar.current.startOfDay(for: $0.data) }
            .map { (dia: $0.key, itens: $0.value) }
            .sorted { $0.dia > $1.dia }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Diário").font(.title.bold()).foregroundStyle(Color.texto)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            if registros.isEmpty {
                vazio
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        SemanaView(registros: registros)
                        ResumoSemana()
                        botaoCalendario
                        if let padroes = Padroes(registros: loja.dados.registrosDoHabito), padroes.temPico {
                            cartaoPadrao(padroes)
                        }
                        ForEach(dias, id: \.dia) { grupo in
                            Text(nome(grupo.dia)).font(.footnote).foregroundStyle(Color.apagado)
                            Cartao {
                                ForEach(grupo.itens) { registro in
                                    Deslizavel(fundo: .cartao, apagar: { paraApagar = registro }) {
                                        Button { nav.fluxo = .registro(registro, novo: false) } label: {
                                            linha(registro)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(18)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !registros.isEmpty {
                Button(action: novo) {
                    Image(systemName: "pencil")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(Color.sobreDestaque)
                        .frame(width: 56, height: 56)
                        .background(Color.destaque, in: Circle())
                        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                }
                .accessibilityLabel("Nova anotação")
                .padding(.trailing, 20)
                .padding(.bottom, 40)
            }
        }
        .alert("Apagar esta anotação?", isPresented: Binding(
            get: { paraApagar != nil }, set: { if !$0 { paraApagar = nil } })) {
            Button("Manter", role: .cancel) {}
            Button("Apagar", role: .destructive) {
                if let registro = paraApagar {
                    loja.dados.apagar(registro)
                    loja.avisar("Anotação apagada.")
                }
            }
        }
    }

    private var botaoCalendario: some View {
        Button { nav.fluxo = .calendario } label: {
            Label("Ver calendário", systemImage: "calendar")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(Color.suave, in: Capsule())
        }
    }

    private var vazio: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "book.closed")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color.destaque)
                .frame(width: 96, height: 96)
                .background(Color.suave, in: Circle())
                .accessibilityHidden(true)
            Text("Seu diário começa aqui").font(.headline).foregroundStyle(Color.texto)
            Text("Com 3 anotações, o app mostra seus padrões.").modifier(Apoio())
            ResumoSemana()
            if !contado.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("No guia, você marcou").font(.footnote).foregroundStyle(Color.apagado)
                    Text(contado).font(.headline).foregroundStyle(Color.texto)
                }
                .modifier(Caixa())
            }
            Spacer()
            botaoCalendario
            BotaoPrincipal(titulo: "Fazer uma anotação", acao: novo)
        }
        .padding(18)
    }

    /// Horário e gatilho ditos no guia.
    private var contado: String {
        [loja.dados.horarios.first, loja.dados.gatilhos.first].compactMap { $0 }.joined(separator: " · ")
    }

    private func novo() {
        let registro = Registro(data: Date(), tipo: .novo, habito: loja.dados.habitoEmTela)
        nav.fluxo = .registro(registro, novo: true)
    }

    private func cartaoPadrao(_ padroes: Padroes) -> some View {
        Button { nav.fluxo = .padroes } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text("Um padrão apareceu").font(.headline).foregroundStyle(Color.texto)
                Text("\(loja.dados.registrosDoHabito.filter(\.informa).count >= 6 ? "Por volta das \(Padroes.faixas[padroes.pico]) aparece com frequência nas suas anotações" : "Você anotou mais momentos por volta das \(Padroes.faixas[padroes.pico])")\(padroes.emocoes.first.map { ", com \($0.nome.lowercased())" } ?? ""). Ver →")
                    .modifier(Apoio())
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
        }
    }

    private func linha(_ registro: Registro) -> some View {
        let (icone, nome): (String, String) = switch registro.tipo {
        case .vitoria: ("water.waves", "Venceu a vontade")
        case .recaida: ("arrow.counterclockwise", "Recaída")
        case .novo: ("pencil", "Anotação")
        }
        let hora = registro.data.formatted(.dateTime.hour().minute().locale(Locale(identifier: "pt_BR")))
        let valor = [hora, registro.emocao.first?.lowercased()].compactMap { $0 }.joined(separator: " · ")
        return Linha(icone: icone, nome: nome, valor: valor)
    }

    private func nome(_ dia: Date) -> String {
        if Calendar.current.isDateInToday(dia) { return "Hoje" }
        if Calendar.current.isDateInYesterday(dia) { return "Ontem" }
        return dia.formatted(.dateTime.weekday(.wide).day().month(.abbreviated).locale(Locale(identifier: "pt_BR")))
    }
}

/// O que os últimos 7 dias mostram. Só aparece o que existe.
struct ResumoSemana: View {
    @EnvironmentObject private var loja: Loja

    var body: some View {
        let semana = loja.dados.semana()
        if !semana.vazia || !loja.dados.revisaoSemanal.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Seus últimos 7 dias").font(.headline).foregroundStyle(Color.texto)
                ForEach(linhas(semana), id: \.self) { Text($0).modifier(Apoio()) }
                ForEach(loja.dados.revisaoSemanal, id: \.self) {
                    Text($0).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                }
            }
            .modifier(Caixa())
            .accessibilityElement(children: .combine)
        }
    }

    private func linhas(_ s: Semana) -> [String] {
        var saida: [String] = []
        if s.sos > 0 { saida.append("SOS usado: \(s.sos) \(s.sos == 1 ? "vez" : "vezes")") }
        if s.ondas > 0 { saida.append("Vontades vencidas: \(s.ondas)") }
        if s.baixou > 0 { saida.append("A vontade baixou em \(s.baixou) de \(s.medidas)") }
        if s.diasBons > 0 { saida.append("Dias com bons hábitos: \(s.diasBons)") }
        if s.anotacoes > 0 { saida.append("Anotações: \(s.anotacoes)") }
        return saida
    }
}

/// A semana atual, de segunda a domingo.
struct SemanaView: View {
    let registros: [Registro]

    var body: some View {
        var calendario = Calendar.current
        calendario.firstWeekday = 2
        let inicio = calendario.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return HStack {
            ForEach(0..<7, id: \.self) { i in
                let dia = calendario.date(byAdding: .day, value: i, to: inicio) ?? inicio
                let doDia = registros.filter { calendario.isDate($0.data, inSameDayAs: dia) }
                let recaida = doDia.contains { $0.tipo == .recaida }
                VStack(spacing: 6) {
                    Text(["S", "T", "Q", "Q", "S", "S", "D"][i]).font(.caption).foregroundStyle(Color.apagado)
                    ZStack {
                        Circle().fill(doDia.isEmpty ? Color.linha.opacity(0.5) : (recaida ? Color.quente : Color.suave))
                        if !doDia.isEmpty {
                            Image(systemName: recaida ? "arrow.counterclockwise" : "water.waves")
                                .font(.system(size: 13))
                                .foregroundStyle(Color.destaque)
                        }
                    }
                    .frame(width: 32, height: 32)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .modifier(Caixa())
    }
}

struct RegistroView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State var registro: Registro
    let novo: Bool
    @State private var confirmar = false
    @State private var venci = false

    /// Já está salva: pode ser apagada.
    private var salva: Bool { loja.dados.registros?.contains { $0.id == registro.id } == true }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(titulo).font(.title3.bold()).foregroundStyle(Color.texto)
                Spacer()
                BotaoIcone(icone: "xmark", nome: "Fechar", acao: sair)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if registro.tipo == .recaida {
                        let linhas = loja.dados.contexto(em: registro.data).linhasRecaida()
                        if !linhas.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(linhas, id: \.self) { Text($0).font(.subheadline.weight(.semibold)) }
                            }
                            .foregroundStyle(Color.texto)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.suave, in: RoundedRectangle(cornerRadius: 20))
                        }
                    }
                    Text("Opcional. O que você costuma sentir já vem marcado.")
                        .font(.footnote).foregroundStyle(Color.apagado)
                    if registro.tipo == .vitoria, let feitas = registro.ajudou, !feitas.isEmpty {
                        Text("O que você fez ajudou?").font(.headline).foregroundStyle(Color.texto)
                        Fichas(opcoes: feitas, marcados: registro.ajudou ?? []) { nome in
                            var atuais = registro.ajudou ?? []
                            if let i = atuais.firstIndex(of: nome) { atuais.remove(at: i) } else { atuais.append(nome) }
                            registro.ajudou = atuais
                        }
                        Text("Toque para tirar o que não ajudou.").modifier(Apoio())
                    }
                    grupo("Como você se sentia?", sentimentos, \.emocao)
                    grupo("Onde você estava?", Opcoes.locais, \.onde)
                    Text(pergunta).font(.headline).foregroundStyle(Color.texto)
                    TextField(exemplo, text: $registro.pensamento, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundStyle(Color.texto)
                        .modifier(Caixa())
                    if registro.tipo != .vitoria && !registro.pensamento.isEmpty {
                        Text("O que você responderia a esse pensamento?").font(.headline).foregroundStyle(Color.texto)
                        TextField("Ex.: já senti isso antes e passou", text: Binding(
                            get: { registro.resposta ?? "" },
                            set: { registro.resposta = $0 }), axis: .vertical)
                            .lineLimit(2...5)
                            .foregroundStyle(Color.texto)
                            .modifier(Caixa())
                        Text("Sua resposta aparece no próximo SOS.").modifier(Apoio())
                    }
                    if novo && registro.tipo == .novo {
                        Button { venci.toggle() } label: {
                            Label("Venci uma vontade", systemImage: "water.waves")
                                .font(.subheadline.weight(venci ? .semibold : .regular))
                                .foregroundStyle(Color.texto)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 44)
                                .background(venci ? Color.suave : Color.cartao, in: Capsule())
                                .overlay(Capsule().stroke(venci ? Color.destaque : Color.linha, lineWidth: venci ? 1.5 : 1))
                        }
                        .accessibilityAddTraits(venci ? .isSelected : [])
                    }
                    if salva {
                        Button("Apagar anotação") { confirmar = true }
                            .modifier(Link2())
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }

            HStack(spacing: 10) {
                Button(action: sair) {
                    Text(novo ? "Cancelar" : "Pular")
                        .font(.headline)
                        .foregroundStyle(Color.texto)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(Color.suave, in: Capsule())
                }
                BotaoPrincipal(titulo: "Salvar") {
                    if venci {
                        loja.dados.venci(registro)
                    } else {
                        loja.dados.salvar(registro)
                    }
                    loja.avisar(mensagem)
                    nav.aba = .diario
                    nav.fluxo = nil
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .puxarParaFechar(sair)
        .alert("Apagar esta anotação?", isPresented: $confirmar) {
            Button("Manter", role: .cancel) {}
            Button("Apagar", role: .destructive) {
                loja.dados.apagar(registro)
                loja.avisar("Anotação apagada.")
                sair()
            }
        }
    }

    /// Diz onde o que foi salvo vai voltar.
    private var mensagem: String {
        if venci { return "Vontade vencida registrada. Entra no resumo e no calendário." }
        if registro.tipo == .vitoria && !(registro.ajudou ?? []).isEmpty && registro.baixou {
            return "Salvo. Isso aparece no SOS quando a vontade vier."
        }
        if registro.tipo != .vitoria && !registro.pensamento.isEmpty && !(registro.resposta ?? "").isEmpty {
            return "Salvo. Sua resposta aparece no SOS."
        }
        if registro.tipo == .vitoria && !registro.pensamento.isEmpty {
            return "Salvo. Vai aparecer no próximo SOS."
        }
        let faltam = Padroes.minimo - loja.dados.registrosDoHabito.filter(\.informa).count
        if faltam > 0 {
            return "Salvo. \(faltam == 1 ? "Falta 1 anotação" : "Faltam \(faltam) anotações") para ver padrões."
        }
        return "Salvo. Entra no calendário e nos padrões."
    }

    private var titulo: String {
        switch registro.tipo {
        case .vitoria: "Anotar a vontade vencida"
        case .recaida: "O que aconteceu?"
        case .novo: novo ? "Nova anotação" : "Anotação"
        }
    }

    /// Os da pessoa primeiro; a lista é a mesma do guia e de Momentos difíceis.
    private var sentimentos: [String] {
        let meus = Opcoes.gatilhos.filter(loja.dados.gatilhos.contains)
        return meus + Opcoes.gatilhos.filter { !meus.contains($0) }
    }

    private var pergunta: String {
        switch registro.tipo {
        case .vitoria: "O que ajudou?"
        case .recaida: "O que passou pela cabeça?"
        case .novo: "Observações (opcional)"
        }
    }

    private var exemplo: String {
        switch registro.tipo {
        case .vitoria: "Ex.: saí para caminhar"
        case .novo: "Ex.: dia puxado, mas segui firme"
        case .recaida: "Ex.: só hoje não tem problema"
        }
    }

    private func sair() {
        nav.fluxo = nil
    }

    private func grupo(_ titulo: String, _ opcoes: [String],
                       _ campo: WritableKeyPath<Registro, [String]>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo).font(.headline).foregroundStyle(Color.texto)
            Fichas(opcoes: opcoes, marcados: registro[keyPath: campo]) { nome in
                if let posicao = registro[keyPath: campo].firstIndex(of: nome) {
                    registro[keyPath: campo].remove(at: posicao)
                } else {
                    registro[keyPath: campo].append(nome)
                }
            }
        }
    }
}

struct PadroesView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Padrões") { nav.fluxo = nil }
            if let padroes = Padroes(registros: loja.dados.registrosDoHabito) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if loja.dados.habitosAtivos.count > 1 {
                            Text("Hábito: \(loja.dados.nome(de: loja.dados.habitoEmTela))").modifier(Apoio())
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Horário das anotações").font(.footnote).foregroundStyle(Color.apagado)
                            barras(padroes)
                            Text(padroes.temPico
                                 ? (loja.dados.registrosDoHabito.filter(\.informa).count >= 6
                                    ? "Este horário se repete nas suas anotações."
                                    : "Poucas anotações: isto ainda pode mudar.")
                                 : "Os horários ainda estão espalhados. Com mais anotações, isso fica mais claro.")
                                .font(.footnote).foregroundStyle(Color.apagado)
                        }
                        .modifier(Caixa())
                        Cartao {
                            ForEach(Array(padroes.emocoes.prefix(2)), id: \.nome) { item in
                                Linha(icone: "heart", nome: item.nome, valor: vezes(item.vezes))
                            }
                            ForEach(Array(padroes.lugares.prefix(1)), id: \.nome) { item in
                                Linha(icone: "mappin", nome: item.nome, valor: vezes(item.vezes))
                            }
                        }
                        if let linha = HumorEVontades.linha(humor: loja.dados.humor ?? [:], registros: loja.dados.registrosDoHabito) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Humor e vontades").font(.footnote).foregroundStyle(Color.apagado)
                                Text(linha).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                            }
                            .modifier(Caixa())
                        }
                        let ondas = loja.dados.ondas?.count ?? 0
                        if ondas > 0 {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Pensou \"eu nunca consigo\"?").font(.footnote).foregroundStyle(Color.apagado)
                                Text(ondas == 1 ? "Você já venceu a vontade 1 vez." : "Você já venceu a vontade \(ondas) vezes.")
                                    .font(.headline).foregroundStyle(Color.texto)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.suave, in: RoundedRectangle(cornerRadius: 20))
                        }
                    }
                    .padding(18)
                }
                BotaoPrincipal(titulo: "Criar um plano para isso") {
                    nav.fluxo = .plano(loja.dados.planoDoPadrao, novo: true)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
            } else {
                Spacer()
            }
        }
    }

    private func vezes(_ n: Int) -> String { n == 1 ? "1 vez" : "\(n) vezes" }

    private func barras(_ padroes: Padroes) -> some View {
        let maior = max(1, padroes.porHorario.max() ?? 1)
        return HStack(alignment: .bottom) {
            ForEach(Array(padroes.porHorario.enumerated()), id: \.offset) { i, n in
                VStack(spacing: 6) {
                    Capsule()
                        .fill(i == padroes.pico ? Color.ambar : Color.destaque.opacity(0.35))
                        .frame(width: 22, height: max(6, CGFloat(n) / CGFloat(maior) * 80))
                    Text(Padroes.faixas[i]).font(.caption).foregroundStyle(Color.apagado)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(Padroes.faixas[i]): \(vezes(n))")
            }
        }
    }
}
