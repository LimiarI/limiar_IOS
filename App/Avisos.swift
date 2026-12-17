import UIKit
import UserNotifications

/// Lembretes locais: nada sai do aparelho.
final class Avisos: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let atual = Avisos()
    static let horas: [(nome: String, hora: Int, minuto: Int)] = [
        ("Manhã", 7, 30), ("Tarde", 14, 0), ("Noite", 21, 30), ("Madrugada", 23, 30),
    ]

    /// Para onde ir quando a pessoa toca num aviso: "sos", "boas", "ofensiva" ou "inicio".
    @Published var destino: String?

    static func permissao(_ resultado: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { ajustes in
            DispatchQueue.main.async { resultado(ajustes.authorizationStatus) }
        }
    }

    static func pedir(_ resultado: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { ok, _ in
            DispatchQueue.main.async { resultado(ok) }
        }
    }

    /// Recria os avisos dos próximos 9 dias (o iOS guarda no máximo 64).
    static func reagendar(_ dados: Dados) {
        let centro = UNUserNotificationCenter.current()
        centro.removeAllPendingNotificationRequests()
        guard let contagem = dados.contagens?[dados.habitoEmTela] else { return }

        let calendario = Calendar.current
        let agora = Date()
        let discreto = dados.textoDiscreto ?? true
        let ofensiva = dados.ofensiva().dias

        for adiante in 0..<9 {
            guard let dia = calendario.date(byAdding: .day, value: adiante, to: agora) else { continue }
            var itens: [(hora: Int, minuto: Int, titulo: String, texto: String, destino: String)] = []
            for horario in horas where dados.horarios.contains(horario.nome) {
                let momento = calendario.date(bySettingHour: horario.hora, minute: horario.minuto, second: 0, of: dia) ?? dia
                let livres = Int(contagem.atual(em: momento) / 86_400)
                let titulo = discreto || livres < 1
                    ? "Cheguei um pouco antes."
                    : "Você está livre há \(livres) \(livres == 1 ? "dia" : "dias")."
                let texto = discreto || livres < 1 ? "Respiramos um minuto?" : "Cheguei um pouco antes. Respiramos um minuto?"
                itens.append((horario.hora, horario.minuto, titulo, texto, "sos"))
            }
            if dados.avisoFrase ?? true {
                itens.append((8, 0, "Como você acordou hoje?", "Um toque e pronto.", "inicio"))
                // Só hoje e amanhã: depois disso o número já não seria verdade.
                if ofensiva > 0 && adiante < 2 {
                    itens.append((22, 0, "\(ofensiva) \(ofensiva == 1 ? "dia" : "dias") de ofensiva", "Passe por aqui quando puder.", "ofensiva"))
                }
            }
            if dados.avisoBoas ?? true {
                itens.append((15, 0, "Algum bom hábito até agora?", "Os pequenos contam.", "boas"))
            }

            for item in itens {
                var quando = calendario.dateComponents([.year, .month, .day], from: dia)
                quando.hour = item.hora
                quando.minute = item.minuto
                guard let data = calendario.date(from: quando), data > agora else { continue }
                let conteudo = UNMutableNotificationContent()
                conteudo.title = item.titulo
                conteudo.body = item.texto
                conteudo.sound = .default
                conteudo.userInfo = ["destino": item.destino]
                centro.add(UNNotificationRequest(
                    identifier: "limiar.\(adiante).\(item.hora).\(item.minuto)",
                    content: conteudo,
                    trigger: UNCalendarNotificationTrigger(dateMatching: quando, repeats: false)))
            }
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let alvo = response.notification.request.content.userInfo["destino"] as? String
        DispatchQueue.main.async {
            self.destino = alvo
            completionHandler()
        }
    }
}
