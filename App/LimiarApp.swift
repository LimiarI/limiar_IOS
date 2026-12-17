import SwiftUI
import UserNotifications

@main
struct LimiarApp: App {
    @StateObject private var loja = Loja()

    init() {
        UNUserNotificationCenter.current().delegate = Avisos.atual
    }

    var body: some Scene {
        WindowGroup { RaizView().environmentObject(loja) }
    }
}
