import SwiftUI

struct InicioView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    /// Meta cujo confete está caindo agora (some sozinho; não depende de tocar em nada).
    @State private var confeteDaMeta: Double?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { relogio in
            let habito = loja.dados.habitoEmTela
            if let contagem = loja.dados.contagens?[habito] {
                inicio(habito, contagem, relogio.date)
                    .overlay {
                        if let seg = confeteDaMeta { Confete().id(seg) }
                    }
                    .onAppear { soltarConfete(loja.dados.metaNova(em: relogio.date)?.segundos) }
                    .onChange(of: loja.dados.metaNova(em: relogio.date)?.segundos) { _, novo in soltarConfete(novo) }
            }
        }
    }

    /// Cai uma vez por meta, na primeira vez que o Início a mostra; some em seguida.
    private func soltarConfete(_ meta: Double?) {
        guard let seg = loja.dados.confetePendente(meta) else { return }
        loja.dados.confeteCaiu(seg)
        confeteDaMeta = seg
        Task {
            try? await Task.sleep(nanoseconds: UInt64((Confete.duracao + 0.3) * 1_000_000_000))
            if confeteDaMeta == seg { confeteDaMeta = nil }
        }
    }

    private func inicio(_ habito: String, _ contagem: Contagem, _ agora: Date) -> some View {
        let atual = contagem.atual(em: agora)

        return VStack(spacing: 0) {
            HStack {
                if loja.dados.habitosAtivos.count > 1 {
                    Menu {
                        ForEach(loja.dados.habitosAtivos, id: \.self) { nome in
                            Button(loja.dados.nome(de: nome)) { loja.dados.habitoAtual = nome }
                        }
                    } label: {
                        Ficha(texto: "\(nomeNaTela(habito)) ▾")
                    }
                    .accessibilityLabel("Trocar hábito: \(nomeNaTela(habito))")
                } else {
                    Ficha(texto: nomeNaTela(habito))
                }
                Spacer()
                Button { nav.fluxo = .ofensiva } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "flame.fill").foregroundStyle(Color.chama)
                        Text("\(loja.dados.ofensiva().dias) \(loja.dados.ofensiva().dias == 1 ? "dia" : "dias")")
                            .foregroundStyle(Color.texto)
                    }
                    .font(.subheadline.weight(.heavy))
                    .padding(.horizontal, 13)
                    .frame(minHeight: 36)
                    .background(Color.cartao, in: Capsule())
                    .overlay(Capsule().stroke(Color.chama.opacity(0.35), lineWidth: 1))
                }
                .accessibilityLabel("Dias seguidos: \(loja.dados.ofensiva().dias)")
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            // Cabendo tudo, o bloco do SOS fica no meio do espaço livre.
            // Em telas menores o miolo rola e o SOS continua à vista.
            ViewThatFits(in: .vertical) {
                VStack(spacing: 0) {
                    miolo(habito, contagem, agora)
                    Spacer(minLength: 12)
                    rodape(contagem, atual, agora)
                    Spacer(minLength: 12)
                }
                VStack(spacing: 0) {
                    ScrollView { miolo(habito, contagem, agora) }
                        .scrollBounceBehavior(.basedOnSize)
                    rodape(contagem, atual, agora)
                        .padding(.vertical, 8)
                }
            }
        }
    }

    private func miolo(_ habito: String, _ contagem: Contagem, _ agora: Date) -> some View {
        let atual = contagem.atual(em: agora)
        let marco = Marcos.proximo(depoisDe: atual)
        let dias = Int(atual / 86_400)

        return VStack(spacing: 0) {
            Button { nav.fluxo = .progresso } label: {
                ZStack {
                    Circle().stroke(Color.linha, lineWidth: 14)
                    Circle()
                        .trim(from: 0, to: marco.map { atual / $0.segundos } ?? 1)
                        .stroke(Color.destaque, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Text(Rotulos.contador)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Color.apagado)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(dias)")
                                .font(.system(size: 60, weight: .heavy))
                            Text(dias == 1 ? "dia" : "dias")
                                .font(.title3.weight(.bold))
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        Text(Duracao.relogio(atual))
                            .font(.title2.weight(.bold))
                            .monospacedDigit()
                        Text(Rotulos.semRecaida)
                            .font(.footnote)
                            .foregroundStyle(Color.apagado)
                    }
                    .foregroundStyle(Color.texto)
                }
                .frame(width: 236, height: 236)
                .overlay { pontaDoAnel(marco.map { atual / $0.segundos } ?? 1) }
            }
            .accessibilityHint("Abre o progresso")

            Spacer(minLength: 10)
            VStack(spacing: 6) {
                if let meta = loja.dados.metaNova(em: agora) {
                    // Troca no mesmo lugar da próxima meta: o Início não muda de altura.
                    Button { loja.dados.celebrar(meta) } label: {
                        Text("🏆 Meta alcançada: \(meta.nome)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color.destaque)
                            .frame(minHeight: 22)
                    }
                    .accessibilityHint("Toque para fechar")
                } else if let marco {
                    Text("Próxima meta: \(marco.nome)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.destaque)
                }
                Button { nav.fluxo = .progresso } label: {
                    Text(contagem.periodos.isEmpty
                         ? "Ver progresso ›"
                         : "Somado: \(Duracao.curta(contagem.total(em: agora))) · Ver progresso ›")
                }
                .modifier(Link2())
            }

            Spacer(minLength: 16)
            HumorView()
                .padding(.horizontal, 18)
                .padding(.bottom, 16)

            if let convite = loja.dados.convitePlano(em: agora) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(convite).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                    HStack(spacing: 18) {
                        Button("Criar plano") { nav.fluxo = .plano(loja.dados.planoDoPadrao, novo: true) }
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color.destaque)
                            .frame(minHeight: 44)
                        Button("Agora não") { loja.dados.dispensarConvite(em: agora) }
                            .modifier(Link2())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            }

        }
        .padding(.top, 16)
    }

    /// Ponto âmbar na ponta do anel: mostra até onde a contagem chegou.
    private func pontaDoAnel(_ fracao: Double) -> some View {
        let f = min(1, max(0, fracao))
        let ang = 2 * Double.pi * f
        return Circle()
            .fill(Color.ambar)
            .overlay(Circle().stroke(Color.cartao, lineWidth: 3))
            .frame(width: 17, height: 17)
            .position(x: 118 + 118 * CGFloat(sin(ang)), y: 118 - 118 * CGFloat(cos(ang)))
            .accessibilityHidden(true)
    }

    private func rodape(_ contagem: Contagem, _ atual: TimeInterval, _ agora: Date) -> some View {
        let desfazivel = contagem.podeDesfazer && atual < 15
        return VStack(spacing: 8) {
            Button { nav.fluxo = .sos } label: {
                Label("SOS: Enfrentando um impulso", systemImage: "lifepreserver")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(Color.sosBotao, in: Capsule())
            }
            .buttonStyle(EncolheAoToque())
            .padding(.horizontal, 32)

            if desfazivel {
                // No lugar do "Registrar recaída", sem empurrar o resto.
                HStack(spacing: 4) {
                    Text("Nova contagem iniciada").font(.subheadline.weight(.semibold))
                    Button("Desfazer") { loja.dados.desfazer() }
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color.destaque)
                        .frame(minHeight: 44)
                        .padding(.horizontal, 6)
                }
                .foregroundStyle(Color.texto)
                .padding(.leading, 16).padding(.trailing, 4)
                .background(Color.cartao, in: Capsule())
                .overlay(Capsule().stroke(Color.destaque.opacity(0.45), lineWidth: 1))
            } else {
            Button { nav.fluxo = .recaida } label: {
                Label("Registrar recaída", systemImage: "arrow.counterclockwise")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.texto)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(Color.suave, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(EncolheAoToque())
            .padding(.horizontal, 32)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: desfazivel)
    }

    private func nomeNaTela(_ habito: String) -> String {
        loja.dados.nomeDiscreto == true ? "Meu foco" : loja.dados.nome(de: habito)
    }

    private func atalho(_ icone: String, _ nome: String, acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            VStack(spacing: 4) {
                Image(systemName: icone)
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(Color.destaque)
                Text(nome).font(.caption.weight(.bold)).foregroundStyle(Color.texto)
            }
            .frame(maxWidth: .infinity, minHeight: 66)
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 18))
        }
    }
}

