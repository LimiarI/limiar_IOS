import SwiftUI

/// Um arquivo com tudo o que está guardado no aparelho. A pessoa escolhe para onde enviar.
struct ExportarView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var arquivo: URL?

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Exportar meus dados") { nav.fluxo = .meusDados }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Gera um arquivo com tudo o que está guardado neste iPhone: contadores, anotações, planos e escolhas.")
                        .modifier(Apoio())
                    Text("Ele não é enviado a ninguém. Você decide para onde vai. Guarde em local seguro: o conteúdo é pessoal.")
                        .modifier(Apoio())
                    if let arquivo {
                        ShareLink(item: arquivo) {
                            Label("Compartilhar arquivo", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .foregroundStyle(Color.sobreDestaque)
                                .frame(maxWidth: .infinity, minHeight: 54)
                                .background(Color.destaque, in: Capsule())
                        }
                    } else {
                        Text("Não foi possível gerar o arquivo.").modifier(Apoio())
                    }
                }
                .padding(18)
            }
        }
        .onAppear(perform: gerar)
        .onDisappear {
            if let arquivo { try? FileManager.default.removeItem(at: arquivo) }
        }
    }

    private func gerar() {
        var copia = loja.dados
        copia.versao = 1
        let codificador = JSONEncoder()
        codificador.outputFormatting = [.prettyPrinted, .sortedKeys]
        codificador.dateEncodingStrategy = .iso8601
        guard let bytes = try? codificador.encode(copia) else { return }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("limiar-dados-\(Dia.chave(Date())).json")
        do {
            try bytes.write(to: url, options: [.atomic, .completeFileProtection])
            arquivo = url
        } catch {
            arquivo = nil
        }
    }
}
