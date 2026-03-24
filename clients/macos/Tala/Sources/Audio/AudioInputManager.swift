import Foundation
import AVFoundation

final class AudioInputManager {
    private let engine = AVAudioEngine()
    var onPCMChunk: ((Data) -> Void)?

    func start() throws {
        let input = engine.inputNode
        let format = input.inputFormat(forBus: 0)

        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            _ = buffer
            // TODO:
            // 1. convert to mono 24kHz PCM s16le
            // 2. emit 20ms chunks
            // 3. call onPCMChunk(data)
        }

        engine.prepare()
        try engine.start()
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
    }
}
