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

    mutating func registrarOnda(em data: Date) {
        ondas = (ondas ?? []) + [data]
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
    var se: String {
        if let texto = seProprio, !texto.isEmpty { return texto }
        let horario = Opcoes.horarios.first(where: horarios.contains) ?? "Noite"
        let gatilho = Opcoes.gatilhos.first(where: gatilhos.contains) ?? "Tédio"
        return "for de \(horario.lowercased()) e bater \(gatilho.lowercased())"
    }

    var entao: String {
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
