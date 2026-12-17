import SwiftUI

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

struct Selo: View {
    let icone: String

    var body: some View {
        Image(systemName: icone)
            .font(.system(size: 17, weight: .light))
            .foregroundStyle(Color.destaque)
            .frame(width: 34, height: 34)
            .background(Color.suave, in: RoundedRectangle(cornerRadius: 11))
            .accessibilityHidden(true)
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
                ForEach(1...3, id: \.self) { n in
                    Capsule()
                        .fill(n <= passo ? Color.destaque : Color.linha)
                        .frame(height: 5)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Passo \(passo) de 3")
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
            .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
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