struct Ficha: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.texto)
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .background(Color.cartao, in: Capsule())
    }
}

struct RecaidaView: View {
    @EnvironmentObject private var loja: Loja
    let contagem: Contagem
    let agora: Date
    var boasDeHoje: [String] = []
    var ondas = 0
    let fechar: () -> Void
    let recomecar: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Spacer()
                Button(action: fechar) {
                    Image(systemName: "xmark")
                        .foregroundStyle(Color.texto)
                        .frame(width: 44, height: 44)
                        .background(Color.cartao, in: Circle())
                }
                .accessibilityLabel("Fechar")
            }
            Spacer()
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color.destaque)
                .frame(width: 96, height: 96)
                .background(Color.suave, in: Circle())
                .accessibilityHidden(true)
            Text("Recomeçar faz parte")
                .font(.title2.bold())
                .foregroundStyle(Color.texto)
            Text("Que bom que você veio contar\(loja.dados.sufixoNome). Tudo o que você conquistou continua aqui.")
                .font(.subheadline)
                .foregroundStyle(Color.apagado)
                .multilineTextAlignment(.center)
            // Com mais de um hábito, fica claro qual contagem vai recomeçar.
            if loja.dados.habitosAtivos.count > 1 {
                VStack(spacing: 8) {
                    Text("Qual contagem vai recomeçar?").font(.headline).foregroundStyle(Color.texto)
                    Fichas(opcoes: loja.dados.habitosAtivos, marcados: [loja.dados.habitoEmTela]) {
                        loja.dados.habitoAtual = $0
                    }
                }
            }
            Cartao {
                Linha(icone: "clock", nome: "Total livre", valor: Duracao.curta(contagem.total(em: agora)))
                Divider().overlay(Color.linha)
                Linha(icone: "trophy", nome: "Recorde", valor: Duracao.curta(contagem.recorde(em: agora)))
                Divider().overlay(Color.linha)
                Linha(icone: "water.waves", nome: "Vontades vencidas", valor: "\(ondas)")
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Seus bons hábitos de hoje").font(.headline).foregroundStyle(Color.texto)
                Text(boasDeHoje.isEmpty ? "Nenhum marcado hoje." : boasDeHoje.joined(separator: " · "))
                    .modifier(Apoio())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Color.quente, in: RoundedRectangle(cornerRadius: 20))
            Spacer()
            BotaoPrincipal(titulo: "Recomeçar agora", acao: recomecar)
            Button("Cancelar", action: fechar)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.apagado)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .puxarParaFechar(fechar)
    }
}

struct Cartao<Conteudo: View>: View {
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        VStack(spacing: 0) { conteudo }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .fundoCartao(20)
    }
}

struct Linha: View {
    let icone: String
    let nome: String
    let valor: String
    var tom: TomSelo = .padrao

    var body: some View {
        HStack(spacing: 12) {
            Selo(icone: icone, tom: tom)
            Text(nome)
            Spacer()
            Text(valor).foregroundStyle(Color.apagado)
        }
        .font(.subheadline)
        .foregroundStyle(Color.texto)
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }
}
