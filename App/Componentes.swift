import SwiftUI

/// Vibração leve ao confirmar algo.
enum Toque {
    static func leve() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
}

/// Botão que encolhe um pouco ao toque.
struct EncolheAoToque: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Aparece em sequência: sobe um pouco e clareia, uma peça depois da outra.
private struct Surge: ViewModifier {
    let ordem: Double
    @Environment(\.accessibilityReduceMotion) private var reduzir
    @State private var visivel = false

    func body(content: Content) -> some View {
        content
            .opacity(visivel ? 1 : 0)
            .offset(y: visivel || reduzir ? 0 : 10)
            .onAppear {
                withAnimation(.easeOut(duration: 0.4).delay(ordem * 0.12)) { visivel = true }
            }
    }
}

extension View {
    func surge(_ ordem: Double) -> some View { modifier(Surge(ordem: ordem)) }
}

/// O botão redondo de criar, igual no Diário e nos Bons hábitos.
struct BotaoFlutuante: View {
    let icone: String
    let nome: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: icone)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(Color.sobreDestaque)
                .frame(width: 56, height: 56)
                .background(Color.destaque, in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        }
        .buttonStyle(EncolheAoToque())
        .accessibilityLabel(nome)
        .padding(.trailing, 20)
        .padding(.bottom, 40)
    }
}

struct BotaoPrincipal: View {
    let titulo: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(.headline)
                .foregroundStyle(Color.sobreDestaque)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Color.destaque, in: Capsule())
        }
        .buttonStyle(EncolheAoToque())
    }
}

/// Rodapé com o mar atrás do botão.
struct RodapeMar: View {
    let titulo: String
    let acao: () -> Void

    var body: some View {
        BotaoPrincipal(titulo: titulo, acao: acao)
            .padding(.horizontal, 24)
            .padding(.top, 80)
            .padding(.bottom, 12)
            .background {
                ZStack {
                    Mar().fill(Color.destaque.opacity(0.22))
                    Mar(fechado: false).stroke(Color.destaque, lineWidth: 3)
                }
                .ignoresSafeArea(edges: .bottom)
                .accessibilityHidden(true)
            }
    }
}

/// O tom do selo segue o significado: padrão, conquista (âmbar), recomeço (terracota suave) e neutro.
enum TomSelo {
    case padrao, ambar, recomeco, neutro

    var fundo: Color {
        switch self {
        case .padrao: Color.suave
        case .ambar: Color.quente
        case .recomeco: Color.recomecoFundo
        case .neutro: Color.linha
        }
    }

    var tinta: Color {
        switch self {
        case .padrao: Color.destaque
        case .ambar: Color.ambarTinta
        case .recomeco: Color.recomecoTinta
        case .neutro: Color.apagado
        }
    }
}

struct Selo: View {
    let icone: String
    var tom: TomSelo = .padrao

    var body: some View {
        Image(systemName: icone)
            .font(.system(size: 17, weight: .light))
            .foregroundStyle(tom.tinta)
            .frame(width: 34, height: 34)
            .background(tom.fundo, in: RoundedRectangle(cornerRadius: 11))
            .accessibilityHidden(true)
    }
}

/// Cartão branco com contorno fino e sombra suave (só no claro; no escuro, sem sombra).
struct FundoCartao: ViewModifier {
    let raio: CGFloat
    @Environment(\.colorScheme) private var esquema

    func body(content: Content) -> some View {
        let claro = esquema == .light
        let mare = Tema.atual == .mare
        content.background {
            RoundedRectangle(cornerRadius: raio)
                .fill(Color.cartao)
                .shadow(color: claro ? Color(red: 14 / 255, green: 60 / 255, blue: 50 / 255).opacity(mare ? 0.08 : 0.07) : .clear,
                        radius: mare ? 9 : 10, y: 6)
                .overlay {
                    if claro && mare {
                        RoundedRectangle(cornerRadius: raio)
                            .stroke(Color(red: 14 / 255, green: 80 / 255, blue: 70 / 255).opacity(0.06), lineWidth: 1)
                    }
                }
        }
    }
}

extension View {
    func fundoCartao(_ raio: CGFloat = 20) -> some View { modifier(FundoCartao(raio: raio)) }
}

/// Marcação feita: círculo âmbar com visto escuro. Pendente: só o contorno.
struct CheckMarca: View {
    let feita: Bool

