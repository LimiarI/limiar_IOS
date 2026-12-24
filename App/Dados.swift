import Foundation
import WidgetKit

/// Tudo o que a pessoa escolhe fica só no aparelho (UserDefaults).
struct Dados: Codable, Equatable {
    var habitos: [String] = []
    var motivos: [String] = []
    var horarios: [String] = []
    var gatilhos: [String] = []
    var seProprio: String?
    var entaoProprio: String?
    var faceID = false
    var guiaConcluido = false
    // Campos novos são opcionais para os dados já salvos continuarem abrindo.
    var contagens: [String: Contagem]?
    var habitoAtual: String?
    var ondas: [Date]?
    var registros: [Registro]?
    var planos: [Plano]?
    var diasAtivos: Set<String>?
    var humor: [String: Int]?
    var boas: [String: [String]]?
    var boasExtras: [String]?
    var diasRespirados: Set<String>?
    var alivio: [String]?
    var tema: String?
    var luz: String?
    var nomeDiscreto: Bool?
    var avisoBoas: Bool?
    var avisoFrase: Bool?
    var textoDiscreto: Bool?
    var boasOcultas: [String]?
    var planoFeito: Set<String>?
    var alivioUsado: [String: [String]]?
    var sos: [Date]?
    var habitoOutro: String?
    var motivoProprio: String?
    var contatoNome: String?
    var contatoFone: String?
    var marcoCelebrado: [String: Double]?
    /// Meta cujo confete já caiu, por hábito. Só neste aparelho: o confete cai uma vez por meta.
    var confeteVisto: [String: Double]?
    var avisoPadrao: Bool?
    /// Faixa em que a sugestão de plano foi dispensada hoje ("aaaa-mm-dd|faixa").
    var conviteDispensado: String?
    /// Para sincronizar no futuro: versão do formato e o que foi apagado.
    var versao: Int?
    var apagados: [String: Date]?
    /// Como a pessoa quer ser chamada (opcional). Só aparece em momentos sensíveis.
    var nomePessoa: String?

