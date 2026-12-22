import SwiftUI

extension Dados {
    static let sugestoesDeAnotacao = [
        "Uma coisa boa de hoje",
        "O que ajudou você hoje?",
        "Do que você se orgulha esta semana?",
        "Algo que você aprendeu sobre você",
        "O que você diria a si mesmo daqui a um mês?",
    ]

    /// O Diário guarda só as anotações livres; recaída e vitória são Momentos.
    var anotacoes: [Registro] { (registros ?? []).filter { $0.tipo == .novo } }

    func sugestaoDeHoje(em agora: Date = Date()) -> String {
        let n = Calendar.current.ordinality(of: .day, in: .year, for: agora) ?? 0
        return Dados.sugestoesDeAnotacao[n % Dados.sugestoesDeAnotacao.count]
    }

    /// O mesmo dia, um mês atrás: uma anotação ou uma vontade vencida. Recaída nunca é destacada.
    func haUmMes(em agora: Date = Date()) -> (dia: Date, texto: String)? {
        let c = Calendar.current
        guard let dia = c.date(byAdding: .month, value: -1, to: agora) else { return nil }
        let doDia = (registros ?? []).filter { c.isDate($0.data, inSameDayAs: dia) }
        if let nota = doDia.filter({ $0.tipo == .novo && !$0.pensamento.isEmpty }).max(by: { $0.data < $1.data }) {
            return (dia, "“\(nota.pensamento)”")
        }
        if doDia.contains(where: { $0.tipo == .vitoria }) { return (dia, "Você venceu uma vontade.") }
        return nil
    }

    /// Os últimos 7 dias, do mais antigo ao de hoje, marcando os dias com anotação.
    func diasEscritos(em agora: Date = Date()) -> [(dia: Date, escreveu: Bool)] {
        let c = Calendar.current
        let notas = anotacoes
        return (0..<7).reversed().compactMap { passo in
            guard let d = c.date(byAdding: .day, value: -passo, to: agora) else { return nil }
            return (d, notas.contains { c.isDate($0.data, inSameDayAs: d) })
        }
    }
}

