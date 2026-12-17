import SwiftUI

/// Círculo, contagem e botão de som da respiração. Usado no SOS e na tela Respirar.
struct Respiro: View {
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
                        Circle().fill(Color.suave).frame(width: 230, height: 230).scaleEffect(escala)
                        Circle().fill(Color.destaque.opacity(0.25)).frame(width: 160, height: 160).scaleEffect(escala)
                        Text(puxando ? "Puxe o ar" : "Solte")
                            .font(.title2.bold())
                            .foregroundStyle(Color.texto)
                    }
                    .frame(height: 250)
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
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            comeco = Date()
            if !somDesligado { som.tocar(desde: 0) }
        }
        // Só conta depois de 3 respirações de verdade na tela.
        .task {
            try? await Task.sleep(for: .seconds(Respiracao.ciclo * 3))
            guard !Task.isCancelled else { return }
            loja.dados.respirar()
            loja.avisar("Respiração feita. Fica no seu calendário.")
        }
        .onDisappear { som.parar() }
        .onChange(of: fase) { _, nova in
            if nova == .background { som.parar() }
            if nova == .active, !somDesligado, !som.tocando {
                som.tocar(desde: Date().timeIntervalSince(comeco))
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
    let fechar: () -> Void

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
                    Respiro()
                }
                .padding(18)
            }
            BotaoPrincipal(titulo: "Concluir", acao: fechar)
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .background(Color.fundo.ignoresSafeArea())
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }
}
