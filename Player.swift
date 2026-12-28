import AVFoundation
import Combine

@MainActor
final class Player: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var endTime: Date?
    @Published private(set) var error: String?

    private var engine: AVAudioEngine?
    private var beat: Beat?
    private var timer: Task<Void, Never>?
    private var configurationChange: AnyCancellable?

    func setTempo(_ bpm: Int) {
        beat?.tempo.store(bpm, ordering: .relaxed)
    }

    func start(bpm: Int, seconds: Int?) {
        guard !isPlaying else { return }
        error = nil
        let engine = AVAudioEngine()
        let rate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        guard rate > 0, let format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1) else {
            error = "Select an audio output in System Settings, then try again."
            return
        }
        let beat = Beat(bpm: bpm, sampleRate: Int(rate), seconds: seconds)
        let source = AVAudioSourceNode(format: format) { @Sendable _, _, frames, buffers in
            guard let data = buffers.pointee.mBuffers.mData else { return kAudio_ParamError }
            let output = data.assumingMemoryBound(to: Float.self)
            beat.render(UnsafeMutableBufferPointer(start: output, count: Int(frames)))
            return noErr
        }
        engine.attach(source)
        engine.connect(source, to: engine.mainMixerNode, format: format)
        do {
            try engine.start()
        } catch {
            self.error = "Couldn't start audio: \(error.localizedDescription)"
            return
        }

        self.engine = engine
        self.beat = beat
        isPlaying = true
        configurationChange = NotificationCenter.default.publisher(
            for: .AVAudioEngineConfigurationChange, object: engine
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.stop()
            self?.error = "Audio output changed. Press Start to resume."
        }

        if let seconds {
            endTime = Date().addingTimeInterval(Double(seconds))
            timer = Task { [weak self] in
                do {
                    try await Task.sleep(for: .seconds(seconds))
                } catch {
                    return  // Manual stop cancelled this run.
                }
                self?.stop()
            }
        }
    }

    func stop() {
        configurationChange = nil
        timer?.cancel()
        timer = nil
        engine?.stop()
        engine = nil
        beat = nil
        endTime = nil
        isPlaying = false
    }
}