    /// Até 12 letras, o nome inteiro; maior que isso, só a primeira palavra.
    /// Vazio com "Modo discreto" ligado ou quando a pessoa não informou.
    var saudacao: String? {
        guard nomeDiscreto != true else { return nil }
        let bruto = (nomePessoa ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bruto.isEmpty else { return nil }
        if bruto.count <= 12 { return bruto }
        return bruto.split(whereSeparator: \.isWhitespace).first.map(String.init)
    }

    /// ", Ana" ou vazio, para encaixar no fim de uma frase que também lê bem sem nome.
    var sufixoNome: String { saudacao.map { ", " + $0 } ?? "" }

    mutating func alternarAlivio(_ nome: String) { alivio = Dados.alternado(nome, em: alivio) }

    private static func alternado(_ nome: String, em lista: [String]?) -> [String] {
        var nova = lista ?? []
        if let i = nova.firstIndex(of: nome) { nova.remove(at: i) } else { nova.append(nome) }
        return nova
    }

    /// Hábito novo ganha a própria contagem; o que saiu guarda o histórico.
    mutating func completarContagens(em agora: Date) {
        guard contagens != nil else { return }
        for nome in habitosAtivos where contagens?[nome] == nil {
            contagens?[nome] = Contagem(inicio: agora)
        }
    }

    /// As quatro ações dos "Mais 5 minutos": primeiro as escolhidas.
    var acoesDeAlivio: [Opcao] {
        let escolhidas = (alivio?.isEmpty == false) ? alivio! : ["Respirar", "Mudar de cômodo"]
        let primeiro = Opcoes.alivio.filter { escolhidas.contains($0.nome) }
        // Depois das escolhidas, as que a pessoa mais marcou nos dias anteriores.
        // Hoje fica de fora, para os botões não mudarem de lugar enquanto são marcados.
        let usos = (alivioUsado ?? [:]).filter { $0.key != Dia.chave(Date()) }.values.flatMap { $0 }.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        let resto = Opcoes.alivio.filter { !escolhidas.contains($0.nome) }
            .enumerated()
            .sorted { (usos[$0.element.nome] ?? 0, -$0.offset) > (usos[$1.element.nome] ?? 0, -$1.offset) }
            .map(\.element)
        return Array((primeiro + resto).prefix(4))
    }

    /// Qualquer participação conta para a ofensiva.
    mutating func participar(em data: Date = Date()) {
        var dias = diasAtivos ?? []
        dias.insert(Dia.chave(data))
        diasAtivos = dias
    }

    mutating func anotarHumor(_ nivel: Int) {
        var mapa = humor ?? [:]
        mapa[Dia.chave(Date())] = nivel
        humor = mapa
        participar()
    }

    func boasDeHoje() -> [String] { boas?[Dia.chave(Date())] ?? [] }

    mutating func alternarBoa(_ nome: String) {
        var hoje = boasDeHoje()
        if let i = hoje.firstIndex(of: nome) {
            hoje.remove(at: i)
        } else {
            hoje.append(nome)
            participar()
        }
        var mapa = boas ?? [:]
        mapa[Dia.chave(Date())] = hoje
        boas = mapa
    }

    mutating func adicionarBoa(_ texto: String) {
        let nome = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        let existentes = Opcoes.boas.map(\.nome) + (boasExtras ?? [])
        guard !nome.isEmpty else { return }
        if !existentes.contains(nome) { boasExtras = (boasExtras ?? []) + [nome] }
        boasOcultas?.removeAll { $0 == nome }
        if !boasDeHoje().contains(nome) { alternarBoa(nome) }
    }

    mutating func respirar() {
        var dias = diasRespirados ?? []
        dias.insert(Dia.chave(Date()))
        diasRespirados = dias
        participar()
    }

    /// Bons hábitos à vista: os padrão que não foram ocultados e os da pessoa.
    var boasVisiveis: [Opcao] {
        let todas = Opcoes.boas + (boasExtras ?? []).map { Opcao(nome: $0, icone: "star") }
        return todas.filter { boasOcultas?.contains($0.nome) != true }
    }

    mutating func alternarOculta(_ nome: String) { boasOcultas = Dados.alternado(nome, em: boasOcultas) }

    /// Sai da lista; os dias em que foi marcado continuam no calendário.
    mutating func removerBoa(_ nome: String) { boasExtras?.removeAll { $0 == nome } }

    mutating func marcarPlanoFeito(_ feito: Bool) {
        var dias = planoFeito ?? []
        if feito { dias.insert(Dia.chave(Date())); participar() } else { dias.remove(Dia.chave(Date())) }
        planoFeito = dias
    }

    mutating func alternarAlivioUsado(_ nome: String) {
        var mapa = alivioUsado ?? [:]
        mapa[Dia.chave(Date())] = Dados.alternado(nome, em: mapa[Dia.chave(Date())])
        alivioUsado = mapa
    }

    func ofensiva() -> Ofensiva { Ofensiva(ativos: diasAtivos ?? [], hoje: Date()) }

    /// Humor, bom hábito e respiração de hoje.
    func missoes() -> [Bool] {
        let hoje = Dia.chave(Date())
        return [humor?[hoje] != nil, !boasDeHoje().isEmpty, diasRespirados?.contains(hoje) == true]
    }

    mutating func abrirSOS(em data: Date = Date()) { sos = (sos ?? []) + [data] }

    mutating func registrarOnda(em data: Date, antes: Int?, depois: Int?, ajudou: [String]) -> Registro {
        participar(em: data)
        ondas = (ondas ?? []) + [data]
        let registro = Registro(data: data, tipo: .vitoria, habito: habitoEmTela, antes: antes, depois: depois,
                                ajudou: ajudou.isEmpty ? nil : ajudou)
        registros = (registros ?? []) + [registro]
        return registro
    }

    mutating func medirDepois(_ nivel: Int, em id: UUID) {
        if let i = registros?.firstIndex(where: { $0.id == id }) { registros?[i].depois = nivel }
    }

    /// O que a pessoa escreveu numa vontade vencida e o que foi seguido de queda da vontade, só do hábito em tela.
    var jaFuncionou: (frase: String?, acoes: [String]) {
        let vitorias = registrosDoHabito.filter { $0.tipo == .vitoria }.sorted { $0.data < $1.data }
        return (vitorias.last { !$0.pensamento.isEmpty }?.pensamento, Contexto.ranking(vitorias))
    }

    /// O que o histórico diz sobre o momento de agora.
    func contexto(em agora: Date = Date()) -> Contexto {
        Contexto(registros: registros ?? [], habito: habitoEmTela, faixa: Faixa.de(agora), agora: agora)
    }

    /// A pessoa declarou ter vencido a vontade, sem passar pelo SOS.
    mutating func venci(_ registro: Registro) {
        var r = registro
        r.tipo = .vitoria
        r.atualizado = Date()
        participar(em: r.data)
        if registros?.contains(where: { $0.id == r.id }) != true { ondas = (ondas ?? []) + [r.data] }
        salvar(r)
    }

    var revisaoSemanal: [String] {
        Revisao.linhas(registros: registros ?? [], habito: habitoEmTela, agora: Date())
    }

    /// Horários (nomes dos lembretes) em que os registros mostram momentos difíceis.
    var horariosDosRegistros: [String] {
        Contexto.frequentes(registros: registros ?? [], habito: habitoEmTela).map(\.nome)
    }

    /// Convite a criar um plano, enquanto não houver um para esta parte do dia.
    func convitePlano(em agora: Date = Date()) -> String? {
        let ctx = contexto(em: agora)
        guard let texto = ctx.convitePlano() else { return nil }
        if planosAtivos.contains(where: { $0.se.lowercased().contains(ctx.faixa.chave) }) { return nil }
        if conviteDispensado == "\(Dia.chave(agora))|\(ctx.faixa.nome)" { return nil }
        return texto
    }

    mutating func dispensarConvite(em agora: Date = Date()) {
        conviteDispensado = "\(Dia.chave(agora))|\(Faixa.de(agora).nome)"
    }

    /// O último pensamento que a pessoa já respondeu.
    var pensamentoRespondido: (pensamento: String, resposta: String)? {
        let ultimo = registrosDoHabito.filter { !$0.pensamento.isEmpty && ($0.resposta ?? "").isEmpty == false }
            .max { $0.data < $1.data }
        return ultimo.map { ($0.pensamento, $0.resposta ?? "") }
    }

    func semana(em agora: Date = Date()) -> Semana {
        Semana(registros: registros ?? [], sos: sos ?? [],
               diasBons: Set((boas ?? [:]).filter { !$0.value.isEmpty }.keys), agora: agora)
    }

    /// Registros do hábito em tela. Hábitos diferentes não se misturam.
    var registrosDoHabito: [Registro] {
        (registros ?? []).filter { $0.habito == habitoEmTela }
    }

    /// Plano sugerido pelo horário que mais se repete nas anotações, ou em branco.
    var planoDoPadrao: Plano {
        guard let faixa = Contexto.maisFrequente(registros: registros ?? [], habito: habitoEmTela) else {
            return Plano(se: "", entao: "")
        }
        let sentimentos = registrosDoHabito.filter { Faixa.de($0.data) == faixa }.flatMap(\.emocao)
        let comum = Dictionary(grouping: sentimentos, by: { $0 })
            .max { ($0.value.count, $1.key) < ($1.value.count, $0.key) }?.key
        let sentimento = comum.map { " e eu sentir \($0.lowercased())" } ?? ""
        return Plano(se: "for \(faixa.quando)\(sentimento)", entao: entaoSugerido)
    }

    /// "Outro" aparece com o nome que a pessoa deu.
    func nome(de habito: String) -> String {
        let proprio = habitoOutro?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return habito == "Outro" && !proprio.isEmpty ? proprio : habito
    }

    /// O motivo escrito pela pessoa e os marcados, na ordem em que ela marcou.
    var motivosDaPessoa: [Opcao] {
        let proprio = motivoProprio?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let meus = proprio.isEmpty ? [] : [Opcao(nome: proprio, icone: "star")]
        return meus + motivos.compactMap { nome in Opcoes.motivos.first { $0.nome == nome } }
    }

    /// Meta alcançada que ainda não foi comemorada.
    func metaNova(em agora: Date) -> Marco? {
        guard let atual = contagens?[habitoEmTela]?.atual(em: agora),
              let marco = Marcos.todos.last(where: { $0.segundos <= atual }),
              marco.segundos > (marcoCelebrado?[habitoEmTela] ?? 0) else { return nil }
        return marco
    }

    /// Confete da meta: só na primeira vez que o Início a mostra.
    func confetePendente(_ segundos: Double?) -> Double? {
        guard let segundos, segundos > (confeteVisto?[habitoEmTela] ?? 0) else { return nil }
        return segundos
    }

    mutating func confeteCaiu(_ segundos: Double) {
        var mapa = confeteVisto ?? [:]
        mapa[habitoEmTela] = segundos
        confeteVisto = mapa
    }

    mutating func celebrar(_ marco: Marco) {
        var mapa = marcoCelebrado ?? [:]
        mapa[habitoEmTela] = marco.segundos
        marcoCelebrado = mapa
    }

    /// Três dias difíceis nos últimos cinco.
    var semanaPesada: Bool {
        let dias = (0..<5).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: Date()) }
        return dias.filter { (humor?[Dia.chave($0)] ?? 0) >= 3 }.count >= 3
    }

    /// Recomeça a contagem do hábito em tela e já anota no diário.
    mutating func recair(em agora: Date) -> Registro {
        let habito = habitoEmTela
        participar(em: agora)
        contagens?[habito]?.recair(em: agora)
        marcoCelebrado?[habito] = nil
        confeteVisto?[habito] = nil
        let registro = Registro(data: contagens?[habito]?.inicio ?? agora, tipo: .recaida, habito: habito)
        registros = (registros ?? []) + [registro]
        return registro
    }

    /// Desfaz a última recaída, inclusive a anotação dela.
    mutating func desfazer() {
        let habito = habitoEmTela
        guard let momento = contagens?[habito]?.inicio, contagens?[habito]?.podeDesfazer == true else { return }
        contagens?[habito]?.desfazer()
        // O que já tinha sido comemorado não se repete.
        if let atual = contagens?[habito]?.atual(em: Date()),
           let marco = Marcos.todos.last(where: { $0.segundos <= atual }) {
            celebrar(marco)
        }
        registros?.removeAll { $0.tipo == .recaida && $0.habito == habito && $0.data == momento }
    }

    mutating func salvar(_ registro: Registro) {
        participar()
        var registro = registro
        registro.atualizado = Date()
        var lista = registros ?? []
        if let i = lista.firstIndex(where: { $0.id == registro.id }) {
            lista[i] = registro
        } else {
            lista.append(registro)
        }
        registros = lista
    }

    mutating func apagar(_ registro: Registro) {
        // Apagar uma vontade vencida tira ela também da contagem.
        if registro.tipo == .vitoria, let i = ondas?.firstIndex(of: registro.data) { ondas?.remove(at: i) }
        registros?.removeAll { $0.id == registro.id }
        marcarApagado(registro.id)
    }

    private mutating func marcarApagado(_ id: UUID) {
        var mapa = apagados ?? [:]
        mapa[id.uuidString] = Date()
        apagados = mapa
    }

    private static let idPrimeiroPlano = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    /// Antes de qualquer edição, a lista é só o primeiro plano montado no guia.
    var listaPlanos: [Plano] {
        planos ?? [Plano(id: Dados.idPrimeiroPlano, se: seSugerido, entao: entaoSugerido)]
    }

    var planoDoSOS: Plano? { planosAtivos.first }

    var planosAtivos: [Plano] { listaPlanos.filter(\.ativo) }

    mutating func salvar(_ plano: Plano) {
        var lista = listaPlanos
        if let i = lista.firstIndex(where: { $0.id == plano.id }) {
            lista[i] = plano
        } else {
            lista.append(plano)
        }
        planos = lista
    }

    mutating func apagar(_ plano: Plano) {
        planos = listaPlanos.filter { $0.id != plano.id }
        marcarApagado(plano.id)
    }

    var habitosAtivos: [String] { habitos.isEmpty ? ["Meu foco"] : habitos }

    var habitoEmTela: String {
        if let nome = habitoAtual, habitosAtivos.contains(nome) { return nome }
        return habitosAtivos[0]
    }

    /// Cada hábito tem a própria contagem; todas começam juntas.
    mutating func comecar(em agora: Date) {
        contagens = Dictionary(uniqueKeysWithValues: habitosAtivos.map { ($0, Contagem(inicio: agora)) })
    }

    /// "Quando <se>, vou <entao>."
    var se: String { planoDoSOS?.se ?? seSugerido }
    var entao: String { planoDoSOS?.entao ?? entaoSugerido }

    private var seSugerido: String {
        if let texto = seProprio, !texto.isEmpty { return texto }
        let horario = Opcoes.horarios.first(where: horarios.contains) ?? "Noite"
        let gatilho = Opcoes.gatilhos.first(where: gatilhos.contains) ?? "Tédio"
        return "for de \(horario.lowercased()) e eu sentir \(gatilho.lowercased())"
    }

    var entaoSugerido: String {
        if let texto = entaoProprio, !texto.isEmpty { return texto }
        let fazer = ["Respirar": "respirar 6 vezes", "Caminhar": "caminhar por 5 minutos",
                     "Beber água": "beber um copo de água", "Tomar um banho": "tomar um banho",
                     "Falar com alguém": "chamar alguém", "Mudar de cômodo": "mudar de cômodo",
                     "Ouvir música": "ouvir uma música", "Ler": "ler uma página"]
        let primeiro = Opcoes.alivio.first { alivio?.contains($0.nome) == true }
        return primeiro.flatMap { fazer[$0.nome] } ?? "respirar 6 vezes"
    }

    mutating func alternar(_ valor: String, em lista: WritableKeyPath<Dados, [String]>) {
        if let posicao = self[keyPath: lista].firstIndex(of: valor) {
            self[keyPath: lista].remove(at: posicao)
        } else {
            self[keyPath: lista].append(valor)
        }
    }
}

