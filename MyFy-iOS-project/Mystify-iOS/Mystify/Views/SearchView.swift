import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var player: PlayerViewModel
    let onShowPlayer: () -> Void
    @State private var query = ""

    private var results: [Track] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return player.tracks }
        return player.tracks.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.artist.localizedCaseInsensitiveContains(query) ||
            $0.album.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("DISCOVER YOUR MUSIC").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(Color.mystifyAccent)
                Text("Search").font(.largeTitle.bold())
            }
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.mystifySecondary)
                TextField("Songs, artists, albums", text: $query).autocorrectionDisabled().textInputAutocapitalization(.never)
                if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Color.mystifySecondary) } }
            }
            .padding(14).background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
            if results.isEmpty {
                MystifyEmptyState(title: "No matches", message: "Try another title, artist or album.", symbol: "waveform.magnifyingglass")
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 4) {
                        ForEach(results) { track in
                            TrackRow(track: track, isCurrent: player.currentTrack?.id == track.id) {
                                player.play(track, context: results); onShowPlayer()
                            } onQueue: { player.addToQueue(track) }
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18).padding(.top, 18)
    }
}

