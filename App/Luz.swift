import UIKit

/// Claro (padrão), escuro ou o do iPhone ("auto").
enum Luz {
    static func aplicar(_ valor: String?) {
        let estilo: UIUserInterfaceStyle = valor == "auto" ? .unspecified : valor == "escuro" ? .dark : .light
        for cena in UIApplication.shared.connectedScenes {
            (cena as? UIWindowScene)?.windows.forEach { $0.overrideUserInterfaceStyle = estilo }
        }
    }
}
