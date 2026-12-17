import Foundation

/// Cruza o humor marcado de cada dia com os dias em que houve anotação de vontade.
/// Só afirma algo com dias suficientes; antes disso, diz que ainda é cedo.
public enum HumorEVontades {
    public static let diasParaComparar = 6
    public static let nivelDificil = 3

    public static func linha(humor: [String: Int], registros: [Registro], calendario: Calendar = .current) -> String? {
        guard humor.count >= 3 else { return nil }
        let anotados = Set(registros.map { Dia.chave($0.data, calendario: calendario) })
        let mal = humor.filter { $0.value >= nivelDificil }.map(\.key)
        let bem = humor.filter { $0.value < nivelDificil }.map(\.key)
        guard humor.count >= diasParaComparar, mal.count >= 2, bem.count >= 2 else {
            return "Poucos dias marcados ainda. Com mais dias, o app compara seu humor com as vontades."
        }
        let noMal = mal.filter { anotados.contains($0) }.count
        let noBem = bem.filter { anotados.contains($0) }.count
        let pMal = Double(noMal) / Double(mal.count)
        let pBem = Double(noBem) / Double(bem.count)
        if pMal >= pBem + 0.3 {
            return "Nos dias em que você marcou “mal”, anotou vontades em \(noMal) de \(mal.count). Nos outros, em \(noBem) de \(bem.count)."
        }
        return "Por enquanto, seu humor marcado e suas vontades não seguem um padrão claro."
    }
}
