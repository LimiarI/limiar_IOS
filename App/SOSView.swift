import SwiftUI

struct SOSView: View {
    private enum Passo { case respirar, surfar, lembrar, escolher, mais5, vitoria, ajuda }

    let fechar: () -> Void
    let recaida: () -> Void
    let anotar: () -> Void

    @EnvironmentObject private var loja: Loja
    @Environment(\.scenePhase) private var fase
    @StateObject private var som = SomRespiracao()
    @AppStorage("limiar.somDesligado") private var somDesligado = false
    @State private var passo = Passo.respirar
    @State private var comeco = Date()
    @State private var nivel = 2
    @State private var feito = false
    @State private var fim5 = Date()
    @State private var acoes: Set<String> = []

    private let recados = ["Ótimo. Fique mais um instante com essa calma.",
                           "Está baixando. Continue só observando.",
                           "Onde você sente? Peito, barriga, mãos?",
                           "Está no alto. O pico passa, respire fundo.",
                           "Está difícil mesmo. Um minuto de cada vez."]
    private let niveis = ["Calma", "Leve", "Média", "Forte", "Demais"]

    var body: some View {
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
        .voltarComGesto(passoAnterior.map { anterior in { passo = anterior } })
        .background(Color.fundo.ignoresSafeArea())
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            comeco = Date()
            loja.dados.respirar()
            if !somDesligado { som.tocar(desde: 0) }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            som.parar()
        }
        .onChange(of: fase) { _, nova in
            if nova == .background { som.parar() }
            if nova == .active, passo == .respirar, !somDesligado, !som.tocando {
                som.tocar(desde: Date().timeIntervalSince(comeco))
            }
        }
        .onChange(of: passo) { _, novo in
            if novo != .respirar {
                som.parar()
            } else {
                comeco = Date()
                if !somDesligado { som.tocar(desde: 0) }
            }
            if novo == .vitoria { loja.dados.registrarOnda(em: Date()) }
        }
    }

    private var passoAnterior: Passo? {
        switch passo {
        case .respirar, .vitoria: nil
        case .surfar: .respirar
        case .lembrar: .surfar
        case .escolher: .lembrar
        case .mais5: .escolher
        case .ajuda: .mais5
        }
    }

    // MARK: passos

    private var respirar: some View {
        moldura(1, "Respire comigo", proximo: ("Já respirei", .surfar)) {
            Text("Siga o círculo. Puxe pelo nariz, solte devagar.").modifier(Apoio())
            TimelineView(.animation) { linha in
                let t = linha.date.timeIntervalSince(comeco)
                let puxando = Respiracao.puxando(em: t)
                let p = t.truncatingRemainder(dividingBy: Respiracao.ciclo)
                let escala = puxando ? 0.6 + 0.4 * suave(p / 4) : 1 - 0.4 * suave((p - 4) / 6)
                VStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color.suave).frame(width: 230, height: 230).scaleEffect(escala)
                        Circle().fill(Color.destaque.opacity(0.25)).frame(width: 160, height: 160).scaleEffect(escala)
                        Text(puxando ? "Puxe o ar" : "Solte")
                            .font(.title2.bold())
                            .foregroundStyle(Color.texto)
                    }
                    .frame(height: 250)
                    Text("respiração \(Respiracao.numero(em: t)) de \(Respiracao.ciclos)")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Color.apagado)
                }
                .frame(maxWidth: .infinity)
            }
            Button {
                if som.tocando {
                    som.parar()
                    somDesligado = true
                } else {
                    somDesligado = false
                    som.tocar(desde: Date().timeIntervalSince(comeco))
                }
            } label: {
                Label(som.tocando ? "Som ligado" : "Ligar som",
                      systemImage: som.tocando ? "speaker.wave.2" : "speaker.slash")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.texto)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 44)
                    .background(Color.cartao, in: Capsule())
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var surfar: some View {
        moldura(2, "Surfe a onda", proximo: ("Próximo", .lembrar)) {
            Text("A vontade sobe, chega ao pico e tende a baixar. Só acompanhe.").modifier(Apoio())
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
            Text("Como está a vontade?").font(.headline).foregroundStyle(Color.texto)
            HStack {
                ForEach(0..<5, id: \.self) { i in
                    Button { nivel = i } label: {
                        VStack(spacing: 4) {
                            Rosto(nivel: i)
                                .stroke(Color.destaque, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                                .frame(width: 30, height: 30)
                            Text(niveis[i]).font(.caption2).foregroundStyle(Color.texto)
                        }
                        .frame(maxWidth: .infinity, minHeight: 58)
                        .background(nivel == i ? Color.suave : .clear, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .accessibilityAddTraits(nivel == i ? .isSelected : [])
                }
            }
            Text(recados[nivel])
                .font(.headline)
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
        }
    }

    private var lembrar: some View {
        moldura(3, "Lembre por quê", proximo: ("Próximo", .escolher)) {
            let motivos = Opcoes.motivos.filter { loja.dados.motivos.contains($0.nome) }.prefix(3)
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
            if loja.dados.planoDoSOS != nil {
                VStack(alignment: .leading, spacing: 10) {
                Text("Seu plano").font(.caption).foregroundStyle(Color.apagado)
                Text("Quando \(loja.dados.se), vou \(loja.dados.entao).")
                    .font(.title3.bold())
                    .foregroundStyle(Color.texto)
                Button(feito ? "✓ Feito" : "Marcar como feito") { feito.toggle() }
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

    private var escolher: some View {
        VStack(spacing: 0) {
            topo(4)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Como você está agora?").modifier(Titulo())
                    Text("Qualquer resposta vale.").modifier(Apoio())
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
                        if !acoes.insert(nome).inserted { acoes.remove(nome) }
                    }
                }
                .padding(18)
            }
            VStack(spacing: 4) {
                HStack(spacing: 10) {
                    secundario("Voltar à onda") { passo = .surfar }
                    BotaoPrincipal(titulo: "Estou melhor") { passo = .vitoria }
                }
                Button("Falar com alguém") { passo = .ajuda }
                    .modifier(Link2())
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
    }

    private var vitoria: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("🏆").font(.system(size: 64)).accessibilityHidden(true)
            Text("Você atravessou!").modifier(Titulo())
            Text("A vontade veio, e quem escolheu foi você.").modifier(Apoio())
            VStack(spacing: 2) {
                Text("Ondas atravessadas").font(.caption).foregroundStyle(Color.apagado)
                Text("\(loja.dados.ondas?.count ?? 0)")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Color.texto)
            }
            .frame(minWidth: 200)
            .padding(14)
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
            Spacer()
            BotaoPrincipal(titulo: "Anotar o que ajudou", acao: anotar)
            Button("Voltar ao início", action: fechar).modifier(Link2())
        }
        .padding(18)
        .overlay { Confete() }
    }

    private var ajuda: some View {
        VStack(spacing: 0) {
            AjudaView { passo = .mais5 }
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
                    Text(texto).font(.caption).foregroundStyle(Color.apagado)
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
    let voltar: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Falar com alguém", voltar: voltar)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Uma conversa curta já muda o momento.").modifier(Apoio())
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
                        Text("Um profissional").font(.headline).foregroundStyle(Color.texto)
                        Text("Psicólogos ajudam a entender o que há por trás do hábito.").modifier(Apoio())
                    }
                    .modifier(Caixa())
                }
                .padding(18)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
    }
}
