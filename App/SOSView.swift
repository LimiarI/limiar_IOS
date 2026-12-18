import SwiftUI

struct SOSView: View {
    private enum Passo { case respirar, surfar, lembrar, escolher, mais5, vitoria, ajuda }

    let fechar: () -> Void
    let recaida: () -> Void
    let anotar: (UUID?) -> Void

    @EnvironmentObject private var loja: Loja
    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var passo = Passo.respirar
    @State private var antes: Int?
    @State private var depois: Int?
    @State private var comeco = Date()
    @State private var iniciado = false
    @State private var onda: UUID?
    @State private var origemAjuda = Passo.mais5
    @State private var feito = false
    @State private var fim5 = Date()
    @State private var acoes: Set<String> = []
    @State private var acoesAgora: [String] = []

    private let recados = ["Ótimo. Fique mais um instante com essa calma.",
                           "Está baixando. Continue só observando.",
                           "Onde você sente? Peito, barriga, mãos?",
                           "Está no alto. O pico passa, respire fundo.",
                           "Está difícil mesmo. Um minuto de cada vez."]

    var body: some View {
        ZStack {
            Group {
                switch passo {
                case .respirar: respirar
                case .surfar: surfar
                case .lembrar: lembrar
                case .escolher: escolher
                case .mais5: maisCinco
                case .vitoria: vitoria
                case .ajuda: ajuda
                }
            }
            .id(passo)
            .transition(reduzir ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
        }
        .animation(.easeInOut(duration: 0.3), value: passo)
        .clipped()
        .voltarComGesto(passoAnterior.map { anterior in { passo = anterior } })
        .background(Color.fundo.ignoresSafeArea())
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            guard !iniciado else { return }
            iniciado = true
            comeco = Date()
            loja.dados.abrirSOS()
            let hoje = Dia.chave(Date())
            feito = loja.dados.planoFeito?.contains(hoje) == true
            acoes = Set(loja.dados.alivioUsado?[hoje] ?? [])
        }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: passo) { _, novo in
            // Depois de 1 minuto no SOS, "Estou melhor" já vale. Antes disso, a pessoa confirma.
            guard novo == .vitoria, Date().timeIntervalSince(comeco) >= RegraDaOnda.tempoMinimo else { return }
            registrar()
        }
    }

    private func registrar() {
        guard onda == nil else { return }
        onda = loja.dados.registrarOnda(em: Date(), antes: antes, depois: depois, ajudou: acoesAgora).id
    }

    private var passoAnterior: Passo? {
        switch passo {
        case .respirar, .vitoria: nil
        case .surfar: .respirar
        case .lembrar: .surfar
        case .escolher: .lembrar
        case .mais5: .escolher
        case .ajuda: origemAjuda
        }
    }

    // MARK: passos

    private var respirar: some View {
        moldura(1, "Respire comigo\(loja.dados.sufixoNome)", proximo: ("Já respirei", .surfar)) {
            Text("Siga o círculo. Soltar o ar devagar ajuda o corpo a desacelerar.").modifier(Apoio())
            Respiro()
            if let linha = loja.dados.contexto().linhaCurta() {
                Text(linha).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
            }
        }
    }

    private var surfar: some View {
        moldura(2, "Só observe", proximo: ("Próximo", .lembrar)) {
            Text("Isso sobe, chega a um pico e tende a baixar. Observe, sem agir.").modifier(Apoio())
            TimelineView(.animation) { linha in
                let t = linha.date.timeIntervalSinceReferenceDate
                ZStack(alignment: .top) {
                    Mar().fill(Color.destaque.opacity(0.22))
                    Mar(fechado: false).stroke(Color.destaque, lineWidth: 4)
                    Circle().fill(Color.sos).frame(width: 28, height: 28)
                        .offset(y: 4 + CGFloat(sin(t * 1.6)) * 8)
                }
                .frame(height: 110)
            }
            .padding(.horizontal, -18)
            .accessibilityHidden(true)
            Text("Quão forte está agora?").font(.headline).foregroundStyle(Color.texto)
            Intensidade(marcado: antes) { antes = $0 }
            if let antes {
                Text(recados[antes])
                    .font(.headline)
                    .foregroundStyle(Color.texto)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
            }
            apoio((antes ?? 0) >= 3)
        }
    }

    @ViewBuilder private func apoio(_ mostrar: Bool) -> some View {
        if mostrar {
            Button("Falar com alguém") {
                origemAjuda = passo
                passo = .ajuda
            }
            .modifier(Link2())
            .frame(maxWidth: .infinity)
        }
    }

    private var lembrar: some View {
        moldura(3, "Por que você quer mudar", proximo: ("Próximo", .escolher)) {
            let motivos = loja.dados.motivosDaPessoa.prefix(3)
            if !motivos.isEmpty {
                Cartao {
                    ForEach(motivos) { motivo in
                        HStack(spacing: 12) {
                            Selo(icone: motivo.icone)
                            Text(motivo.nome).font(.headline).foregroundStyle(Color.texto)
                            Spacer()
                        }
                        .padding(.vertical, 11)
                    }
                }
            }
            let linhas = loja.dados.contexto().linhasSOS()
            if !linhas.isEmpty {
                destaque("Pelo seu histórico", linhas.joined(separator: "\n"))
            }
            if let resposta = loja.dados.pensamentoRespondido {
                destaque("Se vier o pensamento “\(resposta.pensamento)”", "Você responde: “\(resposta.resposta)”")
            }
            if let frase = loja.dados.jaFuncionou.frase {
                destaque("Você anotou numa vontade vencida", "“\(frase)”")
            }
            let planos = loja.dados.planosAtivos.prefix(3)
            if !planos.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(planos.count == 1 ? "Seu plano" : "Seus planos").font(.footnote).foregroundStyle(Color.apagado)
                    ForEach(Array(planos)) { plano in
                        Text("Quando \(plano.se), vou \(plano.entao).")
                            .font(.headline)
                            .foregroundStyle(Color.texto)
                    }
                    Button(feito ? "✓ Feito" : "Marcar como feito") {
                        feito.toggle()
                        loja.dados.marcarPlanoFeito(feito)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(feito ? Color.sobreDestaque : Color.texto)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(feito ? Color.destaque : Color.cartao, in: Capsule())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color.suave, in: RoundedRectangle(cornerRadius: 20))
            }
        }
    }

    private func destaque(_ titulo: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo).font(.footnote).foregroundStyle(Color.apagado)
            Text(texto).font(.headline).foregroundStyle(Color.texto)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
    }

    private var escolher: some View {
        VStack(spacing: 0) {
            topo(4)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Como você está agora?").modifier(Titulo())
                    escolha("leaf", "Estou melhor", "A vontade baixou", fundo: .suave) { passo = .vitoria }
                    escolha("water.waves", "Ainda está forte", "Quero mais 5 minutos", fundo: .cartao) {
                        fim5 = Date().addingTimeInterval(300)
                        passo = .mais5
                    }
                    escolha("arrow.counterclockwise", "Tive uma recaída", "Recomeçar a contagem", fundo: .cartao, acao: recaida)
                }
                .padding(18)
            }
        }
    }

    private var maisCinco: some View {
        VStack(spacing: 0) {
            topo(4)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Mais 5 minutos").modifier(Titulo())
                    TimelineView(.periodic(from: .now, by: 1)) { linha in
                        let resta = max(0, Int(fim5.timeIntervalSince(linha.date).rounded(.up)))
                        ZStack {
                            Circle().stroke(Color.linha, lineWidth: 10)
                            Circle()
                                .trim(from: 0, to: 1 - CGFloat(resta) / 300)
                                .stroke(Color.ambar, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text(String(format: "%02d:%02d", resta / 60, resta % 60))
                                .font(.largeTitle.weight(.heavy))
                                .monospacedDigit()
                                .foregroundStyle(Color.texto)
                        }
                        .frame(width: 150, height: 150)
                        .frame(maxWidth: .infinity)
                    }
                    Text("Escolha uma coisa. Estas costumam ajudar você.").modifier(Apoio())
                    Blocos(opcoes: loja.dados.acoesDeAlivio, marcados: Array(acoes)) { nome in
                        if acoes.insert(nome).inserted {
                            acoesAgora.append(nome)
                        } else {
                            acoes.remove(nome)
                            acoesAgora.removeAll { $0 == nome }
                        }
                        loja.dados.alternarAlivioUsado(nome)
                    }
                }
                .padding(18)
            }
            VStack(spacing: 4) {
                HStack(spacing: 10) {
                    secundario("Observar de novo") { passo = .surfar }
                    BotaoPrincipal(titulo: "Estou melhor") { passo = .vitoria }
                }
                Button("Falar com alguém") {
                    origemAjuda = .mais5
                    passo = .ajuda
                }
                .modifier(Link2())
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
    }

    @ViewBuilder private var vitoria: some View {
        if onda == nil {
            VStack(spacing: 16) {
                Spacer()
                Text("Já passou?").modifier(Titulo())
                Text("Você decide se conta como vontade vencida.")
                    .modifier(Apoio())
                    .multilineTextAlignment(.center)
                Spacer()
                BotaoPrincipal(titulo: "Sim, passou") { registrar() }
                secundario("Ainda não") { passo = .escolher }
                Button("Voltar ao início", action: fechar).modifier(Link2())
            }
            .padding(18)
        } else {
            VStack(spacing: 16) {
                Spacer()
                Text("🏆").font(.system(size: 64)).accessibilityHidden(true).surge(0)
                Text(loja.dados.saudacao.map { "Você venceu, \($0)" } ?? "Você venceu a vontade").modifier(Titulo()).surge(0)
                Text("Você sentiu e não agiu.").modifier(Apoio()).surge(1)
                if let onda {
                    Text("E agora, como ficou?").font(.headline).foregroundStyle(Color.texto).surge(2)
                    Intensidade(marcado: depois) {
                        depois = $0
                        loja.dados.medirDepois($0, em: onda)
                    }
                    .surge(2)
                }
                if let antes, let depois {
                    Text("Intensidade: \(Intensidade.nomes[antes]) → \(Intensidade.nomes[depois])")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.texto)
                }
                VStack(spacing: 2) {
                    Text("Vontades vencidas").font(.footnote).foregroundStyle(Color.apagado)
                    Text("\(loja.dados.ondas?.count ?? 0)")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(Color.texto)
                }
                .frame(minWidth: 200)
                .padding(14)
                .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
                .surge(3)
                Spacer()
                BotaoPrincipal(titulo: "Anotar o que ajudou") { anotar(onda) }.surge(4)
                Button("Voltar ao início", action: fechar).modifier(Link2()).surge(4)
            }
            .padding(18)
            .overlay { Confete() }
        }
    }

    private var ajuda: some View {
        VStack(spacing: 0) {
            AjudaView { passo = origemAjuda }
        }
    }

    // MARK: peças

    private func suave(_ x: Double) -> Double {
        let v = min(1, max(0, x))
        return v * v * (3 - 2 * v)
    }

    private func topo(_ n: Int) -> some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                ForEach(1...4, id: \.self) { i in
                    Capsule().fill(i <= n ? Color.destaque : Color.linha).frame(height: 5)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Passo \(n) de 4")
            BotaoIcone(icone: "xmark", nome: "Fechar", acao: fechar)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private func moldura<C: View>(_ n: Int, _ titulo: String, proximo: (String, Passo),
                                  @ViewBuilder conteudo: () -> C) -> some View {
        VStack(spacing: 0) {
            topo(n)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(titulo).modifier(Titulo())
                    conteudo()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }
            VStack(spacing: 4) {
                HStack(spacing: 10) {
                    secundario("Estou melhor") { passo = .vitoria }
                    BotaoPrincipal(titulo: proximo.0) { passo = proximo.1 }
                }
                Button("Registrar recaída", action: recaida).modifier(Link2())
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
    }

    private func secundario(_ titulo: String, acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Color.suave, in: Capsule())
        }
    }

    private func escolha(_ icone: String, _ titulo: String, _ texto: String, fundo: Color,
                         acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 14) {
                Image(systemName: icone)
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(Color.destaque)
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titulo).font(.headline).foregroundStyle(Color.texto)
                    Text(texto).font(.footnote).foregroundStyle(Color.apagado)
                }
                Spacer()
            }
            .padding(14)
            .frame(minHeight: 80)
            .background(fundo, in: RoundedRectangle(cornerRadius: 20))
        }
    }
}

