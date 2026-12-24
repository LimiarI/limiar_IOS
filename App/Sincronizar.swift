import Foundation

/// Ponte entre `Dados` (o que o app usa) e `DadosSync` (o que vai para a conta).
/// O que é só deste aparelho (Face ID, hábito em tela, convite do dia) não passa por aqui.
extension Dados {
    var paraSincronizar: DadosSync {
        var s = DadosSync()
        s.habitos = habitos
        s.motivos = motivos
        s.horarios = horarios
        s.gatilhos = gatilhos
        s.seProprio = seProprio
        s.entaoProprio = entaoProprio
        s.guiaConcluido = guiaConcluido
        s.habitoOutro = habitoOutro
        s.motivoProprio = motivoProprio
        s.alivio = alivio
        s.nomePessoa = nomePessoa
        s.nomeDiscreto = nomeDiscreto
        s.contatoNome = contatoNome
        s.contatoFone = contatoFone
        s.tema = tema
        s.luz = luz
        s.avisoBoas = avisoBoas
        s.avisoFrase = avisoFrase
        s.textoDiscreto = textoDiscreto
        s.avisoPadrao = avisoPadrao
        s.boasExtras = boasExtras
        s.boasOcultas = boasOcultas
        s.contagens = contagens
        s.registros = registros
        s.planos = planos
        s.ondas = ondas
        s.sos = sos
        s.diasAtivos = diasAtivos
        s.diasRespirados = diasRespirados
        s.planoFeito = planoFeito
        s.humor = humor
        s.boas = boas
        s.alivioUsado = alivioUsado
        s.marcoCelebrado = marcoCelebrado
        return s
    }

    /// Traz de volta o que veio da conta, sem tocar no que é só deste aparelho.
    mutating func aplicar(_ s: DadosSync) {
        habitos = s.habitos
        motivos = s.motivos
        horarios = s.horarios
        gatilhos = s.gatilhos
        seProprio = s.seProprio
        entaoProprio = s.entaoProprio
        guiaConcluido = s.guiaConcluido
        habitoOutro = s.habitoOutro
        motivoProprio = s.motivoProprio
        alivio = s.alivio
        nomePessoa = s.nomePessoa
        nomeDiscreto = s.nomeDiscreto
        contatoNome = s.contatoNome
        contatoFone = s.contatoFone
        tema = s.tema
        luz = s.luz
        avisoBoas = s.avisoBoas
        avisoFrase = s.avisoFrase
        textoDiscreto = s.textoDiscreto
        avisoPadrao = s.avisoPadrao
        boasExtras = s.boasExtras
        boasOcultas = s.boasOcultas
        contagens = s.contagens
        registros = s.registros
        planos = s.planos
        ondas = s.ondas
        sos = s.sos
        diasAtivos = s.diasAtivos
        diasRespirados = s.diasRespirados
        planoFeito = s.planoFeito
        humor = s.humor
        boas = s.boas
        alivioUsado = s.alivioUsado
        marcoCelebrado = s.marcoCelebrado
    }
}

/// A fila do aparelho: guarda o que mudou e ainda não foi para a conta.
/// Sem internet nada se perde, a fila só cresce. Por enquanto só anota; o envio vem com o servidor.
final class Sincronizador {
    private(set) var estado: EstadoSync
    let dispositivo: String
    private let arquivo: URL

    init() {
        let pasta = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
        arquivo = pasta.appendingPathComponent("limiar-sync.json")
        if let bytes = try? Data(contentsOf: arquivo),
           let lido = try? JSONDecoder().decode(EstadoSync.self, from: bytes) {
            estado = lido
        } else {
            estado = EstadoSync()
        }
        let chave = "limiar.dispositivo"
        if let id = UserDefaults.standard.string(forKey: chave) {
            dispositivo = id
        } else {
            let novo = UUID().uuidString
            UserDefaults.standard.set(novo, forKey: chave)
            dispositivo = novo
        }
    }

    /// Compara os dados de agora com o que já estava anotado e guarda só a diferença.
    func registrar(_ dados: Dados) {
        let antes = estado
        // Milissegundos exatos: é assim que a data viaja para o servidor.
        let agora = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 * 1000).rounded() / 1000)
        Sincronia.registrar(dados.paraSincronizar.itens(), em: &estado, agora: agora, dispositivo: dispositivo)
        guard estado != antes else { return }
        gravar()
    }

    var pendentes: Int { Sincronia.pendentes(estado).count }
    var cifrado: Bool { estado.cifrado == true }
    var nomesConhecidos: [String] { Array(estado.itens.keys) }

    func marcarCifrado() {
        estado.cifrado = true
        gravar()
    }

    /// O servidor não tem mais (ou nunca teve) o que este aparelho "já enviou": tudo volta para a fila.
    func reenviarTudo() {
        estado.enviados = [:]
        gravar()
    }

    /// "Começar de novo": a conta no servidor está vazia, então este aparelho recomeça o envio e a leitura.
    func recomecarEnvio() {
        estado.enviados = [:]
        estado.cursor = nil
        estado.cifrado = nil
        gravar()
    }
    var ultima: Date? { estado.ultima }

    /// Primeira vez com esta conta neste aparelho: o que foi "enviado" para outra conta não vale.
    func entrarNaConta(_ usuario: String) {
        guard estado.usuario != usuario else { return }
        estado.usuario = usuario
        estado.enviados = [:]
        estado.cursor = nil
        estado.ultima = nil
        estado.cifrado = nil
        gravar()
    }

    /// De onde baixar. Volta 2 minutos para não perder o que chegou ao servidor fora de ordem.
    var cursorComFolga: Date? { estado.cursor.map { $0.addingTimeInterval(-120) } }

    /// Junta o que veio da conta. Aparelho recém-instalado (só valores de fábrica) adota a conta inteira,
    /// para o vazio deste aparelho não sobrescrever o que já existe lá.
    /// Devolve verdadeiro se os dados do app precisam ser refeitos.
    func receber(_ itens: [ItemSync], ultimo: Date?, aparelhoNovo: Bool) -> Bool {
        if aparelhoNovo, !itens.isEmpty, estado.enviados.isEmpty { estado.itens = [:] }
        let mudou = Sincronia.mesclar(itens, em: &estado)
        if let ultimo { estado.cursor = max(estado.cursor ?? ultimo, ultimo) }
        gravar()
        return !mudou.isEmpty
    }

    var dadosDoEstado: DadosSync { DadosSync(itens: Sincronia.retrato(estado)) }

    func proximoLote() -> [ItemSync] {
        Array(Sincronia.pendentes(estado).prefix(ServidorItens.tamanhoLote))
    }

    func confirmar(_ lote: [ItemSync]) {
        Sincronia.confirmar(lote, em: &estado)
        gravar()
    }

    func concluiu() {
        estado.ultima = Date()
        gravar()
    }

    /// Esquece tudo o que era desta conta neste aparelho (ao sair). Não gera "apagado" para a conta.
    func zerar() {
        estado = EstadoSync()
        gravar()
    }

    private func gravar() {
        guard let bytes = try? JSONEncoder().encode(estado) else { return }
        try? bytes.write(to: arquivo, options: .atomic)
    }
}