/// A resposta do app ao que a pessoa acabou de informar.
struct Retorno: Equatable, Identifiable {
    let id = UUID()
    let texto: String
    var extra: String?
}

final class Loja: ObservableObject {
    private let chave = "limiar.dados"
    /// Anota o que mudou para a conta (fila local, funciona sem internet).
    private let sincronizador = Sincronizador()
    private var emSincronia = false
    /// Por que a última sincronização não terminou (nil se deu certo). Aparece na tela, para sabermos o motivo.
    @Published var erroSync: String?
    /// A conta tem dados cifrados e este aparelho não tem a chave: pedir as 12 palavras.
    @Published var precisaChave = false
    /// A chave acabou de ser criada: convidar a pessoa a guardá-la.
    @Published var convidarChave = false
    var sincronizando: Bool { emSincronia }
    /// Preenchido quando a ação da vez foi a primeira participação do dia.
    private var ofensivaDoDia: String?

    @Published var retorno: Retorno?

    /// Um formato só para todo retorno: o que aconteceu e onde isso volta.
    func avisar(_ texto: String, ofensiva: Bool = true) {
        Toque.leve()
        retorno = Retorno(texto: texto, extra: ofensiva ? ofensivaDoDia : nil)
        ofensivaDoDia = nil
    }

    @Published var dados: Dados {
        willSet {
            Tema.atual = Tema(rawValue: newValue.tema ?? "") ?? .mare
        }
        didSet {
            if oldValue.luz != dados.luz { Luz.aplicar(dados.luz) }
            let hoje = Dia.chave(Date())
            if oldValue.diasAtivos?.contains(hoje) != true && dados.diasAtivos?.contains(hoje) == true {
                let dias = dados.ofensiva().dias
                ofensivaDoDia = Ofensiva.premios.contains(dias)
                    ? "\(dias) dias seguidos 🏆"
                    : "Dias seguidos: \(dias)"
            }
            if let bytes = try? JSONEncoder().encode(dados) {
                UserDefaults.standard.set(bytes, forKey: chave)
            }
            sincronizador.registrar(dados)
            atualizarWidget()
        }
    }