struct DiarioView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var paraApagar: Registro?

    private var registros: [Registro] {
        loja.dados.anotacoes.sorted { $0.data > $1.data }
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
                Button("Calendário") { nav.fluxo = .calendario }.modifier(Link2())
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            if registros.isEmpty {
                vazio
            } else {
                // Lista nativa: o deslize para apagar é o mesmo dos Planos.
                List {
                    linhaSolta { sugestao }
                    if let mes = loja.dados.haUmMes() {
                        linhaSolta { haUmMes(mes) }
                    }
                    linhaSolta { cabecaDasAnotacoes }
                    ForEach(dias, id: \.dia) { grupo in
                        Text(nome(grupo.dia))
                            .font(.footnote.weight(.semibold)).foregroundStyle(Color.apagado)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 4, trailing: 18))
                        ForEach(Array(grupo.itens.enumerated()), id: \.element.id) { posicao, registro in
                            let primeira = posicao == 0
                            let ultima = posicao == grupo.itens.count - 1
                            Button { nav.fluxo = .registro(registro, novo: false) } label: {
                                linha(registro)
                                    .padding(.horizontal, 14)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        UnevenRoundedRectangle(topLeadingRadius: primeira ? 20 : 0, bottomLeadingRadius: ultima ? 20 : 0,
                                                               bottomTrailingRadius: ultima ? 20 : 0, topTrailingRadius: primeira ? 20 : 0)
                                            .fill(Color.cartao)
                                    )
                                    .overlay(alignment: .bottom) {
                                        if !ultima { Divider().overlay(Color.linha).padding(.horizontal, 14) }
                                    }
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 0, leading: 18, bottom: 0, trailing: 18))
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button { paraApagar = registro } label: { Label("Apagar", systemImage: "trash") }
                                    .tint(Color.destaque)
                            }
                        }
                    }
                    // Espaço para o botão flutuante não cobrir o último item.
                    Color.clear.frame(height: 84)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets())
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .animation(.easeOut(duration: 0.25), value: registros.map(\.id))
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !registros.isEmpty {
                BotaoFlutuante(icone: "pencil", nome: "Nova anotação", acao: { novo() })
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

    private func linhaSolta<C: View>(@ViewBuilder _ conteudo: () -> C) -> some View {
        conteudo()
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 7, leading: 18, bottom: 7, trailing: 18))
    }

    /// Convite para escrever: a pergunta do dia vira o título da anotação.
    private var sugestao: some View {
        let texto = loja.dados.sugestaoDeHoje()
        return Button {
            nav.sugestao = texto
            novo()
        } label: {
            HStack(spacing: 12) {
                Selo(icone: "pencil")
                VStack(alignment: .leading, spacing: 1) {
                    Text("Para começar").font(.footnote).foregroundStyle(Color.apagado)
                    Text(texto).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.apagado)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }

    /// O mesmo dia, um mês atrás; toque abre aquele dia no Calendário.
    private func haUmMes(_ item: (dia: Date, texto: String)) -> some View {
        Button {
            nav.diaDoCalendario = item.dia
            nav.fluxo = .calendario
        } label: {
            HStack(spacing: 12) {
                Selo(icone: "clock.arrow.circlepath", tom: .ambar)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Há um mês · \(item.dia.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "pt_BR"))))")
                        .font(.footnote).foregroundStyle(Color.apagado)
                    Text(item.texto).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                        .lineLimit(2).multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.apagado)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }

    private var cabecaDasAnotacoes: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Suas anotações").font(.headline).foregroundStyle(Color.texto).padding(.leading, 4)
                .accessibilityAddTraits(.isHeader)
            HStack {
                ForEach(Array(loja.dados.diasEscritos().enumerated()), id: \.offset) { _, item in
                    let letra = ["D", "S", "T", "Q", "Q", "S", "S"][Calendar.current.component(.weekday, from: item.dia) - 1]
                    VStack(spacing: 6) {
                        Text(letra).font(.caption).foregroundStyle(Color.apagado)
                        ZStack {
                            Circle().fill(item.escreveu ? Color.suave : Color.linha.opacity(0.5))
                            if item.escreveu {
                                Image(systemName: "pencil").font(.system(size: 12)).foregroundStyle(Color.destaque)
                            }
                        }
                        .frame(width: 28, height: 28)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(item.dia.formatted(.dateTime.weekday(.wide).locale(Locale(identifier: "pt_BR"))))
                    .accessibilityValue(item.escreveu ? "escreveu" : "")
                }
            }
        }
        .padding(.top, 6)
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
            Text("Escreva quando quiser, do seu jeito.").modifier(Apoio())
            Spacer()
            sugestao
            BotaoPrincipal(titulo: "Fazer uma anotação") { novo() }
        }
        .padding(18)
    }

    private func novo() {
        let registro = Registro(data: Date(), tipo: .novo, habito: loja.dados.habitoEmTela)
        nav.fluxo = .registro(registro, novo: true)
    }

    private func linha(_ registro: Registro) -> some View {
        let hora = registro.data.formatted(.dateTime.hour().minute().locale(Locale(identifier: "pt_BR")))
        let texto = registro.pensamento.isEmpty ? (registro.emocao.first ?? "Sem texto") : registro.pensamento
        return HStack(spacing: 12) {
            Selo(icone: "pencil", tom: .neutro)
            VStack(alignment: .leading, spacing: 1) {
                Text(hora).font(.footnote).foregroundStyle(Color.apagado)
                Text(texto).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                    .lineLimit(2).multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 64)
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
            VStack(alignment: .leading, spacing: 6) {
                Text("Seus últimos 7 dias").font(.headline).foregroundStyle(Color.texto).padding(.leading, 4)
                let itens = linhas(semana)
                if !itens.isEmpty {
                    Cartao {
                        ForEach(Array(itens.enumerated()), id: \.offset) { posicao, item in
                            HStack(spacing: 12) {
                                Selo(icone: item.0, tom: item.0 == "checkmark" ? .ambar : .padrao)
                                Text(item.1)
                                Spacer()
                                Text("\(item.2)").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.destaque)
                            }
                            .font(.subheadline)
                            .foregroundStyle(Color.texto)
                            .frame(minHeight: 56)
                            .accessibilityElement(children: .combine)
                            if posicao < itens.count - 1 { Divider().overlay(Color.linha) }
                        }
                    }
                }
                if semana.medidas > 0 {
                    Text("A vontade baixou em \(semana.baixou) de \(semana.medidas)").modifier(Apoio()).padding(.leading, 4)
                }
                ForEach(loja.dados.revisaoSemanal, id: \.self) {
                    Text($0).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto).padding(.leading, 4)
                }
            }
        }
    }

    private func linhas(_ s: Semana) -> [(String, String, Int)] {
        var saida: [(String, String, Int)] = []
        if s.sos > 0 { saida.append(("heart", "SOS usado", s.sos)) }
        if s.ondas > 0 { saida.append(("water.waves", "Vontades vencidas", s.ondas)) }
        if s.diasBons > 0 { saida.append(("checkmark", "Dias com bons hábitos", s.diasBons)) }
        if s.anotacoes > 0 { saida.append(("pencil", "Anotações", s.anotacoes)) }
        return saida
    }
}

