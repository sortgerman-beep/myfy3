import SwiftUI
import UIKit

struct NowPlayingView: View {
    @EnvironmentObject private var player: PlayerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var scrubValue = 0.0
    @State private var isScrubbing = false
    @State private var showingQueue = false
    @State private var showingLyrics = false

    var body: some View {
        ZStack {
            MystifyBackground()
            if let track = player.currentTrack {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 21) {
                        topBar
                        TrackArtwork(data: track.artwork, size:  min(UIScreen.main.bounds.width - 84, 340))
                            .shadow(color: Color.mystifyAccent.opacity(0.13), radius: 32, y: 12)
                            .padding(.top, 4)
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(track.title).font(.title2.bold()).foregroundStyle(.white).lineLimit(2)
                                Text(track.artist).font(.headline).foregroundStyle(Color.mystifySecondary).lineLimit(1)
                                Text(track.album.uppercased()).font(.system(size: 9, weight: .bold)).tracking(1.7).foregroundStyle(Color.mystifyAccent).lineLimit(1)
                            }
                            Spacer()
                            Button { showingLyrics.toggle() } label: {
                                Image(systemName: showingLyrics ? "quote.bubble.fill" : "quote.bubble")
                                    .font(.title2).foregroundStyle(Color.mystifyAccent).frame(width: 44, height: 44)
                                    .background(Color.white.opacity(0.06), in: Circle())
                            }
                        }
                        progressControl
                        playbackControls
                        HStack(spacing: 14) {
                            Button { player.isShuffleEnabled.toggle() } label: {
                                Image(systemName: "shuffle").foregroundStyle(player.isShuffleEnabled ? Color.mystifyAccent : Color.mystifySecondary)
                            }
                            Spacer()
                            Button { showingQueue = true } label: {
                                Label("Queue", systemImage: "list.bullet").font(.subheadline.weight(.medium)).foregroundStyle(Color.mystifySecondary)
                            }
                            Spacer()
                            Menu {
                                ForEach(PlayerViewModel.RepeatMode.allCases) { mode in
                                    Button {
                                        player.repeatMode = mode
                                    } label: {
                                        if player.repeatMode == mode { Label(mode.title, systemImage: "checkmark") } else { Text(mode.title) }
                                    }
                                }
                            } label: {
                                Image(systemName: player.repeatMode.symbol).foregroundStyle(player.repeatMode == .off ? Color.mystifySecondary : Color.mystifyAccent)
                            }
                        }
                        .font(.title3)
                        .padding(.horizontal, 12)

                        if showingLyrics {
                            LyricsPanel()
                                .environmentObject(player)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        Spacer(minLength: 26)
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 12)
                }
            } else {
                MystifyEmptyState(title: "Nothing playing", message: "Choose a track from your library.", symbol: "music.note")
            }
        }
        .onChange(of: player.currentTime) { newValue in
            if !isScrubbing { scrubValue = newValue }
        }
        .sheet(isPresented: $showingQueue) { QueueView().environmentObject(player).presentationDetents([.medium, .large]).presentationDragIndicator(.visible) }
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: { Image(systemName: "chevron.down").font(.headline).foregroundStyle(.white).frame(width: 40, height: 40) }
            Spacer()
            VStack(spacing: 2) {
                Text("NOW PLAYING").font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(Color.mystifyAccent)
                Text("LOCAL LIBRARY").font(.system(size: 9, weight: .medium)).tracking(1.5).foregroundStyle(Color.mystifySecondary)
            }
            Spacer()
            Menu {
                Button {
                    if let track = player.currentTrack { player.addToQueue(track) }
                } label: {
                    Label("Add current track to queue", systemImage: "text.badge.plus")
                }
            } label: { Image(systemName: "ellipsis").font(.headline).foregroundStyle(.white).frame(width: 40, height: 40) }
        }
    }

    private var progressControl: some View {
        VStack(spacing: 5) {
            Slider(value: $scrubValue, in: 0...max(player.duration, 1), onEditingChanged: { editing in
                isScrubbing = editing
                if !editing { player.seek(to: scrubValue) }
            })
            .tint(Color.mystifyAccent)
            HStack {
                Text(timeString(isScrubbing ? scrubValue : player.currentTime))
                Spacer()
                Text("−\(timeString(max(0, player.duration - (isScrubbing ? scrubValue : player.currentTime))))")
            }
            .font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(Color.mystifySecondary)
        }
    }

    private var playbackControls: some View {
        HStack(spacing: 28) {
            Button { player.previous() } label: { Image(systemName: "backward.end.fill").font(.system(size: 25)) }
            Button { player.togglePlayback() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 27, weight: .bold)).foregroundStyle(Color.mystifyBackground)
                    .frame(width: 70, height: 70).background(Color.mystifyAccent, in: Circle())
            }
            Button { player.next() } label: { Image(systemName: "forward.end.fill").font(.system(size: 25)) }
        }
        .foregroundStyle(.white)
        .padding(.vertical, 7)
    }
}

private struct LyricsPanel: View {
    @EnvironmentObject private var player: PlayerViewModel
    private var active: Int? { player.activeLyricIndex() }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("Synced lyrics", systemImage: "quote.opening").font(.headline)
                    Spacer()
                    Text("LRC · LRCLIB").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(Color.mystifySecondary)
                }
                if player.lyrics.isEmpty {
                    Text("No synced lyrics found. Add an .lrc file with the same name as your audio track to use local lyrics.")
                        .font(.subheadline).foregroundStyle(Color.mystifySecondary).padding(.vertical, 18)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            VStack(alignment: .leading, spacing: 13) {
                                ForEach(Array(player.lyrics.enumerated()), id: \.element.id) { index, line in
                                    Text(line.text.isEmpty ? "♪" : line.text)
                                        .font(.system(size: index == active ? 20 : 16, weight: index == active ? .bold : .medium))
                                        .foregroundStyle(index == active ? Color.mystifyAccent : Color.white.opacity(0.42))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .id(index)
                                        .onTapGesture { player.seek(to: line.time) }
                                }
                            }
                            .padding(.vertical, 10)
                        }
                        .frame(maxHeight: 260)
                        .onChange(of: active) { value in
                            if let value { withAnimation(.easeInOut(duration: 0.25)) { proxy.scrollTo(value, anchor: .center) } }
                        }
                    }
                }
            }
        }
    }
}

private struct QueueView: View {
    @EnvironmentObject private var player: PlayerViewModel
    var body: some View {
        NavigationStack {
            List {
                if player.queue.isEmpty {
                    Text("Your queue is empty.").foregroundStyle(.secondary)
                } else {
                    ForEach(Array(player.queue.enumerated()), id: \.offset) { index, track in
                        HStack(spacing: 11) {
                            TrackArtwork(data: track.artwork, size: 42)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(track.title).font(.subheadline.weight(.semibold)).foregroundStyle(player.currentTrack?.id == track.id ? Color.mystifyAccent : .primary)
                                Text(track.artist).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if player.currentTrack?.id == track.id { Image(systemName: "waveform").foregroundStyle(Color.mystifyAccent) }
                            Text(track.formattedDuration).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: player.removeFromQueue)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.mystifyBackground)
            .navigationTitle("Up next")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { EditButton() }
        }
        .preferredColorScheme(.dark)
    }
}