    init() {
        if let bytes = UserDefaults.standard.data(forKey: chave) {
            if let salvos = try? JSONDecoder().decode(Dados.self, from: bytes) {
                dados = salvos
            } else {
                // Não lemos, mas não perdemos: a cópia fica guardada antes de qualquer gravação nova.
                UserDefaults.standard.set(bytes, forKey: chave + ".copia")
                dados = Dados()
            }
        } else {
            dados = Dados()
        }
        Tema.atual = Tema(rawValue: dados.tema ?? "") ?? .mare
        sincronizador.registrar(dados)
        atualizarWidget()
    }

    private func atualizarWidget() {
        let resumo = Resumo(inicio: dados.contagens?[dados.habitoEmTela]?.inicio,
                            tema: dados.tema ?? "mare", luz: dados.luz ?? "claro")
        if resumo.gravar() { WidgetCenter.shared.reloadAllTimelines() }
    }

    /// Restaura um backup. O nome é um campo mais novo: se o arquivo não tem, o atual fica.
    func restaurar(_ novos: Dados) {
        var d = novos
        if (d.nomePessoa ?? "").isEmpty { d.nomePessoa = dados.nomePessoa }
        dados = d
        retorno = nil
        Avisos.reagendar(dados)
        avisar("Backup importado.", ofensiva: false)
    }

