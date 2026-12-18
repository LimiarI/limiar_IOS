import SwiftUI
import UserNotifications

@main
struct LimiarApp: App {
    @StateObject private var loja = Loja()
    @StateObject private var conta = Conta()

    init() {
        UNUserNotificationCenter.current().delegate = Avisos.atual
    }

    var body: some Scene {
        WindowGroup { RaizView().environmentObject(loja).environmentObject(conta) }
    }
}
