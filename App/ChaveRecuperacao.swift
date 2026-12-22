import SwiftUI
import UIKit

/// A chave de recuperação mora no Keychain sincronizável do iCloud: um aparelho novo da mesma
/// conta Apple recebe a chave sozinho. Não depende da forma de login (Apple, e-mail, Google).
enum ChaveiroCofre {
    private static let busca: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "app.limiar.cofre",
        kSecAttrAccount as String: "chave",
        kSecAttrSynchronizable as String: kSecAttrSynchronizableAny,
    ]

    static func ler() -> Data? {
        var q = busca
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var saida: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &saida) == errSecSuccess, let d = saida as? Data, d.count == 16 else { return nil }
        return d
    }

    static func gravar(_ dados: Data) {
        apagar()
        var q = busca
        q[kSecAttrSynchronizable as String] = true
        q[kSecValueData as String] = dados
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(q as CFDictionary, nil)
    }

    static func apagar() {
        SecItemDelete(busca as CFDictionary)
    }
}

/// Estado da chave neste aparelho. A criação e o uso na sincronização vêm na etapa seguinte (E3).
final class GuardaChave: ObservableObject {
    static let atual = GuardaChave()

    @Published private(set) var entropia: Data?
    /// A pessoa já viu e disse que guardou a chave (ou copiou).
    @Published private(set) var guardada: Bool

    private init() {
        entropia = ChaveiroCofre.ler()
        guardada = UserDefaults.standard.bool(forKey: "limiar.chaveGuardada")
    }

    var cofre: Cofre? { entropia.flatMap { try? Cofre(entropia: $0) } }
    var palavras: [String] { entropia.flatMap(ChaveDeRecuperacao.palavras) ?? [] }

    /// Relê o Keychain: a chave pode ter chegado do iCloud depois da abertura.
    func atualizar() { entropia = ChaveiroCofre.ler() }

    /// Cria uma chave nova se não houver nenhuma neste aparelho.
    @discardableResult func garantir() -> Data {
        if let e = entropia { return e }
        let nova = ChaveDeRecuperacao.nova()
        adotar(nova)
        return nova
    }

    /// Passa a usar esta chave (digitada pela pessoa ou criada agora).
    func adotar(_ e: Data) {
        ChaveiroCofre.gravar(e)
        entropia = e
    }

    func marcarGuardada() {
        guardada = true
        UserDefaults.standard.set(true, forKey: "limiar.chaveGuardada")
    }

    /// Conta excluída ou "Começar de novo": a chave antiga não vale mais.
    func esquecer() {
        ChaveiroCofre.apagar()
        entropia = nil
        guardada = false
        UserDefaults.standard.removeObject(forKey: "limiar.chaveGuardada")
    }
}

/// Palavras numeradas, em duas colunas.
private struct GradeDePalavras: View {
    let palavras: [String]

