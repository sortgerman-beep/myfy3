import SwiftUI

struct MiniPlayer: View {
    @EnvironmentObject private var player: PlayerViewModel
    let onTap: () -> Void

    var body: some View {
        if let track = player.currentTrack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Button(action: onTap) {
                        HStack(spacing: 10) {
                            TrackArtwork(data: track.artwork, size: 42)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(track.title).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white).lineLimit(1)
                                Text(track.artist).font(.system(size: 11)).foregroundStyle(Color.mystifySecondary).lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button { player.previous() } label: { Image(systemName: "backward.end.fill").font(.system(size: 14)).foregroundStyle(.white) }
                        .buttonStyle(.plain)
                    Button { player.togglePlayback() } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 17, weight: .bold)).foregroundStyle(Color.mystifyAccent).frame(width: 34, height: 38)
                    }
                    .buttonStyle(.plain)
                    Button { player.next() } label: { Image(systemName: "forward.end.fill").font(.system(size: 14)).foregroundStyle(.white) }
                        .buttonStyle(.plain)
                }
                .padding(9)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.08), lineWidth: 1))
                GeometryReader { geo in
                    Capsule().fill(.white.opacity(0.12)).overlay(alignment: .leading) {
                        Capsule().fill(Color.mystifyAccent).frame(width: geo.size.width * min(1, player.duration > 0 ? player.currentTime / player.duration : 0))
                    }
                }
                .frame(height: 2).padding(.horizontal, 7).offset(y: -2)
            }
        }
    }
}