    /// Contra o servidor: baixa o que veio de outros aparelhos e envia a fila. Verdadeiro se nada ficou pendente.
    /// Tudo o que vai e volta passa pelo `Cofre` (criptografia no aparelho, ver docs/criptografia.md).
    @MainActor
    func sincronizar(conta: Conta) async -> Bool {
        guard !emSincronia else { return false }
        guard let usuario = conta.sessao?.usuarioId else { erroSync = "Sem login."; return false }
        emSincronia = true
        defer { emSincronia = false }
        guard let token = await conta.token() else { erroSync = "Sessão sem token."; return false }
        if conta.aceitoEm == nil { await conta.registrarAceites() }
        sincronizador.entrarNaConta(usuario)
        let servidor = ClienteItens(transporte: TransporteSupabase())
        let guarda = GuardaChave.atual
        do {
            // 1. A chave: a conta já tem cadeado? Então esta chave precisa abri-lo.
            let cadeado = try await servidor.buscarCadeado(token: token)
            let cofre: Cofre
            if let cadeado {
                guarda.atualizar()
                // Um aparelho novo pode estar esperando a chave chegar do iCloud.
                var espera = 0
                while guarda.entropia == nil && espera < 5 {
                    try? await Task.sleep(for: .seconds(1))
                    guarda.atualizar()
                    espera += 1
                }
                guard let c = guarda.cofre, c.confere(cadeado: cadeado) else {
                    precisaChave = true
                    erroSync = "Falta a chave de recuperação."
                    return false
                }
                cofre = c
            } else {
                guarda.atualizar()
                let criada = guarda.entropia == nil
                guarda.garantir()
                guard let c = guarda.cofre else { erroSync = "Não foi possível criar a chave."; return false }
                cofre = c
                try await servidor.enviar([CifraSync.itemCadeado(c, dispositivo: sincronizador.dispositivo)], token: token)
                if criada && !guarda.guardada { convidarChave = true }
            }
            precisaChave = false

            // 2. Baixar e abrir.
            let busca = try await servidor.buscar(desde: sincronizador.cursorComFolga, token: token)
            let aberto = CifraSync.abrir(busca.itens, com: cofre, nomes: sincronizador.nomesConhecidos)
            if aberto.falhas > 0 { erroSync = "Alguns dados não abriram com esta chave."; return false }
            let novo = dados.contagens == nil && !dados.guiaConcluido
            if sincronizador.receber(aberto.itens, ultimo: busca.ultimo, aparelhoNovo: novo) {
                dados.aplicar(sincronizador.dadosDoEstado)
                Avisos.reagendar(dados)
            }

            // 3. Conta ainda no formato antigo: tudo vai de novo, agora cifrado.
            let migrar = !sincronizador.cifrado
            if migrar { sincronizador.reenviarTudo() }

            // 4. Enviar a fila, cifrada.
            while true {
                let lote = sincronizador.proximoLote()
                if lote.isEmpty { break }
                try await servidor.enviar(CifraSync.cifrar(lote, com: cofre), token: token)
                sincronizador.confirmar(lote)
            }

            // 5. Só depois de tudo cifrado no servidor, apagar o que ficou legível.
            if migrar {
                try await servidor.limparLegiveis(token: token)
                sincronizador.marcarCifrado()
            }
            sincronizador.concluiu()
            erroSync = nil
            return true
        } catch ErroSync.aceitePendente {
            erroSync = "Aceite dos termos pendente."
            await conta.registrarAceites()
            return false
        } catch ErroSync.semConexao {
            erroSync = "Sem conexão."
            return false
        } catch ErroSync.servidor(let msg) {
            erroSync = "Servidor: \(msg)"
            return false
        } catch {
            erroSync = "Erro: \(error)"
            return false
        }
    }

