import SwiftUI

struct RaizView: View {
    private enum Passo { case boasVindas, conta, nome, habitos, motivos, momentos }

    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var conta: Conta
    @Environment(\.scenePhase) private var fase
    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var passo = Passo.boasVindas
    /// Entrada obrigatória aberta: fica até o "Guardando seus dados" terminar, mesmo com a sessão já criada.
    @State private var portao = false
    @State private var trancado = false
    @State private var iniciado = false
    /// Uma chamada automática ao Face ID por abertura; se a pessoa cancelar, fica o botão.
    @State private var pedir = false
    @State private var agendada: Task<Void, Never>?

    var body: some View {
        ZStack {
            tela
            RetornoView()
            if conta.sessao != nil && loja.precisaChave {
                ChaveEntrarView(
                    confirmar: { await loja.informarChave($0, conta: conta) },
                    comecarDeNovo: { Task { _ = await loja.recomecarConta(conta: conta) } })
                    .transition(.opacity)
            }
            if trancado {
                BloqueioView(entrar: destrancar)
            }
        }
        .onChange(of: conta.sessao?.usuarioId) { _, _ in sincronizarAgora() }
        .onChange(of: loja.dados) { _, _ in
            // Depois de mexer nos dados, espera um pouco e manda para a conta.
            agendada?.cancel()
            agendada = Task {
                try? await Task.sleep(for: .seconds(3))
                guard !Task.isCancelled else { return }
                sincronizarAgora()
            }
        }
        .onChange(of: loja.dados.guiaConcluido) { _, concluido in
            if !concluido { passo = .boasVindas }
        }
        .onChange(of: temDados) { _, tem in
            if !tem { portao = false }
        }
        // Toques no widget: limiar://sos, limiar://recaida ou limiar://inicio.
        .onOpenURL { url in Avisos.atual.destino = url.host }
        .onAppear {
            Luz.aplicar(loja.dados.luz)
            lerDestinoPendente()
            guard !iniciado else { return }
            iniciado = true
            if loja.dados.faceID {
                trancado = true
                pedir = true
                pedirSeAtivo()
            }
        }
        .onChange(of: fase) { _, nova in
            if nova == .background && loja.dados.faceID {
                trancado = true
                pedir = true
            }
            if nova == .active { pedirSeAtivo(); lerDestinoPendente(); sincronizarAgora() }
            if nova != .inactive { Avisos.reagendar(loja.dados) }
        }
    }

    /// Há algo do uso do app neste iPhone (contador ou guia concluído).
    private var temDados: Bool { loja.dados.contagens != nil || loja.dados.guiaConcluido }

    /// Login obrigatório: com dados no aparelho e sem sessão, só se entra pela conta.
    private var abrirPortao: Bool {
        Configuracao.contaDisponivel && conta.sessao == nil && !conta.encerrando && temDados
    }

    @ViewBuilder private var tela: some View {
        if portao || abrirPortao {
            ContaFlow(voltar: nil, obrigatorio: true, concluir: { portao = false })
                .onAppear { portao = true }
        } else if loja.dados.contagens != nil {
            PrincipalView()
        } else if loja.dados.guiaConcluido {
            TudoProntoView()
        } else {
            ZStack {
            Group {
            switch passo {
            case .boasVindas:
                BoasVindasView(comecar: { passo = Configuracao.contaDisponivel && conta.sessao == nil ? .conta : .nome },
                               emailConta: conta.email,
                               trocarConta: conta.sessao == nil ? nil : { usarOutraConta() })
            case .conta:
                ContaFlow(voltar: { passo = .boasVindas }, concluir: { passo = .nome })
            case .nome:
                PassoGuia(passo: 1, titulo: "Como podemos chamar você?", texto: "Opcional. Só o primeiro nome basta.",
                          voltar: { passo = Configuracao.contaDisponivel && conta.sessao == nil ? .conta : .boasVindas }, seguir: { passo = .habitos },
                          pular: { loja.dados.nomePessoa = nil; passo = .habitos }, rotuloPular: "Pular") {
                    Text("Como você quer ser chamado?").font(.headline).foregroundStyle(Color.texto)
                    CampoProprio(exemplo: "Ex.: Ana", campo: \.nomePessoa)
                    Text("Aparece em alguns momentos do app, como na vitória.").modifier(Apoio())
                }
            case .habitos:
                PassoGuia(passo: 2, titulo: "O que você quer mudar?", texto: "Escolha um ou mais.",
                          voltar: { passo = .nome }, seguir: { passo = .motivos }) {
                    Blocos(opcoes: Opcoes.habitos, marcados: loja.dados.habitos) {
                        loja.dados.alternar($0, em: \.habitos)
                    }
                    if loja.dados.habitos.contains("Outro") {
                        CampoProprio(exemplo: "Qual? (opcional)", campo: \.habitoOutro)
                    }
                }
            case .motivos:
                PassoGuia(passo: 3, titulo: "O que você quer ganhar?", texto: "Seus motivos aparecem quando você usar o SOS.",
                          voltar: { passo = .habitos }, seguir: { passo = .momentos }) {
                    Blocos(opcoes: Opcoes.motivos, marcados: loja.dados.motivos) {
                        loja.dados.alternar($0, em: \.motivos)
                    }
                    CampoProprio(exemplo: "Com suas palavras (opcional)", campo: \.motivoProprio)
                }
            case .momentos:
                PassoGuia(passo: 4, titulo: "Quando é mais difícil?", texto: "Para avisar você antes desses horários.",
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
            .id(passo)
            .transition(reduzir ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            }
            .animation(.easeInOut(duration: 0.3), value: passo)
            // Corta nas bordas da tela, mas deixa o mar do rodapé e o fundo passarem pela área segura de baixo.
            .mask { Rectangle().ignoresSafeArea() }
            // Fora do corte: o fundo cobre também a área da hora/bateria e a de baixo.
            .background(Color.fundo.ignoresSafeArea())
        }
    }

    /// Nesta tela não há dados que valham guardar (com dados, a pessoa estaria no Início ou no "Tudo pronto").
    private func usarOutraConta() {
        Task {
            await conta.sair()
            loja.limparAparelho()
            conta.encerrou()
            passo = .conta
        }
    }

    private func sincronizarAgora() {
        guard conta.sessao != nil else { return }
        Task { _ = await loja.sincronizar(conta: conta) }
    }

    /// O widget deixa o destino aqui quando o toque abre o app (ex.: pílula SOS).
    private func lerDestinoPendente() {
        let grupo = UserDefaults(suiteName: AbrirSOSIntent.grupo)
        guard let destino = grupo?.string(forKey: AbrirSOSIntent.chave) else { return }
        grupo?.removeObject(forKey: AbrirSOSIntent.chave)
        Avisos.atual.destino = destino
    }

    private func concluir() {
        loja.dados.guiaConcluido = true
    }

    /// Só pede com o app já na frente: antes disso o iOS ignora o Face ID.
    private func pedirSeAtivo() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard pedir, trancado, UIApplication.shared.applicationState == .active else { return }
            pedir = false
            destrancar()
        }
    }

    private func destrancar() {
        Tranca.confirmar(motivo: "Abrir o Limiar") { ok in
            if ok { trancado = false }
        }
    }
}
