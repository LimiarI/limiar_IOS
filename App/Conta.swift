import AuthenticationServices
import CryptoKit
import Foundation
import Security
import SwiftUI

/// Rede de verdade para o cliente de login. A chave pública vai em `apikey`; o token da pessoa, em `Authorization`.
struct TransporteSupabase: TransporteHTTP {
    func enviar(_ pedido: PedidoHTTP) async throws -> RespostaHTTP {
        guard Configuracao.contaDisponivel, let url = URL(string: Configuracao.urlBase + pedido.caminho) else {
            throw URLError(.badURL)
        }
        var r = URLRequest(url: url, timeoutInterval: 20)
        r.httpMethod = pedido.metodo
        r.httpBody = pedido.corpo
        r.setValue(Configuracao.chavePublica, forHTTPHeaderField: "apikey")
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = pedido.token { r.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (corpo, resposta) = try await URLSession.shared.data(for: r)
        return RespostaHTTP(status: (resposta as? HTTPURLResponse)?.statusCode ?? 0, corpo: corpo)
    }
}

/// A sessão fica no Keychain (só neste aparelho, depois do primeiro desbloqueio).
enum Chaveiro {
    private static let busca: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "app.limiar.sessao",
        kSecAttrAccount as String: "sessao",
    ]

    static func ler() -> Data? {
        var q = busca
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var saida: CFTypeRef?
        return SecItemCopyMatching(q as CFDictionary, &saida) == errSecSuccess ? saida as? Data : nil
    }

    static func gravar(_ dados: Data?) {
        SecItemDelete(busca as CFDictionary)
        guard let dados else { return }
        var q = busca
        q[kSecValueData as String] = dados
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(q as CFDictionary, nil)
    }
}

/// Entrar com a Apple: pede a autorização do sistema e devolve o token e o nonce.
@MainActor
final class LoginApple: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var continuacao: CheckedContinuation<(token: String, nonce: String), Error>?
    private var nonce = ""

    func pedir() async throws -> (token: String, nonce: String) {
        nonce = Self.aleatorio()
        let pedido = ASAuthorizationAppleIDProvider().createRequest()
        pedido.requestedScopes = [.email]
        pedido.nonce = SHA256.hash(data: Data(nonce.utf8)).map { String(format: "%02x", $0) }.joined()
        let controle = ASAuthorizationController(authorizationRequests: [pedido])
        controle.delegate = self
        controle.presentationContextProvider = self
        return try await withCheckedThrowingContinuation { c in
            continuacao = c
            controle.performRequests()
        }
    }

    private static func aleatorio() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return bytes.map { String(format: "%02x", $0) }.joined()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization autorizacao: ASAuthorization) {
        if let cred = autorizacao.credential as? ASAuthorizationAppleIDCredential,
           let dados = cred.identityToken, let token = String(data: dados, encoding: .utf8) {
            continuacao?.resume(returning: (token, nonce))
        } else {
            continuacao?.resume(throwing: ErroAuth.resposta)
        }
        continuacao = nil
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError erro: Error) {
        continuacao?.resume(throwing: erro)
        continuacao = nil
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }.first ?? ASPresentationAnchor()
    }
}

/// O que o app sabe da conta: quem está dentro, como entrou e quando aceitou os termos.
@MainActor
final class Conta: ObservableObject {
    @Published private(set) var sessao: Sessao?
    @Published private(set) var aceitoEm: Date?
    /// A caixa "Li e concordo…" da primeira tela de conta.
    @Published var aceiteMarcado = false
    /// Sair ou excluir em andamento: até o aparelho ser limpo, o app não mostra a tela de entrada obrigatória.
    @Published private(set) var encerrando = false

    private let cliente: ClienteAuth
    private let apple = LoginApple()
    private let padrao = UserDefaults.standard

    init() {
        let guardada = Chaveiro.ler().flatMap { try? JSONDecoder().decode(Sessao.self, from: $0) }
        cliente = ClienteAuth(transporte: TransporteSupabase(), sessao: guardada)
        sessao = guardada
        aceitoEm = padrao.object(forKey: "limiar.aceitoEm") as? Date
        cliente.aoMudar = { [weak self] nova in
            Chaveiro.gravar(nova.flatMap { try? JSONEncoder().encode($0) })
            Task { @MainActor in self?.sessao = nova }
        }
    }

    var email: String { sessao?.email ?? "" }
    var provedor: String { padrao.string(forKey: "limiar.provedor") ?? "E-mail" }

