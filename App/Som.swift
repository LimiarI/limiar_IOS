import AVFoundation

/// Som de respiração gerado na hora (ruído suave filtrado), sem arquivos de áudio.
final class SomRespiracao: ObservableObject {
    @Published private(set) var tocando = false
    private var motor: AVAudioEngine?

    /// `decorrido`: há quantos segundos o ciclo começou, para o som entrar no ritmo da tela.
    func tocar(desde decorrido: TimeInterval) {
        parar()
        let sessao = AVAudioSession.sharedInstance()
        // .ambient: respeita o botão de silencioso e não interrompe a música.
        try? sessao.setCategory(.ambient)
        try? sessao.setActive(true)

        let motor = AVAudioEngine()
        let taxa = motor.outputNode.outputFormat(forBus: 0).sampleRate
        guard taxa > 0, let formato = AVAudioFormat(standardFormatWithSampleRate: taxa, channels: 1) else { return }

        var tempo = decorrido
        var semente: UInt32 = 0x1234_5678
        var marrom: Float = 0
        var filtrado: Float = 0
        let fonte = AVAudioSourceNode(format: formato) { _, _, quadros, lista in
            let saidas = UnsafeMutableAudioBufferListPointer(lista)
            // Volume e filtro mudam devagar: um cálculo por bloco basta.
            let volume = Float(Respiracao.volume(em: tempo))
            let alfa = Float(1 - exp(-2 * Double.pi * Respiracao.corte(em: tempo) / taxa))
            for i in 0..<Int(quadros) {
                semente ^= semente << 13
                semente ^= semente >> 17
                semente ^= semente << 5
                let branco = Float(semente) / Float(UInt32.max) * 2 - 1
                marrom = (marrom + 0.04 * branco) / 1.02
                filtrado += alfa * (marrom * 3 - filtrado)
                for saida in saidas {
                    saida.mData?.assumingMemoryBound(to: Float.self)[i] = filtrado * volume
                }
            }
            tempo += Double(quadros) / taxa
            return noErr
        }
        motor.attach(fonte)
        motor.connect(fonte, to: motor.mainMixerNode, format: formato)
        do {
            try motor.start()
            self.motor = motor
            tocando = true
        } catch {
            tocando = false
        }
    }

    func parar() {
        motor?.stop()
        motor = nil
        tocando = false
    }
}