    /// A pessoa digitou as 12 palavras: vale se abrirem o cadeado da conta.
    @MainActor
    func informarChave(_ entropia: Data, conta: Conta) async -> Bool {
        guard let token = await conta.token(),
              let cadeado = try? await ClienteItens(transporte: TransporteSupabase()).buscarCadeado(token: token),
              let cofre = try? Cofre(entropia: entropia), cofre.confere(cadeado: cadeado) else { return false }
        GuardaChave.atual.adotar(entropia)
        GuardaChave.atual.marcarGuardada()
        precisaChave = false
        Task { _ = await sincronizar(conta: conta) }
        return true
    }

    /// "Começar de novo": apaga os dados da conta no servidor e cria uma chave nova.
    @MainActor
    func recomecarConta(conta: Conta) async -> Bool {
        guard let token = await conta.token() else { return false }
        do {
            try await ClienteItens(transporte: TransporteSupabase()).recomecar(token: token)
        } catch {
            erroSync = "Não deu para apagar agora. Confira a conexão."
            return false
        }
        GuardaChave.atual.esquecer()
        sincronizador.recomecarEnvio()
        precisaChave = false
        Task { _ = await sincronizar(conta: conta) }
        return true
    }

    var pendentesNaConta: Int { sincronizador.pendentes }
    var ultimaSincronizacao: Date? { sincronizador.ultima }

