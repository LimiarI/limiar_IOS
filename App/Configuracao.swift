/// Endereço e chave PÚBLICA (publishable) do servidor. A chave pública pode ir no app; a `service_role` nunca.
/// Os valores abaixo ficam vazios no repositório: o GitHub Actions grava este arquivo com os segredos
/// SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY antes de compilar. Sem eles, o app funciona só neste iPhone.
enum Configuracao {
    static let urlBase = ""
    static let chavePublica = ""
    /// Ligue quando o login com Google estiver configurado no servidor (Client IDs).
    static let googleAtivo = false

    static var contaDisponivel: Bool { !urlBase.isEmpty && !chavePublica.isEmpty }
}
