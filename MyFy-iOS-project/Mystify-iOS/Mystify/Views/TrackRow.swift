import SwiftUI

struct TrackRow: View {
    @EnvironmentObject private var player: PlayerViewModel
    let track: Track
    let isCurrent: Bool
    let onPlay: () -> Void
    let onQueue: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onPlay) {
                TrackArtwork(data: track.artwork, size: 52)
                    .overlay(alignment: .bottomTrailing) {
                        if isCurrent {
                            Image(systemName: "waveform").font(.system(size: 10, weight: .bold)).foregroundStyle(Color.mystifyBackground)
                                .padding(4).background(Color.mystifyAccent, in: Circle()).offset(x: 3, y: 3)
                        }
                    }
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 4) {
                Text(track.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(isCurrent ? Color.mystifyAccent : .white).lineLimit(1)
                Text("\(track.artist)  ·  \(track.album)").font(.system(size: 12)).foregroundStyle(Color.mystifySecondary).lineLimit(1)
            }
            Spacer(minLength: 4)
            Text(track.formattedDuration).font(.system(size: 11, design: .rounded).monospacedDigit()).foregroundStyle(Color.mystifySecondary)
            Menu {
                Button(action: onPlay) { Label("Play now", systemImage: "play.fill") }
                Button(action: onQueue) { Label("Add to queue", systemImage: "text.badge.plus") }
                Button { player.toggleFavorite(track) } label: {
                    Label(track.isFavorite ? "Remove from Favorites" : "Add to Favorites", systemImage: track.isFavorite ? "heart.slash" : "heart")
                }
            } label: {
                Image(systemName: "ellipsis").font(.body.weight(.semibold)).foregroundStyle(Color.mystifySecondary).frame(width: 26, height: 40)
            }
        }
        .padding(.vertical, 7)
        .contentShape(Rectangle())
    }
}
