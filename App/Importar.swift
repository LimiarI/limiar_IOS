import SwiftUI
import UniformTypeIdentifiers

/// Restaura um arquivo gerado em "Exportar meus dados".
struct ImportarView: View {
    @EnvironmentObject private var loja: Loja
    let voltar: () -> Void
    @State private var escolhendo = false
    @State private var lido: Dados?
    @State private var erro = false

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Importar backup", voltar: voltar)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Restaura o arquivo que você gerou em Exportar meus dados: contagens, anotações, planos e escolhas.")
                        .modifier(Apoio())
                    Text("O que está neste iPhone agora é substituído pelo conteúdo do arquivo. O seu nome só muda se o arquivo tiver um.")
                        .modifier(Apoio())
                    if erro {
                        Text("Não foi possível ler este arquivo.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.texto)
                            .modifier(Caixa())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }
            BotaoPrincipal(titulo: "Escolher arquivo") { escolhendo = true }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto(voltar)
        .fileImporter(isPresented: $escolhendo, allowedContentTypes: [.json]) { resultado in
            erro = false
            guard case let .success(url) = resultado else { return }
            let acesso = url.startAccessingSecurityScopedResource()
            defer { if acesso { url.stopAccessingSecurityScopedResource() } }
            let leitor = JSONDecoder()
            leitor.dateDecodingStrategy = .iso8601
            if let bytes = try? Data(contentsOf: url), let dados = try? leitor.decode(Dados.self, from: bytes) {
                lido = dados
            } else {
                erro = true
            }
        }
        .alert("Substituir os dados deste iPhone?", isPresented: Binding(
            get: { lido != nil }, set: { if !$0 { lido = nil } })) {
            Button("Cancelar", role: .cancel) {}
            Button("Importar") {
                if let lido {
                    loja.restaurar(lido)
                    voltar()
                }
            }
        } message: {
            Text("O que está aqui agora será trocado pelo conteúdo do arquivo.")
        }
    }
}

/// Como a pessoa quer ser chamada: usado só em alguns momentos do app.
struct NomeView: View {
    let voltar: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Seu nome", voltar: voltar)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Opcional. Só o primeiro nome basta.").modifier(Apoio())
                    Text("Como você quer ser chamado?").font(.headline).foregroundStyle(Color.texto)
                    CampoProprio(exemplo: "Ex.: Ana", campo: \.nomePessoa)
                    Text("Aparece em alguns momentos do app, como na vitória.")
                        .modifier(Apoio())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }
            BotaoPrincipal(titulo: "Pronto", acao: voltar)
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto(voltar)
    }
}

/// Exportar, importar e apagar ficam juntos para economizar espaço em Ajustes.
struct MeusDadosView: View {
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Meus dados") { nav.fluxo = nil }
            ScrollView {
                Cartao {
                    linha("square.and.arrow.up", "Exportar meus dados", .exportar)
                    Divider().overlay(Color.linha)
                    linha("square.and.arrow.down", "Importar backup", .importar)
                    Divider().overlay(Color.linha)
                    linha("trash", "Apagar meus dados", .apagar)
                }
                .padding(18)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto { nav.fluxo = nil }
    }

    private func linha(_ icone: String, _ nome: String, _ destino: Fluxo) -> some View {
        Button { nav.fluxo = destino } label: {
            HStack(spacing: 12) {
                Selo(icone: icone)
                Text(nome).font(.subheadline).foregroundStyle(Color.texto)
                Spacer()
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.apagado)
            }
            .padding(.vertical, 11)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
    }
}
