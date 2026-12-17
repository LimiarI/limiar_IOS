import SwiftUI

struct InicioView: View {
    private enum Tela { case inicio, recaida, progresso, sos }

    @EnvironmentObject private var loja: Loja
    @State private var tela = Tela.inicio

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { relogio in
            let agora = relogio.date
            let habito = loja.dados.habitoEmTela
            if let contagem = loja.dados.contagens?[habito] {
                switch tela {
                case .inicio:
                    inicio(habito, contagem, agora)
                case .recaida:
                    RecaidaView(contagem: contagem, agora: agora, fechar: { tela = .inicio }) {
                        loja.dados.contagens?[habito]?.recair(em: Date())
                        tela = .inicio
                    }
                case .sos:
                    SOSView(fechar: { tela = .inicio }, recaida: { tela = .recaida })
                case .progresso:
                    ProgressoView(habito: habito, contagem: contagem, agora: agora) { tela = .inicio }
                }
            }
        }
        .background(Color.fundo.ignoresSafeArea())
    }

    private func inicio(_ habito: String, _ contagem: Contagem, _ agora: Date) -> some View {
        let atual = contagem.atual(em: agora)
        let marco = Marcos.proximo(depoisDe: atual)
        let dias = Int(atual / 86_400)

        return VStack(spacing: 0) {
            HStack {
                Text("Livre há")
                    .font(.title.bold())
                    .foregroundStyle(Color.texto)
                Spacer()
                if loja.dados.habitosAtivos.count > 1 {
                    Menu {
                        ForEach(loja.dados.habitosAtivos, id: \.self) { nome in
                            Button(nome) { loja.dados.habitoAtual = nome }
                        }
                    } label: {
                        Ficha(texto: "\(habito) ▾")
                    }
                    .accessibilityLabel("Trocar hábito: \(habito)")
                } else {
                    Ficha(texto: habito)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            Spacer()

            Button { tela = .progresso } label: {
                ZStack {
                    Circle().stroke(Color.linha, lineWidth: 14)
                    Circle()
                        .trim(from: 0, to: marco.map { atual / $0.segundos } ?? 1)
                        .stroke(Color.destaque, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Text("\(dias)")
                            .font(.system(size: 72, weight: .heavy))
                        Text(dias == 1 ? "dia" : "dias")
                            .font(.subheadline)
                            .foregroundStyle(Color.apagado)
                        Text(Duracao.relogio(atual))
                            .font(.title2.weight(.bold))
                            .monospacedDigit()
                        if let marco {
                            Text(Marcos.falta(para: marco, desde: atual))
                                .font(.caption)
                                .foregroundStyle(Color.apagado)
                        }
                    }
                    .foregroundStyle(Color.texto)
                }
                .frame(width: 260, height: 260)
            }
            .accessibilityHint("Abre o progresso")

            Button { tela = .progresso } label: {
                Ficha(texto: "🏆 recorde \(Duracao.curta(contagem.recorde(em: agora)))")
            }
            .padding(.top, 20)

            Spacer()

            if contagem.podeDesfazer && atual < 3_600 {
                HStack {
                    Text("Nova contagem iniciada")
                    Spacer()
                    Button("Desfazer") { loja.dados.contagens?[habito]?.desfazer() }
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

            Button { tela = .sos } label: {
                Label("Estou com vontade", systemImage: "hand.raised")
                    .font(.title3.bold())
                    .foregroundStyle(Color.sobreSos)
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .background(Color.sos, in: Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)

            Button("Registrar recaída") { tela = .recaida }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.apagado)
                .frame(minHeight: 48)
                .padding(.bottom, 8)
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
    let contagem: Contagem
    let agora: Date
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
            Text("Que bom que você veio contar. Tudo o que você conquistou continua aqui.")
                .font(.subheadline)
                .foregroundStyle(Color.apagado)
                .multilineTextAlignment(.center)
            Cartao {
                Linha(icone: "clock", nome: "Total livre", valor: Duracao.curta(contagem.total(em: agora)))
                Divider().overlay(Color.linha)
                Linha(icone: "trophy", nome: "Recorde", valor: Duracao.curta(contagem.recorde(em: agora)))
            }
            Spacer()
            BotaoPrincipal(titulo: "Recomeçar agora", acao: recomecar)
            Button("Cancelar", action: fechar)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.apagado)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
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
