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

    /// Recria os avisos: até 4 por dia em 14 dias, e reforços leves até 60 dias.
    static func reagendar(_ dados: Dados) {
        let centro = UNUserNotificationCenter.current()
        centro.removeAllPendingNotificationRequests()
        guard let contagem = dados.contagens?[dados.habitoEmTela] else { return }

        let calendario = Calendar.current
        let agora = Date()
        let discreto = dados.textoDiscreto ?? true
        let ofensiva = dados.ofensiva().dias
        // Os horários que a pessoa escolheu e, se ela permitir, os que as anotações mostram.
        var nomes = Set(dados.horarios)
        if dados.avisoPadrao ?? true { nomes.formUnion(dados.horariosDosRegistros) }
        let dificeis = horas.filter { nomes.contains($0.nome) }.map { (hora: $0.hora, minuto: $0.minuto) }

        func agendar(_ adiante: Int, _ hora: Int, _ minuto: Int, _ titulo: String, _ texto: String, _ destino: String) {
            guard let dia = calendario.date(byAdding: .day, value: adiante, to: agora) else { return }
            var quando = calendario.dateComponents([.year, .month, .day], from: dia)
            quando.hour = hora
            quando.minute = minuto
            guard let data = calendario.date(from: quando), data > agora else { return }
            let conteudo = UNMutableNotificationContent()
            conteudo.title = titulo
            conteudo.body = texto
            conteudo.sound = .default
            conteudo.userInfo = ["destino": destino]
            centro.add(UNNotificationRequest(
                identifier: "limiar.\(adiante).\(hora).\(minuto)",
                content: conteudo,
                trigger: UNCalendarNotificationTrigger(dateMatching: quando, repeats: false)))
        }

        for adiante in 0..<Agenda.diasCheios {
            // Depois de amanhã o número da ofensiva já não seria verdade.
            let lista = Agenda.dia(dificeis: dificeis, frase: dados.avisoFrase ?? true,
                                   boas: dados.avisoBoas ?? true, ofensiva: ofensiva > 0 && adiante < 2)
            for item in lista {
                switch item.tipo {
                case .antes:
                    let dia = calendario.date(byAdding: .day, value: adiante, to: agora) ?? agora
                    let momento = calendario.date(bySettingHour: item.hora, minute: item.minuto, second: 0, of: dia) ?? dia
                    let livres = Int(contagem.atual(em: momento) / 86_400)
                    let generico = discreto || livres < 1
                    agendar(adiante, item.hora, item.minuto,
                            generico ? "Hora de uma pausa." : "\(livres) \(livres == 1 ? "dia" : "dias") sem recaída.",
                            generico ? "Respire por um minuto." : "Este costuma ser um horário difícil. Respire por um minuto.", "sos")
                case .humor:
                    agendar(adiante, item.hora, item.minuto, "Como você acordou hoje\(dados.sufixoNome)?", "Responda com um toque.", "inicio")
                case .boas:
                    agendar(adiante, item.hora, item.minuto, "Algum bom hábito até agora?", "Marque o que já fez hoje.", "boas")
                case .ofensiva:
                    agendar(adiante, item.hora, item.minuto, "\(ofensiva) \(ofensiva == 1 ? "dia seguido" : "dias seguidos")",
                            "Registre como foi o seu dia.", "ofensiva")
                }
            }
        }
        // Quem escolheu receber algum aviso não fica sem notícia depois de 14 dias.
        if !dificeis.isEmpty || (dados.avisoFrase ?? true) || (dados.avisoBoas ?? true) {
            for adiante in Agenda.reforcos {
                agendar(adiante, 19, 0, "Seu plano continua aqui.", "Abra quando precisar.", "inicio")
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
