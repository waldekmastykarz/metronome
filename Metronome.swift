import SwiftUI

@main
struct Metronome: App {
    @StateObject private var player = Player()
    @AppStorage("bpm") private var bpm = 100

    var body: some Scene {
        MenuBarExtra {
            Controls(player: player, bpm: $bpm)
        } label: {
            Image(systemName: player.isPlaying ? "metronome.fill" : "metronome")
                .accessibilityLabel("Metronome")
            if player.isPlaying {
                Text("\(bpm)").monospacedDigit()
            }
        }
        .menuBarExtraStyle(.window)
    }
}

struct Controls: View {
    @ObservedObject var player: Player
    @Binding var bpm: Int
    @AppStorage("timed") private var timed = false
    @AppStorage("minutes") private var minutes = 5
    private let tempos = 20...300

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Metronome").font(.headline)
                Spacer()
                Button("Quit") {
                    player.stop()
                    NSApp.terminate(nil)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .keyboardShortcut("q")
            }

            HStack {
                nudge(-1)
                Spacer()
                VStack(spacing: 0) {
                    Text("\(bpm)")
                        .font(.system(size: 52, weight: .medium, design: .rounded))
                        .monospacedDigit()
                    Text("BPM").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
                Spacer()
                nudge(1)
            }
            Slider(value: Binding(get: { Double(bpm) }, set: { bpm = Int($0.rounded()) }),
                   in: Double(tempos.lowerBound)...Double(tempos.upperBound))
                .accessibilityLabel("Tempo")
                .accessibilityValue("\(bpm) beats per minute")

            Divider()
            HStack {
                if player.isPlaying {
                    Label(player.endTime == nil ? "No timer" : "Time left", systemImage: "timer")
                        .foregroundStyle(.secondary)
                    Spacer()
                    if let end = player.endTime {
                        Text(timerInterval: min(Date.now, end)...end, countsDown: true)
                            .monospacedDigit()
                            .multilineTextAlignment(.trailing)
                    }
                } else {
                    Toggle("Stop after", isOn: $timed)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    Spacer()
                    Stepper(value: $minutes, in: 1...120) {
                        Text("\(minutes) min").monospacedDigit()
                    }
                    .fixedSize()
                    .disabled(!timed)
                }
            }
            .frame(height: 24)
            if let error = player.error {
                Text(error).font(.callout).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
            }
            Button {
                if player.isPlaying {
                    player.stop()
                } else {
                    player.start(bpm: bpm, seconds: timed ? minutes * 60 : nil)
                }
            } label: {
                Label(player.isPlaying ? "Stop" : "Start", systemImage: player.isPlaying ? "stop.fill" : "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.space, modifiers: [])
        }
        .padding(18)
        .frame(width: 284)
        .onChange(of: bpm) { _, newValue in player.setTempo(newValue) }
    }

    private func nudge(_ delta: Int) -> some View {
        Button { bpm += delta } label: {
            Image(systemName: delta < 0 ? "minus" : "plus")
                .font(.body.weight(.semibold))
                .frame(width: 24, height: 24)
        }
        .buttonBorderShape(.circle)
        .buttonRepeatBehavior(.enabled)
        .disabled(!tempos.contains(bpm + delta))
        .accessibilityLabel(delta < 0 ? "Decrease tempo" : "Increase tempo")
    }
}
