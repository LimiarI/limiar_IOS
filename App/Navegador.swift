import SwiftUI

enum Aba: CaseIterable {
    case inicio, planos, diario, boas, ajustes

    var nome: String {
        switch self {
        case .inicio: "Início"
        case .planos: "Planos"
        case .diario: "Diário"
        case .boas: "Bons hábitos"
        case .ajustes: "Ajustes"
        }
    }
}

/// Telas que ocupam a tela inteira, por cima das abas.
enum Fluxo: Equatable {
    case sos
    case respirar
    case calendario
    case editarBoas
    case novaBoa
    case recaida
    case progresso
    case registro(Registro, novo: Bool)
    case padroes
    case ofensiva
    case meusHabitos, meusMotivos, meusMomentos
    case aparencia, lembretes, ajuda, exportar, importar, nome, conta, chave, guardarChave
    case plano(Plano, novo: Bool)
}

final class Navegador: ObservableObject {
    @Published var aba = Aba.inicio
    @Published var fluxo: Fluxo?
    /// Pergunta do dia que o Diário passa para a Nova anotação (usada uma vez).
    @Published var sugestao: String?
    /// Dia que o Calendário abre ao entrar (usado uma vez).
    @Published var diaDoCalendario: Date?
}

/// O app depois que a contagem começou.
struct PrincipalView: View {
    @EnvironmentObject private var loja: Loja
    @StateObject private var nav = Navegador()
    @ObservedObject private var avisos = Avisos.atual

    @Environment(\.accessibilityReduceMotion) private var reduzir

    /// SOS e Respirar entram com fade e uma aproximação leve; as outras telas deslizam da direita.
    private func transicao(_ fluxo: Fluxo) -> AnyTransition {
        if reduzir { return .opacity }
        switch fluxo {
        case .sos, .respirar: return .opacity.combined(with: .scale(scale: 0.96))
        default: return .move(edge: .trailing)
        }
    }

    private func nomeDoCaso(_ fluxo: Fluxo) -> String {
        String(String(describing: fluxo).prefix { $0 != "(" })
    }

