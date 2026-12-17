import SwiftUI

struct RaizView: View {
    private enum Passo { case boasVindas, habitos, motivos, momentos }

    @EnvironmentObject private var loja: Loja
    @Environment(\.scenePhase) private var fase
    @State private var passo = Passo.boasVindas
    @State private var trancado = false
    @State private var iniciado = false

    var body: some View {
        ZStack {
            tela
            if trancado {
                BloqueioView(entrar: destrancar)
            }
        }
        .onChange(of: loja.dados.guiaConcluido) { _, concluido in
            if !concluido { passo = .boasVindas }
        }
        .onAppear {
            Luz.aplicar(loja.dados.luz)
            guard !iniciado else { return }
            iniciado = true
            if loja.dados.faceID {
                trancado = true
                destrancar()
            }
        }
        .onChange(of: fase) { _, nova in
            if nova == .background && loja.dados.faceID { trancado = true }
            if nova != .inactive { Avisos.reagendar(loja.dados) }
        }
    }

    @ViewBuilder private var tela: some View {
        if loja.dados.contagens != nil {
            PrincipalView()
        } else if loja.dados.guiaConcluido {
            TudoProntoView()
        } else {
            switch passo {
            case .boasVindas:
                BoasVindasView { passo = .habitos }
            case .habitos:
                PassoGuia(passo: 1, titulo: "O que você quer mudar?", texto: "Escolha um ou mais.",
                          voltar: { passo = .boasVindas }, seguir: { passo = .motivos }) {
                    Blocos(opcoes: Opcoes.habitos, marcados: loja.dados.habitos) {
                        loja.dados.alternar($0, em: \.habitos)
                    }
                }
            case .motivos:
                PassoGuia(passo: 2, titulo: "O que você quer ganhar?", texto: "Vamos lembrar você disso na hora certa.",
                          voltar: { passo = .habitos }, seguir: { passo = .momentos }) {
                    Blocos(opcoes: Opcoes.motivos, marcados: loja.dados.motivos) {
                        loja.dados.alternar($0, em: \.motivos)
                    }
                }
            case .momentos:
                PassoGuia(passo: 3, titulo: "Quando é mais difícil?", texto: "Vamos agir antes.",
                          voltar: { passo = .motivos }, seguir: concluir, pular: concluir) {
                    Text("Em que horário?").font(.headline).foregroundStyle(Color.texto)
                    Fichas(opcoes: Opcoes.horarios, marcados: loja.dados.horarios) {
                        loja.dados.alternar($0, em: \.horarios)
                    }
                    Text("Como você costuma estar?").font(.headline).foregroundStyle(Color.texto)
                    Fichas(opcoes: Opcoes.gatilhos, marcados: loja.dados.gatilhos) {
                        loja.dados.alternar($0, em: \.gatilhos)
                    }
                }
            }
        }
    }

    private func concluir() {
        loja.dados.guiaConcluido = true
    }

    private func destrancar() {
        Tranca.confirmar(motivo: "Abrir o Limiar") { ok in
            if ok { trancado = false }
        }
    }
}