    private func executar(_ provedor: String? = nil, _ trabalho: () async throws -> Void) async -> ErroAuth? {
        do {
            try await trabalho()
            if let provedor, cliente.sessao != nil { padrao.set(provedor, forKey: "limiar.provedor") }
            return nil
        } catch let e as ErroAuth {
            return e
        } catch {
            return .semConexao
        }
    }

    func entrar(email: String, senha: String) async -> ErroAuth? {
        await executar("E-mail") { try await cliente.entrar(email: limpar(email), senha: senha) }
    }

    func criarConta(email: String, senha: String) async -> ErroAuth? {
        await executar { try await cliente.criarConta(email: limpar(email), senha: senha) }
    }

    func confirmar(email: String, codigo: String, tipo: TipoCodigo) async -> ErroAuth? {
        await executar("E-mail") { try await cliente.confirmar(email: limpar(email), codigo: codigo, tipo: tipo) }
    }

    func reenviar(email: String) async -> ErroAuth? {
        await executar { try await cliente.reenviar(email: limpar(email)) }
    }

    func recuperar(email: String) async -> ErroAuth? {
        await executar { try await cliente.recuperar(email: limpar(email)) }
    }

    func definirSenha(_ senha: String) async -> ErroAuth? {
        await executar { try await cliente.definirSenha(senha) }
    }

    /// Cancelar a janela da Apple não é erro: volta nil e a sessão continua vazia.
    func entrarComApple() async -> ErroAuth? {
        await executar("Apple") {
            do {
                let (token, nonce) = try await apple.pedir()
                try await cliente.entrarComApple(idToken: token, nonce: nonce)
            } catch let e as ASAuthorizationError where e.code == .canceled {
                return
            }
        }
    }

    /// Verdadeiro logo depois de entrar, sem esperar a atualização da tela.
    var entrouAgora: Bool { cliente.sessao != nil }

    /// Token pronto para falar com o servidor (renova se precisar).
    func token() async -> String? {
        try? await cliente.tokenValido()
    }

    /// Sai da conta neste iPhone. Quem chama guarda e limpa os dados antes. O aceite e o provedor eram desta conta.
    func sair() async {
        encerrando = true
        await cliente.sair()
        esquecerDaConta()
    }

    private func esquecerDaConta() {
        padrao.removeObject(forKey: "limiar.aceitoEm")
        padrao.removeObject(forKey: "limiar.provedor")
        aceitoEm = nil
        aceiteMarcado = false
    }

    /// Apaga a conta no servidor. Só limpa o que é local se o servidor confirmar; devolve o erro se falhar.
    func excluirConta() async -> ErroAuth? {
        encerrando = true
        let erro = await executar { try await cliente.excluirConta() }
        if erro == nil { esquecerDaConta(); GuardaChave.atual.esquecer() } else { encerrando = false }
        return erro
    }

    /// Chamado depois de limpar o aparelho (ou se desistir): libera a tela de entrada obrigatória.
    func encerrou() { encerrando = false }

    /// Registra no servidor o aceite dos documentos vigentes. Se falhar, tenta de novo na próxima abertura.
    func registrarAceites() async {
        guard sessao != nil, let token = try? await cliente.tokenValido() else { return }
        let transporte = TransporteSupabase()
        let versao = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        let dispositivo = padrao.string(forKey: "limiar.dispositivo")
        var data: Date?
        for doc in Aceites.vigentes {
            let pedido = Aceites.pedidoRegistrar(doc, appVersao: versao, plataforma: "ios", dispositivo: dispositivo, token: token)
            guard let r = try? await transporte.enviar(pedido), let d = Aceites.data(de: r) else { return }
            data = max(data ?? d, d)
        }
        if let data {
            aceitoEm = data
            padrao.set(data, forKey: "limiar.aceitoEm")
        }
    }

    private func limpar(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func texto(_ erro: ErroAuth) -> String {
        switch erro {
        case .credenciais: "E-mail ou senha incorretos."
        case .emailNaoConfirmado: "Confirme seu e-mail para entrar."
        case .codigoInvalido: "Código inválido ou expirado."
        case .emailJaCadastrado: "Este e-mail já tem conta. Entre com ele."
        case .senhaFraca: "Use pelo menos 8 caracteres."
        case .limite: "Muitas tentativas. Tente de novo em alguns minutos."
        case .sessaoExpirada: "Sua sessão expirou. Entre de novo."
        case .semConexao: "Sem conexão. Tente de novo."
        case .resposta, .servidor: "Algo deu errado. Tente de novo."
        }
    }
}
