// Run with: swiftc Beat.swift BeatTests.swift -o /tmp/BeatTests && /tmp/BeatTests
import Foundation

@main
struct BeatTests {
    static func render(_ beat: Beat, frames: Int) -> [Int] {
        var block = [Float](repeating: 0, count: 512)
        var onsets: [Int] = []
        var previous = -1000
        for start in stride(from: 0, to: frames, by: block.count) {
            let size = min(frames - start, block.count)
            block.withUnsafeMutableBufferPointer { beat.render(UnsafeMutableBufferPointer(rebasing: $0[..<size])) }
            for i in 0..<size where abs(block[i]) > 0.00001 {
                if start + i - previous > 1000 { onsets.append(start + i - 1) }
                previous = start + i
            }
        }
        return onsets
    }

    static func main() {
        for rate in [44_100, 48_000] {
            for bpm in [20, 100, 137, 300] {
                let beat = Beat(bpm: bpm, sampleRate: rate, seconds: 60)
                let onsets = render(beat, frames: 62 * rate)
                let expected = (0..<bpm).map { ($0 * 60 * rate + bpm - 1) / bpm }
                precondition(onsets == expected, "Incorrect beat or stop time at \(bpm) BPM, \(rate) Hz")
            }
        }
        let beat = Beat(bpm: 60, sampleRate: 48_000, seconds: nil)
        precondition(render(beat, frames: 24_000) == [0])
        beat.tempo.store(120, ordering: .relaxed)
        precondition(render(beat, frames: 48_000) == [12_000, 36_000])
        print("Beat timing, automatic cutoff and live tempo changes passed.")
    }
}
