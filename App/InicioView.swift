import SwiftUI

struct InicioView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { relogio in
            let habito = loja.dados.habitoEmTela
            if let contagem = loja.dados.contagens?[habito] {
                inicio(habito, contagem, relogio.date)
                    .overlay {
                        if let marco = loja.dados.metaNova(em: relogio.date) {
                            Confete().id(marco.segundos)
                        }
                    }
            }
        }
    }

    private func inicio(_ habito: String, _ contagem: Contagem, _ agora: Date) -> some View {
        let atual = contagem.atual(em: agora)

        return VStack(spacing: 0) {
            HStack {
                Text("Livre há")
                    .font(.title.bold())
                    .foregroundStyle(Color.texto)
                Spacer()
                Button { nav.fluxo = .ofensiva } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "flame.fill").foregroundStyle(Color.ambar)
                        Text("\(loja.dados.ofensiva().dias) \(loja.dados.ofensiva().dias == 1 ? "dia" : "dias")")
                            .foregroundStyle(Color.texto)
                    }
                    .font(.subheadline.weight(.heavy))
                    .padding(.horizontal, 13)
                    .frame(minHeight: 36)
                    .background(Color.cartao, in: Capsule())
                    .overlay(Capsule().stroke(Color.ambar.opacity(0.35), lineWidth: 1))
                }
                .accessibilityLabel("Dias seguidos: \(loja.dados.ofensiva().dias)")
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
            if let meta = loja.dados.metaNova(em: agora) {
                HStack(spacing: 8) {
                    Text("🏆").accessibilityHidden(true)
                    Text("Meta alcançada: \(meta.nome)").fontWeight(.bold).lineLimit(1).minimumScaleFactor(0.8)
                    Spacer(minLength: 4)
                    Button("Ok") { loja.dados.celebrar(meta) }
                        .fontWeight(.bold)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .font(.subheadline)
                .foregroundStyle(Color.texto)
                .padding(.horizontal, 14)
                .background(Color.quente, in: Capsule())
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
            }
            Button { nav.fluxo = .progresso } label: {
                ZStack {
                    Circle().stroke(Color.linha, lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: marco.map { atual / $0.segundos } ?? 1)
                        .stroke(Color.destaque, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Text("\(dias)")
                            .font(.system(size: 56, weight: .heavy))
                        Text(dias == 1 ? "dia" : "dias")
                            .font(.subheadline)
                            .foregroundStyle(Color.apagado)
                        Text(Duracao.relogio(atual))
                            .font(.title2.weight(.bold))
                            .monospacedDigit()
                        if let marco {
                            Text("próxima meta: \(marco.nome)")
                                .font(.caption)
                                .foregroundStyle(Color.apagado)
                        }
                    }
                    .foregroundStyle(Color.texto)
                }
                .frame(width: 200, height: 200)
            }
            .accessibilityHint("Abre o progresso")

            Button { nav.fluxo = .progresso } label: {
                Text(contagem.periodos.isEmpty
                     ? "Ver progresso ›"
                     : "Somado: \(Duracao.curta(contagem.total(em: agora))) · Ver progresso ›")
            }
            .modifier(Link2())
            .padding(.top, 4)

            HumorView()
                .padding(.horizontal, 18)
                .padding(.top, 20)
                .padding(.bottom, 14)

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

            HStack(spacing: 10) {
                atalho("wind", "Respirar") { nav.fluxo = .respirar }
                atalho("heart", "Motivos") { nav.fluxo = .meusMotivos }
                atalho("pencil", "Anotar") {
                    let registro = Registro(data: Date(), tipo: .novo, habito: habito)
                    nav.fluxo = .registro(registro, novo: true)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .padding(.top, 20)
    }

    private func rodape(_ contagem: Contagem, _ atual: TimeInterval, _ agora: Date) -> some View {
        VStack(spacing: 10) {
            if contagem.podeDesfazer && atual < 3_600 {
                HStack {
                    Text("Nova contagem iniciada")
                    Spacer()
                    Button("Desfazer") {
                        loja.dados.desfazer()
                        loja.avisar("Recaída desfeita. Sua contagem voltou.")
                    }
                        .fontWeight(.bold)
                        .underline()
                        .frame(minHeight: 44)
                }
                .font(.subheadline)
                .foregroundStyle(Color.texto)
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
                .background(Color.suave, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 18)
            }

            Button { nav.fluxo = .sos } label: {
                Label("SOS: Enfrentando um Impulso", systemImage: "hand.raised")
                    .font(.title3.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(Color.sobreSos)
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .background(Color.sos, in: Capsule())
            }
            .padding(.horizontal, 24)

            Button { nav.fluxo = .recaida } label: {
                Label("Registrar recaída", systemImage: "arrow.counterclockwise")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.apagado)
                    .padding(.horizontal, 20)
                    .frame(minHeight: 44)
                    .overlay(Capsule().stroke(Color.apagado.opacity(0.45), lineWidth: 1))
                    .contentShape(Capsule())
            }
        }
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
            Text("Registrar é importante. O que você já conquistou continua contando.")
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
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct Linha: View {
    let icone: String
    let nome: String
    let valor: String

    var body: some View {
        HStack(spacing: 12) {
            Selo(icone: icone)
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
