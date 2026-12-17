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

    /// O que a pessoa escreveu e fez nas ondas que atravessou.
    var jaFuncionou: (frase: String?, acoes: [String]) {
        let vitorias = (registros ?? []).filter { $0.tipo == .vitoria }.sorted { $0.data < $1.data }
        let frase = vitorias.last { !$0.pensamento.isEmpty }?.pensamento
        let usos = vitorias.flatMap { $0.ajudou ?? [] }.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        let acoes = usos.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }.prefix(2).map(\.key)
        return (frase, acoes)
    }

    /// O último pensamento que a pessoa já respondeu.
    var pensamentoRespondido: (pensamento: String, resposta: String)? {
        let ultimo = (registros ?? []).filter { !$0.pensamento.isEmpty && ($0.resposta ?? "").isEmpty == false }
            .max { $0.data < $1.data }
        return ultimo.map { ($0.pensamento, $0.resposta ?? "") }
    }

    func semana(em agora: Date = Date()) -> Semana {
        Semana(registros: registros ?? [], sos: sos ?? [],
               diasBons: Set((boas ?? [:]).filter { !$0.value.isEmpty }.keys), agora: agora)
    }

    /// Registros do hábito em tela, para os padrões.
    var registrosDoHabito: [Registro] {
        let todos = registros ?? []
        return habitosAtivos.count > 1 ? todos.filter { $0.habito == habitoEmTela } : todos
    }

    var planoDoPadrao: Plano {
        guard let padroes = Padroes(registros: registrosDoHabito) else { return Plano(se: "", entao: "") }
        let sentimento = padroes.emocoes.first.map { " e bater \($0.nome.lowercased())" } ?? ""
        return Plano(se: "for por volta das \(Padroes.faixas[padroes.pico])\(sentimento)", entao: entaoSugerido)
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
        var lista = registros ?? []
        if let i = lista.firstIndex(where: { $0.id == registro.id }) {
            lista[i] = registro
        } else {
            lista.append(registro)
        }
        registros = lista
    }

    mutating func apagar(_ registro: Registro) {
        registros?.removeAll { $0.id == registro.id }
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
        return "for de \(horario.lowercased()) e bater \(gatilho.lowercased())"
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
    /// Preenchido quando a ação da vez foi a primeira participação do dia.
    private var ofensivaDoDia: String?

    @Published var retorno: Retorno?

    /// Um formato só para todo retorno: o que aconteceu e onde isso volta.
    func avisar(_ texto: String) {
        retorno = Retorno(texto: texto, extra: ofensivaDoDia)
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
                    ? "Prêmio: \(dias) dias de ofensiva 🏆"
                    : "Ofensiva: \(dias) \(dias == 1 ? "dia" : "dias")"
            }
            if let bytes = try? JSONEncoder().encode(dados) {
                UserDefaults.standard.set(bytes, forKey: chave)
            }
            atualizarWidget()
        }
    }

    init() {
        if let bytes = UserDefaults.standard.data(forKey: chave),
           let salvos = try? JSONDecoder().decode(Dados.self, from: bytes) {
            dados = salvos
        } else {
            dados = Dados()
        }
        Tema.atual = Tema(rawValue: dados.tema ?? "") ?? .mare
        atualizarWidget()
    }

    private func atualizarWidget() {
        let resumo = Resumo(inicio: dados.contagens?[dados.habitoEmTela]?.inicio,
                            tema: dados.tema ?? "mare", luz: dados.luz ?? "claro")
        if resumo.gravar() { WidgetCenter.shared.reloadAllTimelines() }
    }

    func apagarTudo() {
        dados = Dados()
        retorno = nil
        ofensivaDoDia = nil
        UserDefaults.standard.removeObject(forKey: chave)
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
