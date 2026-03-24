import Foundation
import AVFoundation

final class AudioOutputManager {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()

    init() {
        engine.attach(player)
        let format = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 24000, channels: 1, interleaved: true)!
        engine.connect(player, to: engine.mainMixerNode, format: format)
        try? engine.start()
        player.play()
    }

    func enqueuePCM(_ data: Data) {
        _ = data
        // TODO:
        // 1. wrap bytes in AVAudioPCMBuffer
        // 2. scheduleBuffer on player
    }

    func stopImmediately() {
        player.stop()
        player.play()
    }
}
