import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var player: PlayerViewModel
    @State private var gains = Array(repeating: 0.0, count: 8)
    private let labels = ["60", "120", "250", "500", "1k", "2k", "4k", "8k"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PERSONALIZE YOUR SOUND").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(Color.mystifyAccent)
                    Text("Settings").font(.largeTitle.bold())
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("8-band equalizer").font(.headline)
                                Text("Adjust the sound to your taste").font(.caption).foregroundStyle(Color.mystifySecondary)
                            }
                            Spacer()
                            Button("Reset") {
                                gains = Array(repeating: 0, count: 8)
                                player.resetEQ()
                            }
                            .font(.caption.weight(.semibold)).foregroundStyle(Color.mystifyAccent)
                        }
                        ForEach(0..<8, id: \.self) { index in
                            HStack(spacing: 10) {
                                Text(labels[index]).font(.system(size: 11, weight: .medium, design: .rounded)).foregroundStyle(Color.mystifySecondary).frame(width: 27, alignment: .leading)
                                Slider(value: $gains[index], in: -12...12, step: 0.5) { _ in
                                    player.updateEQ(Float(gains[index]), band: index)
                                }
                                .tint(Color.mystifyAccent)
                                Text("\(gains[index], specifier: "%+.1f")").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color.mystifySecondary).frame(width: 39, alignment: .trailing)
                            }
                        }
                        Text("Gain in dB").font(.system(size: 10)).foregroundStyle(Color.mystifySecondary)
                    }
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Playback", systemImage: "speaker.wave.2.fill").font(.headline)
                        HStack {
                            Text("Repeat mode").font(.subheadline)
                            Spacer()
                            Picker("Repeat", selection: $player.repeatMode) {
                                ForEach(PlayerViewModel.RepeatMode.allCases) { mode in Text(mode.title).tag(mode) }
                            }
                            .tint(Color.mystifyAccent).pickerStyle(.menu)
                        }
                        Toggle(isOn: $player.isShuffleEnabled) {
                            Text("Shuffle playback").font(.subheadline)
                        }
                        .tint(Color.mystifyAccent)
                    }
                }
                GlassCard {
                    VStack(alignment: .leading, spacing: 9) {
                        Label("About Mystify", systemImage: "waveform").font(.headline)
                        Text("A local-first music player for iPhone.").font(.subheadline)
                        Text("Your imported audio stays inside the app's Documents folder. No Spotify account or subscription is required.")
                            .font(.caption).foregroundStyle(Color.mystifySecondary)
                        Text("Version 1.0 · iOS native edition").font(.caption2).foregroundStyle(Color.mystifySecondary)
                    }
                }
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 18).padding(.top, 18)
        }
    }
}