    var body: some View {
        let metade = (palavras.count + 1) / 2
        HStack(alignment: .top, spacing: 14) {
            ForEach(0..<2, id: \.self) { coluna in
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(coluna * metade..<min(palavras.count, (coluna + 1) * metade), id: \.self) { i in
                        HStack(spacing: 6) {
                            Text("\(i + 1).").font(.subheadline).foregroundStyle(Color.apagado)
                                .frame(minWidth: 28, alignment: .leading)
                            Text(palavras[i]).font(.body.weight(.semibold)).foregroundStyle(Color.texto)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
        .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
    }
}

/// Depois de criar a conta: convite para guardar a chave.
struct GuardeChaveView: View {
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 14) {
                Medalha(icone: "lock")
                Text("Guarde sua chave de recuperação").modifier(Titulo()).font(.title.bold()).multilineTextAlignment(.center)
                Text("Seus dados ficam protegidos com uma chave que só você tem. Ela já está salva no seu iCloud. Guarde uma cópia: é a única forma de recuperar tudo se você perder o acesso.")
                    .modifier(Apoio()).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            Spacer()
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: "Ver e guardar a chave") { nav.fluxo = .chave }
                Button("Agora não") { nav.fluxo = nil }.modifier(Link2())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto { nav.fluxo = nil }
    }
}

/// Em Conta e dados: ver e copiar as 12 palavras.
struct ChaveContaView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @ObservedObject private var guarda = GuardaChave.atual

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Chave de recuperação") { nav.fluxo = .conta }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if guarda.palavras.isEmpty {
                        Text("A chave ainda não foi criada neste aparelho. Ela é criada quando a conta começa a guardar seus dados.")
                            .modifier(Apoio())
                    } else {
                        Text("São 12 palavras, nesta ordem. Anote em papel ou guarde no seu gerenciador de senhas. Nunca mande para ninguém: o Limiar não consegue recuperar seus dados sem elas.")
                            .modifier(Apoio())
                        GradeDePalavras(palavras: guarda.palavras)
                        Text("Com ela, você abre sua conta em outro celular, inclusive Android.")
                            .font(.footnote).foregroundStyle(Color.apagado)
                    }
                }
                .padding(18)
            }
            if !guarda.palavras.isEmpty {
                VStack(spacing: 4) {
                    BotaoPrincipal(titulo: "Copiar chave") {
                        UIPasteboard.general.setItems(
                            [["public.utf8-plain-text": guarda.palavras.joined(separator: " ")]],
                            options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(120)])
                        guarda.marcarGuardada()
                        loja.avisar("Chave copiada. Cole em um lugar seguro.")
                    }
                    Button("Já guardei") {
                        guarda.marcarGuardada()
                        nav.fluxo = .conta
                    }.modifier(Link2())
                }
                .padding(.horizontal, 18).padding(.bottom, 12)
            }
        }
        .voltarComGesto { nav.fluxo = .conta }
    }
}

/// Aparelho novo, sem a chave: a pessoa digita as 12 palavras.
struct ChaveEntrarView: View {
    /// Devolve true se a chave abriu os dados da conta.
    let confirmar: (Data) async -> Bool
    let comecarDeNovo: () -> Void

    @State private var texto = ""
    @State private var erro = false
    @State private var conferindo = false
    @State private var confirmandoNovo = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Medalha(icone: "lock").frame(maxWidth: .infinity)
                    Text("Digite sua chave").modifier(Titulo()).font(.title.bold())
                    Text("Sua conta já tem dados protegidos e este aparelho ainda não tem a chave. Digite as 12 palavras.")
                        .modifier(Apoio())
                    TextField("lago pedra vento farol…", text: $texto, axis: .vertical)
                        .lineLimit(4...6)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(14)
                        .background(Color.cartao, in: RoundedRectangle(cornerRadius: 16))
                    if erro {
                        AvisoChave(texto: "Essa chave não confere. Confira as palavras e a ordem. Nada foi alterado.")
                    }
                }
                .padding(24)
            }
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: conferindo ? "Conferindo…" : "Continuar") { continuar() }
                    .disabled(conferindo || texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Button("Começar de novo") { confirmandoNovo = true }.modifier(Link2())
            }
            .padding(.horizontal, 24).padding(.bottom, 12)
        }
        .background(Color.fundo.ignoresSafeArea())
        .alert("Começar de novo?", isPresented: $confirmandoNovo) {
            Button("Voltar", role: .cancel) {}
            Button("Apagar os dados da conta", role: .destructive) { comecarDeNovo() }
        } message: {
            Text("Os dados guardados nesta conta serão apagados do servidor, porque sem a chave ninguém consegue abri-los. Sua conta continua e você recomeça com dados vazios. Isso não pode ser desfeito.")
        }
    }

    private func continuar() {
        erro = false
        guard let entropia = ChaveDeRecuperacao.entropia(de: texto) else { erro = true; return }
        conferindo = true
        Task {
            let ok = await confirmar(entropia)
            conferindo = false
            erro = !ok
        }
    }
}

private struct AvisoChave: View {
    let texto: String
    var body: some View {
        Text(texto).font(.footnote.weight(.semibold)).foregroundStyle(Color.texto)
            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.quente, in: RoundedRectangle(cornerRadius: 14))
    }
}
