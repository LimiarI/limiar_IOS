import SwiftUI

// MARK: peças

/// Aviso em âmbar (sem vermelho de punição).
private struct AvisoAmbar: View {
    let texto: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.circle").font(.system(size: 16, weight: .regular))
            Text(texto).font(.subheadline)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.ambarTinta)
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.quente, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

private struct BotaoProvedor: View {
    enum Estilo { case apple, claro }
    let icone: String
    let titulo: String
    var estilo = Estilo.claro
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 10) {
                Image(systemName: icone).font(.system(size: 20, weight: .regular))
                Text(titulo).font(.system(size: 17, weight: .semibold))
            }
            .foregroundStyle(estilo == .apple ? Color.fundo : Color.texto)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(estilo == .apple ? Color.texto : Color.cartao, in: Capsule())
            .overlay(Capsule().stroke(estilo == .apple ? .clear : Color.linha, lineWidth: 1))
        }
        .buttonStyle(EncolheAoToque())
    }
}

private struct CampoConta: View {
    let titulo: String
    @Binding var texto: String
    var segredo = false
    var teclado = UIKeyboardType.default
    var contentType: UITextContentType?
    @State private var visivel = false

    var body: some View {
        HStack(spacing: 8) {
            Group {
                if segredo && !visivel {
                    SecureField(titulo, text: $texto)
                } else {
                    TextField(titulo, text: $texto)
                }
            }
            .keyboardType(teclado)
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .foregroundStyle(Color.texto)
            if segredo {
                Button(visivel ? "Ocultar" : "Mostrar") { visivel.toggle() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.destaque)
            }
        }
        .frame(minHeight: 28)
        .modifier(Caixa())
    }
}

struct Medalha: View {
    let icone: String

    var body: some View {
        Image(systemName: icone)
            .font(.system(size: 40, weight: .light))
            .foregroundStyle(Color.destaque)
            .frame(width: 88, height: 88)
            .background(Color.suave, in: Circle())
            .accessibilityHidden(true)
    }
}

private struct Voltar: View {
    let acao: () -> Void

    var body: some View {
        HStack {
            BotaoIcone(icone: "chevron.left", nome: "Voltar", acao: acao)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }
}

private struct Cabeca: View {
    let titulo: String
    let texto: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo).modifier(Titulo()).font(.title.bold())
            Text(texto).modifier(Apoio())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: fluxo de entrada

struct ContaFlow: View {
    private enum Etapa { case entrar, email, codigo, recuperar, novaSenha, preparando, semConexao, termos, privacidade }

    @EnvironmentObject private var conta: Conta
    @EnvironmentObject private var loja: Loja
    @Environment(\.accessibilityReduceMotion) private var reduzir
    /// Sem `voltar` (entrada obrigatória), a primeira tela não tem Voltar nem gesto de voltar.
    let voltar: (() -> Void)?
    var obrigatorio = false
    let concluir: () -> Void

    @State private var etapa = Etapa.entrar
    @State private var origemDoc = Etapa.entrar
    @State private var criando = false
    @State private var tipoCodigo = TipoCodigo.cadastro
    @State private var email = ""
    @State private var senha = ""
    @State private var senha2 = ""
    @State private var codigo = ""
    @State private var erro: String?
    @State private var ocupado = false
    @State private var falhaSync: String?
    @State private var tentativa = 0

    var body: some View {
        Group {
            switch etapa {
            case .entrar: entrar
            case .email: telaEmail
            case .codigo: telaCodigo
            case .recuperar: telaRecuperar
            case .novaSenha: telaNovaSenha
            case .preparando: preparando
            case .semConexao: semConexao
            case .termos: DocumentoView(tipo: .termos) { etapa = origemDoc }
            case .privacidade: DocumentoView(tipo: .privacidade) { etapa = origemDoc }
            }
        }
        .id(etapa)
        .transition(reduzir ? .opacity : .opacity.combined(with: .move(edge: .trailing)))
        .animation(.easeInOut(duration: 0.3), value: etapa)
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto(gesto)
    }

    private var gesto: (() -> Void)? {
        switch etapa {
        case .entrar:
            return voltar
        case .email, .recuperar:
            return { ir(.entrar) }
        case .codigo:
            return { ir(tipoCodigo == .cadastro ? .email : .recuperar) }
        case .termos, .privacidade:
            return { etapa = origemDoc }
        default:
            return nil
        }
    }

    private func ir(_ nova: Etapa) {
        erro = nil
        etapa = nova
    }