    var body: some View {
        ZStack {
            if let fluxo = nav.fluxo {
                destino(fluxo)
                    .voltarComGesto(voltar(de: fluxo))
                    .id(nomeDoCaso(fluxo))
                    .background(Color.fundo.ignoresSafeArea())
                    .transition(transicao(fluxo))
                    .zIndex(1)
            } else {
                VStack(spacing: 0) {
                    ZStack {
                        switch nav.aba {
                        case .inicio: InicioView()
                        case .planos: PlanosView()
                        case .diario: DiarioView()
                        case .boas: BonsHabitosView()
                        case .ajustes: AjustesView()
                        }
                    }
                    .id(nav.aba)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.2), value: nav.aba)
                    BarraAbas()
                }
                .background(Color.fundo.ignoresSafeArea())
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: nav.fluxo)
        // Redesenha tudo quando o tema muda.
        .id(Tema.atual)
        .background(Color.fundo.ignoresSafeArea())
        .tint(Color.destaque)
        .environmentObject(nav)
        .onAppear { convidarParaGuardarChave() }
        .onChange(of: loja.convidarChave) { _, _ in convidarParaGuardarChave() }
        .onReceive(avisos.$destino) { destino in
            guard let destino else { return }
            switch destino {
            case "sos": nav.fluxo = .sos
            case "recaida": nav.fluxo = .recaida
            case "ofensiva": nav.fluxo = .ofensiva
            case "boas": nav.aba = .boas; nav.fluxo = nil
            default: nav.aba = .inicio; nav.fluxo = nil
            }
            avisos.destino = nil
        }
    }

    /// Telas que têm regra própria para voltar (SOS, escolhas, plano) cuidam do gesto sozinhas.
    /// A chave acabou de ser criada: mostra o convite uma vez, quando não há outra tela aberta.
    private func convidarParaGuardarChave() {
        guard loja.convidarChave, nav.fluxo == nil else { return }
        loja.convidarChave = false
        nav.fluxo = .guardarChave
    }

    private func voltar(de fluxo: Fluxo) -> (() -> Void)? {
        switch fluxo {
        case .sos, .meusHabitos, .meusMotivos, .meusMomentos, .plano:
            return nil
        case .calendario:
            return { nav.fluxo = nil; nav.aba = .diario }
        case .exportar, .importar, .chave:
            return { nav.fluxo = .conta }
        default:
            return { nav.fluxo = nil }
        }
    }

    @ViewBuilder private func destino(_ fluxo: Fluxo) -> some View {
        switch fluxo {
        case .sos:
            SOSView(fechar: { nav.fluxo = nil },
                    recaida: { nav.fluxo = .recaida },
                    anotar: { id in
                        if let onda = loja.dados.registros?.first(where: { $0.id == id }) {
                            nav.fluxo = .registro(onda, novo: false)
                        } else {
                            let registro = Registro(data: Date(), tipo: .novo, habito: loja.dados.habitoEmTela)
                            nav.fluxo = .registro(registro, novo: true)
                        }
                    })
        case .respirar:
            RespirarView { nav.fluxo = nil }
        case .calendario:
            CalendarioView()
        case .editarBoas:
            EditarBoasView()
        case .novaBoa:
            NovoBomHabitoView()
        case .recaida:
            if let contagem = loja.dados.contagens?[loja.dados.habitoEmTela] {
                RecaidaView(contagem: contagem, agora: Date(), boasDeHoje: loja.dados.boasDeHoje(),
                            ondas: loja.dados.ondas?.count ?? 0, fechar: { nav.fluxo = nil }) {
                    let registro = loja.dados.recair(em: Date())
                    nav.fluxo = .registro(registro, novo: false)
                }
            }
        case .progresso:
            if let contagem = loja.dados.contagens?[loja.dados.habitoEmTela] {
                ProgressoView(habito: loja.dados.habitoEmTela, contagem: contagem, agora: Date()) { nav.fluxo = nil }
            }
        case let .registro(registro, novo):
            RegistroView(registro: registro, novo: novo)
        case .padroes:
            PadroesView()
        case .ofensiva:
            OfensivaView()
        case .meusHabitos:
            MeusHabitosView()
        case .meusMotivos:
            MeusMotivosView()
        case .meusMomentos:
            MeusMomentosView()
        case .aparencia:
            AparenciaView()
        case .lembretes:
            LembretesView()
        case .exportar:
            ExportarView()
        case .importar:
            ImportarView(voltar: { nav.fluxo = .conta })
        case .nome:
            NomeView(voltar: { nav.fluxo = nil })
        case .conta:
            ContaRaiz()
        case .chave:
            ChaveContaView()
        case .guardarChave:
            GuardeChaveView()
        case .ajuda:
            AjudaView(voltar: { nav.fluxo = nil }, respirar: { nav.fluxo = .respirar })
        case let .plano(plano, novo):
            PlanoEdicaoView(plano: plano, novo: novo)
        }
    }
}

struct BarraAbas: View {
    @EnvironmentObject private var nav: Navegador
    @Namespace private var capsula

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Aba.allCases, id: \.self) { aba in
                let ativa = nav.aba == aba
                Button { withAnimation(.easeInOut(duration: 0.25)) { nav.aba = aba } } label: {
                    VStack(spacing: 2) {
                        IconeAba(aba: aba, ativa: ativa)
                            .frame(width: 56, height: 30)
                            .background {
                                if ativa {
                                    Capsule().fill(Color.destaque.opacity(0.17))
                                        .matchedGeometryEffect(id: "capsula", in: capsula)
                                }
                            }
                        Text(aba.nome)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(ativa ? Color.destaque : Color.apagado)
                    .frame(maxWidth: .infinity, minHeight: 54)
                }
                .buttonStyle(EncolheAoToque())
                .accessibilityAddTraits(ativa ? .isSelected : [])
            }
        }
        // Folga em cima e embaixo parecida, para o conjunto não ficar colado no alto da barra.
        .padding(.top, 8)
        .padding(.bottom, 2)
        .background(Color.cartao.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Color.linha).frame(height: 1) }
    }
}

/// Ícone do menu: traço fino de 1,5 na grade de 24; ativo ganha miolo suave (Ajustes, um pouco mais forte).
struct IconeAba: View {
    let aba: Aba
    let ativa: Bool

    var body: some View {
        ZStack {
            if ativa {
                FormaSVG(d: aba.preenchimento)
                    .fill(Color.destaque.opacity(aba == .ajustes ? 0.5 : 0.22))
            }
            ForEach(Array(aba.tracos.enumerated()), id: \.offset) { _, d in
                FormaSVG(d: d)
                    .stroke(ativa ? Color.destaque : Color.apagado,
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}
