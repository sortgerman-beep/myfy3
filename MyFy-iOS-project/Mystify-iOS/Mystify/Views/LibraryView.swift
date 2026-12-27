import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var player: PlayerViewModel
    let onImport: () -> Void
    let onShowPlayer: () -> Void
    @State private var filter = "Songs"
    private var displayedTracks: [Track] {
        switch filter {
        case "Favorites": return player.tracks.filter(\.isFavorite)
        case "Recently added": return player.tracks.sorted { $0.addedAt > $1.addedAt }
        default: return player.tracks
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("MYSTIFY LIBRARY").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(Color.mystifyAccent)
                    Text("Your collection").font(.largeTitle.bold())
                }
                Spacer()
                Button(action: onImport) { Image(systemName: "plus").font(.headline).foregroundStyle(Color.mystifyBackground).frame(width: 42, height: 42).background(Color.mystifyAccent, in: Circle()) }
            }
            .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 16)
            HStack(spacing: 8) {
                filterChip("Songs")
                filterChip("Favorites")
                filterChip("Recently added")
                Spacer()
                Text("\(displayedTracks.count) tracks").font(.caption).foregroundStyle(Color.mystifySecondary)
            }
            .padding(.horizontal, 18).padding(.bottom, 8)
            if displayedTracks.isEmpty {
                Spacer()
                MystifyEmptyState(title: filter == "Favorites" ? "No favorites yet" : "No music yet", message: filter == "Favorites" ? "Tap the heart in a track menu to save favorites." : "Import your audio files to build your library.", symbol: filter == "Favorites" ? "heart" : "music.note")
                Spacer()
            } else {
                List {
                    ForEach(displayedTracks) { track in
                        TrackRow(track: track, isCurrent: player.currentTrack?.id == track.id) {
                            player.play(track); onShowPlayer()
                        } onQueue: { player.addToQueue(track) }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) { player.delete(track) } label: { Label("Delete", systemImage: "trash") }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
    }

    private func filterChip(_ title: String) -> some View {
        Button { filter = title } label: {
            Text(title).font(.caption.weight(.semibold)).padding(.horizontal, 13).padding(.vertical, 8)
                .background(filter == title ? Color.mystifyAccent.opacity(0.18) : Color.white.opacity(0.05), in: Capsule())
                .foregroundStyle(filter == title ? Color.mystifyAccent : Color.mystifySecondary)
        }
    }
}
