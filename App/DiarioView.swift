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
                // Lista nativa: o deslize para apagar é o mesmo dos Planos.
                List {
                    linhaSolta { SemanaView(registros: registros) }
                    linhaSolta { ResumoSemana() }
                    linhaSolta { botaoCalendario }
                    if let padroes = Padroes(registros: loja.dados.registrosDoHabito), padroes.temPico {
                        linhaSolta { cartaoPadrao(padroes) }
                    }
                    ForEach(dias, id: \.dia) { grupo in
                        Text(nome(grupo.dia))
                            .font(.footnote).foregroundStyle(Color.apagado)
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
                BotaoFlutuante(icone: "pencil", nome: "Nova anotação", acao: novo)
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
        let tom: TomSelo = registro.tipo == .recaida ? .recomeco : (registro.tipo == .novo ? .neutro : .padrao)
        return Linha(icone: icone, nome: nome, valor: valor, tom: tom)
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

/// A semana atual, de segunda a domingo, com um ícone para cada tipo de dia.
struct SemanaView: View {
    let registros: [Registro]

    private func icone(_ doDia: [Registro]) -> String? {
        if doDia.contains(where: { $0.tipo == .recaida }) { return "arrow.counterclockwise" }
        if doDia.contains(where: { $0.tipo == .vitoria }) { return "water.waves" }
        if !doDia.isEmpty { return "pencil" }
        return nil
    }

    var body: some View {
        var calendario = Calendar.current
        calendario.firstWeekday = 2
        let inicio = calendario.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return VStack(spacing: 10) {
            HStack {
                ForEach(0..<7, id: \.self) { i in
                    let dia = calendario.date(byAdding: .day, value: i, to: inicio) ?? inicio
                    let doDia = registros.filter { calendario.isDate($0.data, inSameDayAs: dia) }
                    let recaida = doDia.contains { $0.tipo == .recaida }
                    let venceu = doDia.contains { $0.tipo == .vitoria }
                    VStack(spacing: 6) {
                        Text(["S", "T", "Q", "Q", "S", "S", "D"][i]).font(.caption).foregroundStyle(Color.apagado)
                        ZStack {
                            Circle().fill(doDia.isEmpty ? Color.linha.opacity(0.5) : (recaida ? Color.recomecoFundo : (venceu ? Color.suave : Color.linha)))
                            if let nome = icone(doDia) {
                                Image(systemName: nome)
                                    .font(.system(size: 13))
                                    .foregroundStyle(recaida ? Color.recomecoTinta : (venceu ? Color.destaque : Color.apagado))
                            }
                        }
                        .frame(width: 32, height: 32)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            HStack(spacing: 14) {
                legenda("water.waves", "vontade vencida")
                legenda("pencil", "anotação")
                legenda("arrow.counterclockwise", "recaída")
            }
            .font(.footnote)
            .foregroundStyle(Color.apagado)
            .accessibilityElement(children: .combine)
        }
        .modifier(Caixa())
    }

    private func legenda(_ icone: String, _ texto: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icone).font(.system(size: 11))
            Text(texto).lineLimit(1).minimumScaleFactor(0.8)
        }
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
