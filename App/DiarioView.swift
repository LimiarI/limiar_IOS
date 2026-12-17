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
                BotaoIcone(icone: "plus", nome: "Novo registro", acao: novo)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            if registros.isEmpty {
                vazio
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        SemanaView(registros: registros)
                        botaoCalendario
                        if let padroes = Padroes(registros: registros) {
                            cartaoPadrao(padroes)
                        }
                        ForEach(dias, id: \.dia) { grupo in
                            Text(nome(grupo.dia)).font(.caption).foregroundStyle(Color.apagado)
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
        .alert("Apagar este registro?", isPresented: Binding(
            get: { paraApagar != nil }, set: { if !$0 { paraApagar = nil } })) {
            Button("Manter", role: .cancel) {}
            Button("Apagar", role: .destructive) {
                if let registro = paraApagar { loja.dados.apagar(registro) }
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
            Text("Com 3 registros, seus padrões aparecem.").modifier(Apoio())
            if !contado.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pelo que você contou").font(.caption).foregroundStyle(Color.apagado)
                    Text(contado).font(.headline).foregroundStyle(Color.texto)
                }
                .modifier(Caixa())
            }
            Spacer()
            botaoCalendario
            BotaoPrincipal(titulo: "Fazer um registro", acao: novo)
        }
        .padding(18)
    }

    /// Horário e gatilho ditos no guia.
    private var contado: String {
        [loja.dados.horarios.first, loja.dados.gatilhos.first].compactMap { $0 }.joined(separator: " · ")
    }

    private func novo() {
        let registro = Registro(data: Date(), tipo: .novo, habito: loja.dados.habitoEmTela)
        nav.fluxo = .registro(loja.dados.preenchido(registro), novo: true)
    }

    private func cartaoPadrao(_ padroes: Padroes) -> some View {
        Button { nav.fluxo = .padroes } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text("Um padrão apareceu").font(.headline).foregroundStyle(Color.texto)
                Text("Mais registros por volta das \(Padroes.faixas[padroes.pico])\(padroes.emocoes.first.map { ", com \($0.nome.lowercased())" } ?? ""). Ver →")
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
        case .vitoria: ("water.waves", "Atravessou")
        case .recaida: ("arrow.counterclockwise", "Recomeçou")
        case .novo: ("pencil", "Anotou")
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
                    Text(["S", "T", "Q", "Q", "S", "S", "D"][i]).font(.caption2).foregroundStyle(Color.apagado)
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
                    Text("Se quiser anotar. Já marquei o que você costuma sentir; mude se precisar.")
                        .font(.caption).foregroundStyle(Color.apagado)
                    grupo("Como você estava?", sentimentos, \.emocao)
                    grupo("Onde?", ["Casa", "Trabalho", "Rua", "Cama", "Banheiro"], \.onde)
                    Text(pergunta).font(.headline).foregroundStyle(Color.texto)
                    TextField(exemplo, text: $registro.pensamento, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundStyle(Color.texto)
                        .modifier(Caixa())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }

            HStack(spacing: 10) {
                Button(action: sair) {
                    Text("Pular")
                        .font(.headline)
                        .foregroundStyle(Color.texto)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(Color.suave, in: Capsule())
                }
                BotaoPrincipal(titulo: "Salvar") {
                    loja.dados.salvar(registro)
                    nav.aba = .diario
                    nav.fluxo = nil
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .puxarParaFechar(sair)
    }

    private var titulo: String {
        switch registro.tipo {
        case .vitoria: "Anotar este momento"
        case .recaida: "O que aconteceu?"
        case .novo: novo ? "Novo registro" : "Registro"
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
        case .novo: "Quer escrever algo?"
        }
    }

    private var exemplo: String {
        registro.tipo == .vitoria ? "Ex.: saí para caminhar" : "Ex.: só hoje não tem problema"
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
            if let padroes = Padroes(registros: loja.dados.registros ?? []) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Horário dos registros").font(.caption).foregroundStyle(Color.apagado)
                            barras(padroes)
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
                        let ondas = loja.dados.ondas?.count ?? 0
                        if ondas > 0 {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Pensou \"eu nunca consigo\"?").font(.caption).foregroundStyle(Color.apagado)
                                Text(ondas == 1 ? "Os fatos: 1 onda atravessada." : "Os fatos: \(ondas) ondas atravessadas.")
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
                    nav.fluxo = .plano(Plano(se: "", entao: ""), novo: true)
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
                    Text(Padroes.faixas[i]).font(.caption2).foregroundStyle(Color.apagado)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(Padroes.faixas[i]): \(vezes(n))")
            }
        }
    }
}
