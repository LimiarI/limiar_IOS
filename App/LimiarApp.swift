import SwiftUI

@main
struct LimiarApp: App {
    @StateObject private var loja = Loja()

    var body: some Scene {
        WindowGroup { RaizView().environmentObject(loja) }
    }
}
