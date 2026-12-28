import Foundation
import Synchronization

// Only the audio render thread touches the cursor and phase. The UI writes tempo atomically.
final class Beat: @unchecked Sendable {
    let tempo: Atomic<Int>
    private let click: [Float]
    private let period: Int
    private var phase = 0
    private var cursor = 0
    private var framesLeft: Int?

    init(bpm: Int, sampleRate: Int, seconds: Int?) {
        tempo = Atomic(bpm)
        period = 60 * sampleRate
        framesLeft = seconds.map { $0 * sampleRate }
        click = (0..<(sampleRate / 32)).map { frame in
            let t = Double(frame) / Double(sampleRate)
            let tone = sin(2 * .pi * 1250 * t) + 0.35 * sin(2 * .pi * 2500 * t)
            return Float(0.46 * tone * min(1, t * 2000) * exp(-210 * t))
        }
    }

    func render(_ samples: UnsafeMutableBufferPointer<Float>) {
        let bpm = tempo.load(ordering: .relaxed)
        let count = min(samples.count, framesLeft ?? samples.count)
        for index in 0..<count {
            if cursor < click.count {
                samples[index] = click[cursor]
                cursor += 1
            } else {
                samples[index] = 0
            }
            // Carry the fractional beat forward, including across tempo changes.
            phase += bpm
            if phase >= period {
                phase -= period
                cursor = 0
            }
        }
        framesLeft? -= count
        for index in count..<samples.count {
            samples[index] = 0
        }
    }
}