    // MARK: Entrar ou criar conta

    private var entrar: some View {
        VStack(spacing: 0) {
            if let voltar { Voltar(acao: voltar) }
            Spacer(minLength: 12)
            VStack(spacing: 22) {
                Logo(largura: 96)
                VStack(spacing: 8) {
                    Text(obrigatorio ? "Entre na sua conta" : "Entrar ou criar conta").modifier(Titulo()).font(.title.bold())
                    Text(obrigatorio ? "Seus dados deste iPhone serão guardados nela." : "Guarde seu progresso e acesse de qualquer aparelho.")
                        .modifier(Apoio()).multilineTextAlignment(.center)
                }
                VStack(spacing: 0) {
                    ForEach(Array([("icloud", "Dados guardados com segurança"),
                                   ("iphone", "Acesso em qualquer aparelho"),
                                   ("lock", "Só você vê o que é seu")].enumerated()), id: \.offset) { i, item in
                        if i > 0 { Divider().overlay(Color.linha).padding(.leading, 46) }
                        HStack(spacing: 12) {
                            Selo(icone: item.0)
                            Text(item.1).font(.subheadline).foregroundStyle(Color.texto)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 11)
                    }
                }
                .padding(.horizontal, 14)
                .fundoCartao(20)
            }
            .padding(.horizontal, 24)
            Spacer(minLength: 12)
            VStack(spacing: 12) {
                aceite
                if let erro { AvisoAmbar(texto: erro) }
                BotaoProvedor(icone: "applelogo", titulo: "Continuar com a Apple", estilo: .apple) { entrarApple() }
                    .disabled(ocupado)
                if Configuracao.googleAtivo {
                    BotaoProvedor(icone: "globe", titulo: "Continuar com o Google") { exigirAceite { } }
                }
                BotaoProvedor(icone: "envelope", titulo: "Continuar com e-mail") { exigirAceite { ir(.email) } }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }

    private var aceite: some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                conta.aceiteMarcado.toggle()
                if conta.aceiteMarcado { erro = nil }
            } label: {
                Image(systemName: conta.aceiteMarcado ? "checkmark.square.fill" : "square")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(conta.aceiteMarcado ? Color.destaque : Color.apagado)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Li e concordo com os Termos de Uso e a Política de Privacidade")
            .accessibilityValue(conta.aceiteMarcado ? "marcado" : "desmarcado")
            Text(aceiteTexto)
                .font(.footnote)
                .foregroundStyle(Color.apagado)
                .padding(.top, 12)
                .environment(\.openURL, OpenURLAction { url in
                    origemDoc = .entrar
                    etapa = url.host == "termos" ? .termos : .privacidade
                    return .handled
                })
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var aceiteTexto: AttributedString {
        var t = AttributedString("Li e concordo com os Termos de Uso e a Política de Privacidade")
        for (trecho, alvo) in [("Termos de Uso", "termos"), ("Política de Privacidade", "privacidade")] {
            if let r = t.range(of: trecho) {
                t[r].link = URL(string: "limiar-doc://\(alvo)")
                t[r].foregroundColor = Color.destaque
                t[r].font = .footnote.weight(.semibold)
            }
        }
        return t
    }

    private func exigirAceite(_ acao: () -> Void) {
        guard conta.aceiteMarcado else {
            erro = "Aceite os termos para continuar."
            return
        }
        erro = nil
        acao()
    }

    private func entrarApple() {
        exigirAceite {
            ocupado = true
            Task {
                let falha = await conta.entrarComApple()
                ocupado = false
                if let falha { mostrar(falha) } else if conta.entrouAgora { etapa = .preparando }
            }
        }
    }

    private func mostrar(_ falha: ErroAuth) {
        if falha == .semConexao, conta.sessao == nil, etapa == .entrar {
            etapa = .semConexao
        } else {
            erro = Conta.texto(falha)
        }
    }

    // MARK: e-mail (entrar e criar)

    private var telaEmail: some View {
        VStack(spacing: 0) {
            Voltar { ir(.entrar) }
            ScrollView {
                VStack(spacing: 16) {
                    Cabeca(titulo: criando ? "Criar conta" : "Entrar com e-mail",
                           texto: criando ? "Enviaremos um código para confirmar seu e-mail." : "Informe seu e-mail e sua senha.")
                    abas
                    VStack(spacing: 10) {
                        CampoConta(titulo: "E-mail", texto: $email, teclado: .emailAddress, contentType: .emailAddress)
                        CampoConta(titulo: "Senha", texto: $senha, segredo: true,
                                   contentType: criando ? .newPassword : .password)
                        if criando {
                            CampoConta(titulo: "Repetir senha", texto: $senha2, segredo: true, contentType: .newPassword)
                        }
                    }
                    if let erro { AvisoAmbar(texto: erro) }
                    BotaoPrincipal(titulo: ocupado ? "Aguarde…" : (criando ? "Criar conta" : "Entrar"), acao: enviarEmail)
                        .disabled(ocupado)
                    if !criando {
                        Button("Esqueci a senha") { ir(.recuperar) }
                            .modifier(Link2())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var abas: some View {
        HStack(spacing: 4) {
            ForEach([false, true], id: \.self) { criar in
                Button {
                    criando = criar
                    erro = nil
                } label: {
                    Text(criar ? "Criar conta" : "Entrar")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(criando == criar ? Color.sobreDestaque : Color.apagado)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(criando == criar ? Color.destaque : .clear, in: Capsule())
                }
                .accessibilityAddTraits(criando == criar ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Color.cartao, in: Capsule())
        .overlay(Capsule().stroke(Color.linha, lineWidth: 1))
    }

    private func enviarEmail() {
        guard email.contains("@"), email.contains(".") else { erro = "Informe um e-mail válido."; return }
        if criando {
            guard senha.count >= 8 else { erro = "Use pelo menos 8 caracteres."; return }
            guard senha == senha2 else { erro = "As senhas não são iguais."; return }
        } else {
            guard !senha.isEmpty else { erro = "Informe sua senha."; return }
        }
        erro = nil
        ocupado = true
        Task {
            let falha = criando ? await conta.criarConta(email: email, senha: senha)
                                : await conta.entrar(email: email, senha: senha)
            ocupado = false
            if let falha {
                if falha == .emailNaoConfirmado {
                    _ = await conta.reenviar(email: email)
                    tipoCodigo = .cadastro
                    ir(.codigo)
                } else {
                    erro = Conta.texto(falha)
                }
            } else if conta.entrouAgora {
                etapa = .preparando
            } else {
                tipoCodigo = .cadastro
                ir(.codigo)
            }
        }
    }

    // MARK: código

    private var telaCodigo: some View {
        VStack(spacing: 0) {
            Voltar { ir(tipoCodigo == .cadastro ? .email : .recuperar) }
            ScrollView {
                VStack(spacing: 16) {
                    Medalha(icone: "envelope").padding(.top, 8)
                    Text("Digite o código").modifier(Titulo()).font(.title.bold())
                    Text("Enviamos um código de 6 dígitos para \(email).")
                        .modifier(Apoio()).multilineTextAlignment(.center)
                    TextField("000000", text: $codigo)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 32, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color.texto)
                        .modifier(Caixa())
                        .onChange(of: codigo) { _, novo in
                            let digitos = String(novo.filter(\.isNumber).prefix(6))
                            if digitos != novo { codigo = digitos }
                        }
                    if let erro { AvisoAmbar(texto: erro) }
                    Text("Não recebeu? Confira o spam ou reenvie o código.")
                        .font(.footnote).foregroundStyle(Color.apagado).multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
            }
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: ocupado ? "Aguarde…" : "Confirmar", acao: confirmarCodigo).disabled(ocupado)
                Button("Reenviar código", action: reenviarCodigo).modifier(Link2())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
    }

    private func confirmarCodigo() {
        guard codigo.count == 6 else { erro = "Digite os 6 dígitos."; return }
        erro = nil
        ocupado = true
        Task {
            let falha = await conta.confirmar(email: email, codigo: codigo, tipo: tipoCodigo)
            ocupado = false
            if let falha {
                erro = Conta.texto(falha)
            } else {
                codigo = ""
                if tipoCodigo == .recuperacao { senha = ""; senha2 = ""; ir(.novaSenha) } else { etapa = .preparando }
            }
        }
    }

    private func reenviarCodigo() {
        Task {
            let falha = tipoCodigo == .cadastro ? await conta.reenviar(email: email) : await conta.recuperar(email: email)
            erro = falha.map(Conta.texto)
        }
    }

    // MARK: recuperar e nova senha

    private var telaRecuperar: some View {
        VStack(spacing: 0) {
            Voltar { ir(.entrar) }
            ScrollView {
                VStack(spacing: 16) {
                    Medalha(icone: "lock").padding(.top, 8)
                    Text("Recuperar senha").modifier(Titulo()).font(.title.bold())
                    Text("Informe o e-mail da conta. Enviaremos um código para redefinir a senha.")
                        .modifier(Apoio()).multilineTextAlignment(.center)
                    CampoConta(titulo: "E-mail", texto: $email, teclado: .emailAddress, contentType: .emailAddress)
                    if let erro { AvisoAmbar(texto: erro) }
                }
                .padding(.horizontal, 24)
            }
            BotaoPrincipal(titulo: ocupado ? "Aguarde…" : "Enviar código") {
                guard email.contains("@") else { erro = "Informe um e-mail válido."; return }
                erro = nil
                ocupado = true
                Task {
                    let falha = await conta.recuperar(email: email)
                    ocupado = false
                    if let falha { erro = Conta.texto(falha) } else { tipoCodigo = .recuperacao; ir(.codigo) }
                }
            }
            .disabled(ocupado)
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
    }

    private var telaNovaSenha: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 60)
            ScrollView {
                VStack(spacing: 16) {
                    Cabeca(titulo: "Nova senha", texto: "Use pelo menos 8 caracteres.")
                    VStack(spacing: 10) {
                        CampoConta(titulo: "Nova senha", texto: $senha, segredo: true, contentType: .newPassword)
                        CampoConta(titulo: "Repetir senha", texto: $senha2, segredo: true, contentType: .newPassword)
                    }
                    if let erro { AvisoAmbar(texto: erro) }
                    BotaoPrincipal(titulo: ocupado ? "Aguarde…" : "Salvar senha") {
                        guard senha.count >= 8 else { erro = "Use pelo menos 8 caracteres."; return }
                        guard senha == senha2 else { erro = "As senhas não são iguais."; return }
                        erro = nil
                        ocupado = true
                        Task {
                            let falha = await conta.definirSenha(senha)
                            ocupado = false
                            if let falha { erro = Conta.texto(falha) } else { etapa = .preparando }
                        }
                    }
                    .disabled(ocupado)
                }
                .padding(.horizontal, 24)
            }
        }
    }

    // MARK: preparando e sem conexão

    private var preparando: some View {
        VStack(spacing: 22) {
            Spacer()
            Logo(largura: 110)
            Text("Guardando seus dados").modifier(Titulo()).font(.title.bold())
            if let motivo = falhaSync {
                VStack(spacing: 12) {
                    AvisoAmbar(texto: "Não deu para guardar e carregar seus dados. \(motivo)")
                    BotaoPrincipal(titulo: "Tentar de novo") { falhaSync = nil; tentativa += 1 }
                }
                .padding(.horizontal, 24)
            } else {
                Text("Isso leva alguns segundos.").modifier(Apoio())
                ProgressView().tint(Color.destaque)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .task(id: tentativa) {
            await conta.registrarAceites()
            var ok = false
            var tentativas = 0
            while tentativas < 6 {
                ok = await loja.sincronizar(conta: conta)
                if ok { break }
                // Falta a chave: a tela de digitar está por cima; espera a pessoa resolver e tenta de novo.
                if loja.precisaChave {
                    while loja.precisaChave { try? await Task.sleep(for: .seconds(1)) }
                    continue
                }
                if !loja.sincronizando && loja.erroSync != nil { break }
                tentativas += 1
                try? await Task.sleep(for: .seconds(1))
            }
            guard ok else {
                falhaSync = loja.erroSync ?? "Tente de novo."
                return
            }
            try? await Task.sleep(for: .milliseconds(600))
            concluir()
        }
    }

    private var semConexao: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 16) {
                Medalha(icone: "wifi.slash")
                Text("Sem conexão").modifier(Titulo()).font(.title.bold())
                Text("O primeiro acesso precisa de internet. Depois, o app também funciona sem conexão.")
                    .modifier(Apoio()).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            Spacer()
            BotaoPrincipal(titulo: "Tentar de novo") { ir(.entrar) }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
    }
}

// MARK: Termos e Política (resumos provisórios)

enum Documento {
    case termos, privacidade

    var titulo: String { self == .termos ? "Termos de Uso" : "Política de Privacidade" }

    var pontos: [(String, String)] {
        switch self {
        case .termos: [
            ("O que é o Limiar", "Um app de apoio para acompanhar hábitos e atravessar momentos de vontade. Não substitui acompanhamento profissional."),
            ("Sua conta", "Você é responsável por manter o acesso à sua conta em segurança."),
            ("O que você registra", "Seus registros são seus. Você pode exportar e excluir quando quiser."),
            ("Mudanças", "Se os termos mudarem, pedimos um novo aceite antes de continuar."),
        ]
        case .privacidade: [
            ("Dados que guardamos", "O que você registra no app (contadores, anotações, humor, planos e escolhas) e o e-mail da conta."),
            ("Para que usamos", "Somente para o app funcionar e sincronizar entre os seus aparelhos."),
            ("Quem tem acesso", "Só você. Não vendemos nem compartilhamos seus dados."),
            ("Seus direitos", "Exportar, corrigir e excluir seus dados e sua conta, dentro do app."),
        ]
        }
    }
}

struct DocumentoView: View {
    let tipo: Documento
    var aceitoEm: Date?
    let voltar: () -> Void

    private var cabecalho: String {
        guard tipo == .termos, let aceitoEm else { return "Resumo provisório" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "dd/MM/yyyy"
        return "Resumo provisório · aceito em \(f.string(from: aceitoEm))"
    }

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: tipo.titulo, voltar: voltar)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(cabecalho).font(.footnote).foregroundStyle(Color.apagado).padding(.leading, 4)
                    ForEach(Array(tipo.pontos.enumerated()), id: \.offset) { _, ponto in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ponto.0).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                            Text(ponto.1).modifier(Apoio())
                        }
                        .modifier(Caixa())
                    }
                }
                .padding(18)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto(voltar)
    }
}

// MARK: conta já aberta

/// Ponto de entrada de Ajustes: quem não está na conta vê o fluxo de entrada; quem está vê a conta.
struct ContaRaiz: View {
    @EnvironmentObject private var conta: Conta
    @EnvironmentObject private var nav: Navegador
    @State private var emFluxo = false
    @State private var iniciou = false

    var body: some View {
        Group {
            if emFluxo {
                ContaFlow(voltar: { nav.fluxo = nil }, concluir: { nav.fluxo = nil })
            } else {
                MinhaContaView()
            }
        }
        .onAppear {
            guard !iniciou else { return }
            iniciou = true
            emFluxo = Configuracao.contaDisponivel && conta.sessao == nil
        }
    }
}

struct MinhaContaView: View {
    private enum Sub { case nenhum, termos, privacidade, sair, excluir }

    @EnvironmentObject private var conta: Conta
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var sub = Sub.nenhum
    @State private var saindo = false
    @State private var avisoSair: String?
    @State private var excluindo = false
    @State private var avisoExcluir: String?
    @ObservedObject private var guarda = GuardaChave.atual

    var body: some View {
        switch sub {
        case .nenhum: principal
        case .termos: DocumentoView(tipo: .termos, aceitoEm: conta.aceitoEm) { sub = .nenhum }
        case .privacidade: DocumentoView(tipo: .privacidade) { sub = .nenhum }
        case .sair: sair
        case .excluir: excluir
        }
    }

    private var ultimaSync: String {
        guard let d = loja.ultimaSincronizacao else { return "Ainda não" }
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.unitsStyle = .full
        return Date().timeIntervalSince(d) < 60 ? "Agora" : f.localizedString(for: d, relativeTo: Date())
    }

    private var principal: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Conta e dados") { nav.fluxo = nil }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if conta.sessao != nil {
                        Cartao {
                            HStack(spacing: 12) {
                                Selo(icone: "envelope")
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Entrou com").font(.subheadline).foregroundStyle(Color.texto)
                                    Text(conta.email.isEmpty ? "\(conta.provedor) · e-mail oculto" : "\(conta.provedor) · \(conta.email)")
                                        .font(.footnote).foregroundStyle(Color.apagado)
                                        .lineLimit(1).truncationMode(.middle)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 11)
                            .accessibilityElement(children: .combine)
                            Divider().overlay(Color.linha)
                            Linha(icone: "icloud", nome: "Última sincronização", valor: ultimaSync)
                        }
                        if let erro = loja.erroSync {
                            AvisoAmbar(texto: "Última tentativa não terminou. \(erro)")
                        }
                    }
                    titulo("Seus dados")
                    Cartao {
                        if conta.sessao != nil {
                            toque("lock", "Chave de recuperação", valor: guarda.guardada ? nil : "Guardar") { nav.fluxo = .chave }
                            Divider().overlay(Color.linha)
                        }
                        toque("square.and.arrow.up", "Exportar meus dados") { nav.fluxo = .exportar }
                        Divider().overlay(Color.linha)
                        toque("square.and.arrow.down", "Importar backup") { nav.fluxo = .importar }
                    }
                    if conta.sessao != nil {
                        Cartao {
                            toque("doc.text", "Termos de Uso") { sub = .termos }
                            Divider().overlay(Color.linha)
                            toque("lock", "Política de Privacidade") { sub = .privacidade }
                        }
                        Cartao {
                            toque("rectangle.portrait.and.arrow.right", "Sair da conta") { sub = .sair }
                            Divider().overlay(Color.linha)
                            toque("trash", "Excluir conta e dados") { sub = .excluir }
                        }
                    }
                }
                .padding(18)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto { nav.fluxo = nil }
    }

    private func titulo(_ texto: String) -> some View {
        Text(texto).font(.caption.weight(.semibold)).foregroundStyle(Color.apagado).padding(.leading, 14)
    }

    /// Só sai depois de guardar tudo na conta; sem internet, não tira nada do aparelho.
    private func sairDaConta() {
        saindo = true
        avisoSair = nil
        Task {
            let ok = await loja.sincronizar(conta: conta)
            guard ok, loja.pendentesNaConta == 0 else {
                saindo = false
                avisoSair = "Não deu para guardar seus dados agora. Conecte-se e tente de novo."
                return
            }
            await conta.sair()
            loja.limparAparelho()
            conta.encerrou()
            nav.fluxo = nil
            nav.aba = .inicio
        }
    }

    /// Só limpa o aparelho e volta às Boas-vindas depois que o servidor confirma. Se falhar, nada é apagado.
    private func excluirConta() {
        excluindo = true
        avisoExcluir = nil
        Task {
            if await conta.excluirConta() != nil {
                excluindo = false
                avisoExcluir = "Não deu para excluir agora. Confira a conexão. Nada foi apagado."
                return
            }
            loja.limparAparelho()
            conta.encerrou()
            nav.fluxo = nil
            nav.aba = .inicio
            loja.avisar("Conta excluída.", ofensiva: false)
        }
    }

    private func toque(_ icone: String, _ nome: String, valor: String? = nil, _ acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                Selo(icone: icone)
                Text(nome).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                Spacer()
                if let valor { Text(valor).font(.footnote).foregroundStyle(Color.apagado) }
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.apagado)
            }
            .frame(minHeight: 50)
        }
    }

    private var sair: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 14) {
                Medalha(icone: "rectangle.portrait.and.arrow.right")
                Text("Sair da conta?").modifier(Titulo()).font(.title.bold())
                Text("Os dados deste iPhone serão removidos. Eles continuam na sua conta e voltam quando você entrar de novo.")
                    .modifier(Apoio()).multilineTextAlignment(.center)
                Text("Sua chave de recuperação está guardada?")
                    .font(.footnote).foregroundStyle(Color.apagado).multilineTextAlignment(.center)
                Button("Ver minha chave") { nav.fluxo = .chave }.modifier(Link2())
                if let avisoSair { AvisoAmbar(texto: avisoSair) }
            }
            .padding(.horizontal, 24)
            Spacer()
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: "Continuar logado") { sub = .nenhum }
                Button(saindo ? "Guardando seus dados…" : "Sair") { sairDaConta() }
                    .modifier(Link2())
                    .disabled(saindo)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto { sub = .nenhum }
    }

    private var excluir: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 14) {
                Medalha(icone: "trash")
                Text("Excluir conta?").modifier(Titulo()).font(.title.bold())
                Text("Sua conta e seus registros serão apagados, também deste iPhone. Esta ação é permanente.")
                    .modifier(Apoio()).multilineTextAlignment(.center)
                Text("Quer uma cópia? Exporte antes, em Conta e dados.")
                    .font(.footnote).foregroundStyle(Color.apagado).multilineTextAlignment(.center)
                Text("Sua chave de recuperação está guardada?")
                    .font(.footnote).foregroundStyle(Color.apagado).multilineTextAlignment(.center)
                Button("Ver minha chave") { nav.fluxo = .chave }.modifier(Link2())
                if let avisoExcluir { AvisoAmbar(texto: avisoExcluir) }
            }
            .padding(.horizontal, 24)
            Spacer()
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: "Manter minha conta") { sub = .nenhum }
                Button(excluindo ? "Excluindo conta…" : "Excluir minha conta") { excluirConta() }
                    .modifier(Link2())
                    .disabled(excluindo)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.fundo.ignoresSafeArea())
        .voltarComGesto { if !excluindo { sub = .nenhum } }
    }
}
