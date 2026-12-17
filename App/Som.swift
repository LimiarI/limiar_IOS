import AVFoundation

/// Som de mar da respiração: um ciclo de 10 s em repetição (gerado por `design/som/gerar.py`).
final class SomRespiracao: ObservableObject {
    @Published private(set) var tocando = false
    private var tocador: AVAudioPlayer?

    /// `decorrido`: há quantos segundos o ciclo começou, para o som entrar no ritmo da tela.
    func tocar(desde decorrido: TimeInterval) {
        parar()
        guard let url = Bundle.main.url(forResource: "respiracao", withExtension: "wav"),
              let novo = try? AVAudioPlayer(contentsOf: url) else { return }
        let sessao = AVAudioSession.sharedInstance()
        // .playback: toca mesmo no silencioso (há botão para desligar). mixWithOthers: não para a música.
        try? sessao.setCategory(.playback, options: .mixWithOthers)
        try? sessao.setActive(true)
        novo.numberOfLoops = -1
        novo.currentTime = max(0, decorrido).truncatingRemainder(dividingBy: novo.duration)
        tocando = novo.play()
        tocador = novo
    }

    func parar() {
        tocador?.stop()
        tocador = nil
        tocando = false
    }
}