struct AjudaView: View {
    @EnvironmentObject private var loja: Loja
    let voltar: () -> Void
    /// Só quando a tela abre pelo Início: primeiro um minuto para respirar.
    var respirar: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Falar com alguém", voltar: voltar)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Conversar com alguém pode ajudar.").modifier(Apoio())
                    if let respirar {
                        Button(action: respirar) {
                            Label("Respirar 1 minuto antes", systemImage: "wind")
                                .font(.headline)
                                .foregroundStyle(Color.texto)
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background(Color.suave, in: Capsule())
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CVV · 188").font(.headline).foregroundStyle(Color.texto)
                        Text("Conversa gratuita, 24 horas.").modifier(Apoio())
                        Link(destination: URL(string: "tel:188")!) {
                            Text("Ligar 188")
                                .font(.headline)
                                .foregroundStyle(Color.texto)
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background(Color.suave, in: Capsule())
                        }
                    }
                    .modifier(Caixa())
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sua pessoa de confiança").font(.headline).foregroundStyle(Color.texto)
                        CampoProprio(exemplo: "Nome", campo: \.contatoNome)
                        CampoProprio(exemplo: "Telefone com DDD", campo: \.contatoFone)
                            .keyboardType(.phonePad)
                        if let fone = URL(string: "tel:\((loja.dados.contatoFone ?? "").filter { $0.isNumber || $0 == "+" })"),
                           (loja.dados.contatoFone ?? "").filter(\.isNumber).count >= 8 {
                            Link(destination: fone) {
                                Text("Ligar para \(loja.dados.contatoNome.flatMap { $0.isEmpty ? nil : $0 } ?? "essa pessoa")")
                                    .font(.headline)
                                    .foregroundStyle(Color.texto)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .background(Color.suave, in: Capsule())
                            }
                        }
                    }
                    .modifier(Caixa())
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Um profissional").font(.headline).foregroundStyle(Color.texto)
                        Text("Psicólogos ajudam a entender o que há por trás do hábito.").modifier(Apoio())
                    }
                    .modifier(Caixa())
                }
                .padding(18)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Color.fundo.ignoresSafeArea())
    }
}
