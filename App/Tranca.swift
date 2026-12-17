import LocalAuthentication
import SwiftUI

enum Tranca {
    /// Face ID ou Touch ID, com o código do iPhone como reserva.
    static func confirmar(motivo: String, resultado: @escaping (Bool) -> Void) {
        let contexto = LAContext()
        contexto.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: motivo) { ok, _ in
            DispatchQueue.main.async { resultado(ok) }
        }
    }
}

struct BloqueioView: View {
    let entrar: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Logo(largura: 150)
            Text("limiar")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(Color.destaque)
            Spacer()
            RodapeMar(titulo: "Entrar com Face ID", acao: entrar)
        }
        .frame(maxWidth: .infinity)
        .background(Color.fundo.ignoresSafeArea())
    }
}
