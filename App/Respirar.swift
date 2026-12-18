import SwiftUI

/// Círculo, contagem e botão de som da respiração. Usado no SOS e na tela Respirar.
struct Respiro: View {
    var aoContar: (() -> Void)?
    @EnvironmentObject private var loja: Loja
    @Environment(\.scenePhase) private var fase
    @StateObject private var som = SomRespiracao()
    @AppStorage("limiar.somDesligado") private var somDesligado = false
    @State private var comeco = Date()

    var body: some View {
        VStack(spacing: 14) {
            TimelineView(.animation) { linha in
                let t = linha.date.timeIntervalSince(comeco)
                let puxando = Respiracao.puxando(em: t)
                let p = t.truncatingRemainder(dividingBy: Respiracao.ciclo)
                let escala = puxando ? 0.6 + 0.4 * suave(p / 4) : 1 - 0.4 * suave((p - 4) / 6)
                VStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color.suave).frame(width: 262, height: 262).scaleEffect(escala)
                        Circle().fill(Color.destaque.opacity(0.25)).frame(width: 178, height: 178).scaleEffect(escala)
                        Text(puxando ? "Puxe o ar" : "Solte")
                            .font(.title2.bold())
                            .foregroundStyle(Color.texto)
                    }
                    .frame(height: 280)
                    Text("respiração \(Respiracao.numero(em: t)) de \(Respiracao.ciclos)")
                        .font(.footnote)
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
                    som.tocar()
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
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            comeco = Date()
            if !somDesligado { som.tocar() }
        }
        // Só conta depois de 3 respirações de verdade na tela.
        .task {
            try? await Task.sleep(for: .seconds(Respiracao.ciclo * 3))
            guard !Task.isCancelled else { return }
            loja.dados.respirar()
            aoContar?()
        }
        .onDisappear { som.parar() }
        .onChange(of: fase) { _, nova in
            if nova == .background { som.parar(suave: false) }
            if nova == .active, !somDesligado, !som.tocando {
                som.tocar()
            }
        }
    }

    private func suave(_ x: Double) -> Double {
        let v = min(1, max(0, x))
        return v * v * (3 - 2 * v)
    }
}

/// Só a respiração, sem os passos do SOS.
struct RespirarView: View {
    @EnvironmentObject private var loja: Loja
    let fechar: () -> Void
    @State private var contou = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Respirar").font(.title2.bold()).foregroundStyle(Color.texto)
                Spacer()
                BotaoIcone(icone: "xmark", nome: "Fechar", acao: fechar)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Siga o círculo. Puxe pelo nariz, solte devagar.").modifier(Apoio())
                    Respiro { contou = true }
                }
                .padding(18)
            }
            BotaoPrincipal(titulo: "Concluir") {
                if contou { loja.avisar("Respiração feita. Fica no seu calendário.") }
                fechar()
            }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .background(Color.fundo.ignoresSafeArea())
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
