import AVFoundation

/// Trilha calma da respiração: chuva com piano baixinho, em laço de 60 s sem emenda
/// (gerada por `design/som/trilhas.py`). Entra devagar e sai devagar.
final class SomRespiracao: ObservableObject {
    @Published private(set) var tocando = false
    private var tocador: AVAudioPlayer?

    private let volumeFinal: Float = 0.8
    private let entrada: TimeInterval = 4
    private let saida: TimeInterval = 1.5

    func tocar() {
        parar(suave: false)
        guard let url = Bundle.main.url(forResource: "chuva", withExtension: "wav"),
              let novo = try? AVAudioPlayer(contentsOf: url) else { return }
        let sessao = AVAudioSession.sharedInstance()
        // .playback: toca mesmo no silencioso (há botão para desligar). mixWithOthers: não para a música.
        try? sessao.setCategory(.playback, options: .mixWithOthers)
        try? sessao.setActive(true)
        novo.numberOfLoops = -1
        novo.volume = 0
        tocando = novo.play()
        novo.setVolume(volumeFinal, fadeDuration: entrada)
        tocador = novo
    }

    /// `suave`: baixa o volume antes de parar, sem corte seco.
    func parar(suave: Bool = true) {
        guard let atual = tocador else { tocando = false; return }
        tocador = nil
        tocando = false
        if suave {
            atual.setVolume(0, fadeDuration: saida)
            DispatchQueue.main.asyncAfter(deadline: .now() + saida + 0.1) { atual.stop() }
        } else {
            atual.stop()
        }
    }
}