    /// Tira os dados deste iPhone sem avisar a conta (ao sair). Eles continuam lá e voltam no próximo login.
    func limparAparelho() {
        dados = Dados()
        retorno = nil
        ofensivaDoDia = nil
        UserDefaults.standard.removeObject(forKey: chave)
        UserDefaults.standard.removeObject(forKey: chave + ".copia")
        UserDefaults.standard.removeObject(forKey: "limiar.somDesligado")
        sincronizador.zerar()
        Avisos.reagendar(dados)
    }
}

struct Opcao: Identifiable {
    let nome: String
    let icone: String
    var id: String { nome }
}

enum Opcoes {
    static let habitos = [
        Opcao(nome: "Redes sociais", icone: "iphone"),
        Opcao(nome: "Pornografia", icone: "eye.slash"),
        Opcao(nome: "Jogos e apostas", icone: "die.face.5"),
        Opcao(nome: "Compras", icone: "bag"),
        Opcao(nome: "Videogame", icone: "gamecontroller"),
        Opcao(nome: "Outro", icone: "plus"),
    ]
    static let motivos = [
        Opcao(nome: "Dormir melhor", icone: "moon"),
        Opcao(nome: "Estar presente", icone: "person.2"),
        Opcao(nome: "Ter mais foco", icone: "target"),
        Opcao(nome: "Cuidar de mim", icone: "heart"),
        Opcao(nome: "Economizar", icone: "dollarsign.circle"),
        Opcao(nome: "Ter energia", icone: "bolt"),
    ]
    static let boas = [
        Opcao(nome: "Trabalhei ou estudei", icone: "briefcase"),
        Opcao(nome: "Bebi água", icone: "drop"),
        Opcao(nome: "Movimentei o corpo", icone: "dumbbell"),
        Opcao(nome: "Dormi bem", icone: "moon"),
        Opcao(nome: "Ajudei alguém", icone: "heart"),
        Opcao(nome: "Cuidei da casa", icone: "house"),
        Opcao(nome: "Conversei com alguém", icone: "bubble.left"),
        Opcao(nome: "Li ou aprendi algo", icone: "book"),
    ]
    static let alivio = [
        Opcao(nome: "Respirar", icone: "wind"),
        Opcao(nome: "Mudar de cômodo", icone: "house"),
        Opcao(nome: "Caminhar", icone: "figure.walk"),
        Opcao(nome: "Beber água", icone: "drop"),
        Opcao(nome: "Tomar um banho", icone: "shower"),
        Opcao(nome: "Falar com alguém", icone: "phone"),
        Opcao(nome: "Ouvir música", icone: "music.note"),
        Opcao(nome: "Ler", icone: "book"),
    ]
    static let locais = ["Casa", "Trabalho", "Rua", "Cama", "Banheiro"]
    static let horarios = ["Manhã", "Tarde", "Noite", "Madrugada"]
    static let gatilhos = ["Tédio", "Ansiedade", "Estresse", "Solidão", "Cansaço", "Tristeza", "Raiva", "Euforia"]
}