    var body: some View {
        ZStack {
            if feita {
                Circle().fill(Color.ambar)
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 0x2B / 255, green: 0x1A / 255, blue: 0))
            } else {
                Circle().stroke(Color.linha, lineWidth: 1.5)
            }
        }
        .frame(width: 28, height: 28)
        .accessibilityHidden(true)
    }
}

/// Escala de cinco tons das carinhas (humor e intensidade): verde-folha, verde-mar, areia, âmbar, terracota.
enum Escala {
    static func fundo(_ i: Int) -> Color {
        [Color.verdeFundo, Color.destaque.opacity(0.2), Color.areiaFundo, Color.quente, Color.recomecoFundo][i]
    }

    static func tinta(_ i: Int) -> Color {
        [Color.verdeTinta, Color.destaque, Color.areiaTinta, Color.ambarTinta, Color.recomecoTinta][i]
    }

    static func borda(_ i: Int) -> Color {
        [Color.verdeTinta, Color.destaque, Color.areiaTinta, Color.ambar, Color.recomecoTinta][i]
    }
}

/// Voltar e a barra de progresso do guia.
struct TopoGuia: View {
    let passo: Int
    let voltar: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: voltar) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color.texto)
                    .frame(width: 44, height: 44)
                    .background(Color.cartao, in: Circle())
            }
            .accessibilityLabel("Voltar")
            HStack(spacing: 6) {
                ForEach(1...4, id: \.self) { n in
                    Capsule()
                        .fill(n <= passo ? Color.destaque : Color.linha)
                        .frame(height: 5)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Passo \(passo) de 4")
            // Mesmo espaço do botão voltar, para o progresso ficar no centro.
            Color.clear.frame(width: 44, height: 44)
                .accessibilityHidden(true)
        }
    }
}

struct Blocos: View {
    let opcoes: [Opcao]
    let marcados: [String]
    let tocar: (String) -> Void

    private let colunas = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: colunas, spacing: 10) {
            ForEach(opcoes) { opcao in
                let marcado = marcados.contains(opcao.nome)
                Button {
                    tocar(opcao.nome)
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        Image(systemName: opcao.icone)
                            .font(.system(size: 24, weight: .light))
                            .foregroundStyle(Color.destaque)
                            .frame(height: 28)
                        Text(opcao.nome)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.texto)
                    }
                    .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
                    .padding(14)
                    .background(marcado ? Color.suave : Color.cartao, in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18)
                        .stroke(marcado ? Color.destaque : .clear, lineWidth: 2))
                }
                .accessibilityAddTraits(marcado ? .isSelected : [])
            }
        }
    }
}

struct Fichas: View {
    let opcoes: [String]
    let marcados: [String]
    let tocar: (String) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
            ForEach(opcoes, id: \.self) { nome in
                let marcado = marcados.contains(nome)
                Button {
                    tocar(nome)
                } label: {
                    Text(nome)
                        .font(.subheadline.weight(marcado ? .semibold : .regular))
                        .foregroundStyle(Color.texto)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(marcado ? Color.suave : Color.cartao, in: Capsule())
                        .overlay(Capsule().stroke(marcado ? Color.destaque : Color.linha, lineWidth: marcado ? 1.5 : 1))
                }
                .accessibilityAddTraits(marcado ? .isSelected : [])
            }
        }
    }
}

struct Titulo: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.title2.bold()).foregroundStyle(Color.texto).accessibilityAddTraits(.isHeader)
    }
}

struct Apoio: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.subheadline).foregroundStyle(Color.apagado)
    }
}

struct Link2: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.subheadline.weight(.semibold)).foregroundStyle(Color.apagado).frame(minHeight: 44)
    }
}

struct Caixa: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .fundoCartao(20)
    }
}

struct BotaoIcone: View {
    let icone: String
    let nome: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: icone)
                .foregroundStyle(Color.texto)
                .frame(width: 44, height: 44)
                .background(Color.cartao, in: Circle())
        }
        .accessibilityLabel(nome)
    }
}

/// Título com botão de voltar opcional.
struct Cabecalho: View {
    let titulo: String
    var voltar: (() -> Void)?

    var body: some View {
        HStack(spacing: 14) {
            if let voltar { BotaoIcone(icone: "chevron.left", nome: "Voltar", acao: voltar) }
            Text(titulo).font(.title2.bold()).foregroundStyle(Color.texto)
                .accessibilityAddTraits(.isHeader)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }
}