struct RegistroView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State var registro: Registro
    let novo: Bool
    @State private var confirmar = false
    @State private var sugestao: String?

    /// Anotação livre (Diário) ou Momento (recaída e vitória: "Como foi?").
    private var livre: Bool { registro.tipo == .novo }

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
                        // Logo depois de recomeçar (o registro nasce na hora do recomeço).
                        if Date().timeIntervalSince(registro.data) < 1800 {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Não precisa esperar amanhã.").font(.headline).foregroundStyle(Color.texto)
                                Text("Recomeçar agora já conta.").font(.subheadline).foregroundStyle(Color.apagado)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.suave, in: RoundedRectangle(cornerRadius: 20))
                        }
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
                    if !livre {
                        Text("Opcional. O que você costuma sentir já vem marcado.")
                            .font(.footnote).foregroundStyle(Color.apagado)
                    }
                    if registro.tipo == .vitoria, let feitas = registro.ajudou, !feitas.isEmpty {
                        Text("O que você fez ajudou?").font(.headline).foregroundStyle(Color.texto)
                        Fichas(opcoes: feitas, marcados: registro.ajudou ?? []) { nome in
                            var atuais = registro.ajudou ?? []
                            if let i = atuais.firstIndex(of: nome) { atuais.remove(at: i) } else { atuais.append(nome) }
                            registro.ajudou = atuais
                        }
                        Text("Toque para tirar o que não ajudou.").modifier(Apoio())
                    }
                    if !livre {
                        grupo("Como você se sentia?", sentimentos, \.emocao)
                        grupo("Onde você estava?", Opcoes.locais, \.onde)
                    }
                    Text(pergunta).font(.headline).foregroundStyle(Color.texto)
                    TextField(exemplo, text: $registro.pensamento, axis: .vertical)
                        .lineLimit(livre ? 6...14 : 3...6)
                        .foregroundStyle(Color.texto)
                        .modifier(Caixa())
                    if registro.tipo == .recaida && !registro.pensamento.isEmpty {
                        Text("O que você responderia a esse pensamento?").font(.headline).foregroundStyle(Color.texto)
                        TextField("Ex.: já senti isso antes e passou", text: Binding(
                            get: { registro.resposta ?? "" },
                            set: { registro.resposta = $0 }), axis: .vertical)
                            .lineLimit(2...5)
                            .foregroundStyle(Color.texto)
                            .modifier(Caixa())
                        Text("Sua resposta aparece no próximo SOS.").modifier(Apoio())
                    }
                    if salva {
                        Button(livre ? "Apagar anotação" : "Apagar este momento") { confirmar = true }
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
                    loja.dados.salvar(registro)
                    loja.avisar(mensagem)
                    nav.aba = livre ? .diario : .inicio
                    nav.fluxo = nil
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .puxarParaFechar(sair)
        .onAppear {
            if let s = nav.sugestao {
                sugestao = s
                nav.sugestao = nil
            }
        }
        .alert(livre ? "Apagar esta anotação?" : "Apagar este momento?", isPresented: $confirmar) {
            Button("Manter", role: .cancel) {}
            Button("Apagar", role: .destructive) {
                loja.dados.apagar(registro)
                loja.avisar(livre ? "Anotação apagada." : "Momento apagado.")
                sair()
            }
        }
    }

    /// Diz onde o que foi salvo vai voltar.
    private var mensagem: String {
        if livre { return "Salvo. Entra no Diário e no calendário." }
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
        case .vitoria, .recaida: "Como foi?"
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
        case .novo: sugestao ?? "Sua anotação"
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
            Cabecalho(titulo: "Padrões") { nav.fluxo = .progresso }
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
