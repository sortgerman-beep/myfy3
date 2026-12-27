import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var player: PlayerViewModel
    let onImport: () -> Void
    let onShowPlayer: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header
                libraryStats
                if let current = player.currentTrack {
                    VStack(alignment: .leading, spacing: 10) {
                        sectionTitle("NOW PLAYING", trailing: "OPEN PLAYER", action: onShowPlayer)
                        Button(action: onShowPlayer) {
                            HStack(spacing: 14) {
                                TrackArtwork(data: current.artwork, size: 72)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(current.title).font(.headline).foregroundStyle(.white).lineLimit(1)
                                    Text(current.artist).font(.subheadline).foregroundStyle(Color.mystifySecondary).lineLimit(1)
                                    Text(player.isPlaying ? "PLAYING NOW" : "PAUSED").font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1.4).foregroundStyle(Color.mystifyAccent)
                                }
                                Spacer()
                                Image(systemName: "waveform").foregroundStyle(Color.mystifyAccent).font(.title2)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .glassPanel()
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Your music").font(.title2.bold())
                        Spacer()
                        Button(action: onImport) {
                            Label("Import", systemImage: "plus")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.mystifyAccent)
                        }
                    }
                    if player.tracks.isEmpty {
                        emptyLibrary
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(player.tracks.prefix(6))) { track in
                                TrackRow(track: track, isCurrent: player.currentTrack?.id == track.id) {
                                    player.play(track)
                                    onShowPlayer()
                                } onQueue: { player.addToQueue(track) }
                                if track.id != player.tracks.prefix(6).last?.id {
                                    Divider().overlay(.white.opacity(0.05)).padding(.leading, 68)
                                }
                            }
                        }
                    }
                }

                HStack(spacing: 10) {
                    quickAction("Queue", symbol: "text.line.first.and.arrowtriangle.forward") { onShowPlayer() }
                    quickAction("Shuffle", symbol: "shuffle") {
                        player.isShuffleEnabled.toggle()
                        if let first = player.tracks.first { player.play(first) }
                    }
                    quickAction("Lyrics", symbol: "quote.bubble") { onShowPlayer() }
                }
                .padding(.bottom, 14)
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("MYSTIFY").font(.system(size: 12, weight: .black, design: .rounded)).tracking(3).foregroundStyle(Color.mystifyAccent)
                Text(greeting).font(.largeTitle.bold()).foregroundStyle(.white)
            }
            Spacer()
            Button(action: onImport) {
                Image(systemName: "plus")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.mystifyBackground)
                    .frame(width: 44, height: 44)
                    .background(Color.mystifyAccent, in: Circle())
            }
            .accessibilityLabel("Import music")
        }
        .padding(.bottom, 4)
    }

    private var greeting: String { Calendar.current.isDateInToday(.now) ? "Good listening." : "Welcome back." }

    private var libraryStats: some View {
        HStack(spacing: 9) {
            statCard(value: "\(player.tracks.count)", label: "TRACKS")
            statCard(value: "\(player.tracks.filter(\.isFavorite).count)", label: "FAVORITES")
            statCard(value: timeString(player.tracks.reduce(0) { $0 + $1.duration }), label: "DURATION")
        }
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.7)
            Text(label).font(.system(size: 8, weight: .bold)).tracking(1.2).foregroundStyle(Color.mystifySecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12).padding(.vertical, 11)
        .background(Color.mystifySurface.opacity(0.78), in: RoundedRectangle(cornerRadius: 15))
    }

    private var emptyLibrary: some View {
        GlassCard {
            VStack(spacing: 13) {
                Image(systemName: "music.note.list").font(.system(size: 34)).foregroundStyle(Color.mystifyAccent)
                Text("Your library starts here").font(.headline)
                Text("Import music from Files. Your tracks stay on this iPhone and are available offline.")
                    .font(.subheadline).foregroundStyle(Color.mystifySecondary).multilineTextAlignment(.center)
                Button(action: onImport) {
                    Label("Choose audio files", systemImage: "folder")
                        .font(.subheadline.bold()).padding(.horizontal, 18).padding(.vertical, 11)
                        .background(Color.mystifyAccent, in: Capsule()).foregroundStyle(Color.mystifyBackground)
                }
            }
            .frame(maxWidth: .infinity).padding(.vertical, 16)
        }
    }

    private func sectionTitle(_ title: String, trailing: String, action: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(Color.mystifySecondary)
            Spacer()
            Button(trailing, action: action).font(.system(size: 10, weight: .bold)).tracking(1).foregroundStyle(Color.mystifyAccent)
        }
    }

    private func quickAction(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol).font(.title3).foregroundStyle(Color.mystifyAccent)
                Text(title).font(.caption.weight(.medium)).foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 15)
            .background(Color.mystifySurface.opacity(0.8), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}

extension View {
    func glassPanel() -> some View {
        self.padding(13)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.white.opacity(0.07), lineWidth: 1))
    }
}
