import Foundation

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

    mutating func registrarOnda(em data: Date) {
        ondas = (ondas ?? []) + [data]
        registros = (registros ?? []) + [Registro(data: data, tipo: .vitoria, habito: habitoEmTela)]
    }

    /// Recomeça a contagem do hábito em tela e já anota no diário.
    mutating func recair(em agora: Date) -> Registro {
        let habito = habitoEmTela
        contagens?[habito]?.recair(em: agora)
        let registro = Registro(data: contagens?[habito]?.inicio ?? agora, tipo: .recaida, habito: habito)
        registros = (registros ?? []) + [registro]
        return registro
    }

    /// Desfaz a última recaída, inclusive a anotação dela.
    mutating func desfazer() {
        let habito = habitoEmTela
        guard let momento = contagens?[habito]?.inicio, contagens?[habito]?.podeDesfazer == true else { return }
        contagens?[habito]?.desfazer()
        registros?.removeAll { $0.tipo == .recaida && $0.habito == habito && $0.data == momento }
    }

    /// Marca o de costume num registro ainda em branco.
    func preenchido(_ registro: Registro) -> Registro {
        var r = registro
        if r.emocao.isEmpty, let comum = gatilhos.first { r.emocao = [comum] }
        if r.onde.isEmpty, let ultimo = registros?.last(where: { !$0.onde.isEmpty }) { r.onde = ultimo.onde }
        return r
    }

    mutating func salvar(_ registro: Registro) {
        var lista = registros ?? []
        if let i = lista.firstIndex(where: { $0.id == registro.id }) {
            lista[i] = registro
        } else {
            lista.append(registro)
        }
        registros = lista
    }

    private static let idPrimeiroPlano = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!

    /// Antes de qualquer edição, a lista é só o primeiro plano montado no guia.
    var listaPlanos: [Plano] {
        planos ?? [Plano(id: Dados.idPrimeiroPlano, se: seSugerido, entao: entaoSugerido)]
    }

    var planoDoSOS: Plano? { listaPlanos.first(where: \.ativo) }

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

    private var entaoSugerido: String {
        if let texto = entaoProprio, !texto.isEmpty { return texto }
        return "respirar 6 vezes"
    }

    mutating func alternar(_ valor: String, em lista: WritableKeyPath<Dados, [String]>) {
        if let posicao = self[keyPath: lista].firstIndex(of: valor) {
            self[keyPath: lista].remove(at: posicao)
        } else {
            self[keyPath: lista].append(valor)
        }
    }
}

final class Loja: ObservableObject {
    private let chave = "limiar.dados"

    @Published var dados: Dados {
        didSet {
            if let bytes = try? JSONEncoder().encode(dados) {
                UserDefaults.standard.set(bytes, forKey: chave)
            }
        }
    }

    init() {
        if let bytes = UserDefaults.standard.data(forKey: chave),
           let salvos = try? JSONDecoder().decode(Dados.self, from: bytes) {
            dados = salvos
        } else {
            dados = Dados()
        }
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
    static let alivio = [
        Opcao(nome: "Respirar", icone: "wind"),
        Opcao(nome: "Mudar de cômodo", icone: "house"),
        Opcao(nome: "Caminhar", icone: "figure.walk"),
        Opcao(nome: "Beber água", icone: "drop"),
    ]
    static let horarios = ["Manhã", "Tarde", "Noite", "Madrugada"]
    static let gatilhos = ["Tédio", "Ansiedade", "Estresse", "Solidão", "Cansaço", "Tristeza", "Raiva", "Euforia"]
}
