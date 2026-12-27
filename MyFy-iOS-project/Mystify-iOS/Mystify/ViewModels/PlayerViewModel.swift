import AVFoundation
import Combine
import Foundation
import MediaPlayer
import UIKit

@MainActor
final class PlayerViewModel: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var currentTrack: Track?
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: Double = 0
    @Published private(set) var duration: Double = 0
    @Published private(set) var lyrics: [LyricLine] = []
    @Published private(set) var queue: [Track] = []
    @Published var isShuffleEnabled = false
    @Published var repeatMode: RepeatMode = .all
    @Published var lastError: String?

    private let audio = AudioPlaybackEngine()
    private var queueIndex = 0
    private var timer: Timer?
    private var remoteCommandTargets: [Any] = []

    enum RepeatMode: String, CaseIterable, Identifiable {
        case off, all, one
        var id: String { rawValue }
        var title: String {
            switch self {
            case .off: return "Off"
            case .all: return "All"
            case .one: return "One"
            }
        }
        var symbol: String { self == .one ? "repeat.1" : "repeat" }
    }

    init() {
        tracks = LibraryStore.load()
        audio.onPlaybackFinished = { [weak self] in self?.handleTrackFinished() }
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refreshPlaybackState() }
        }
        configureRemoteCommands()
    }

    func importFiles(_ urls: [URL]) async {
        do { try LibraryStore.prepare() } catch {
            lastError = "Cannot create music folder: \(error.localizedDescription)"
            return
        }

        for source in urls {
            let accessGranted = source.startAccessingSecurityScopedResource()
            defer { if accessGranted { source.stopAccessingSecurityScopedResource() } }

            let originalFileName = source.lastPathComponent
            var destination = LibraryStore.musicDirectory.appendingPathComponent(originalFileName)
            if FileManager.default.fileExists(atPath: destination.path) {
                let ext = source.pathExtension
                let base = source.deletingPathExtension().lastPathComponent
                let uniqueName = ext.isEmpty ? "\(base)-\(UUID().uuidString.prefix(8))" : "\(base)-\(UUID().uuidString.prefix(8)).\(ext)"
                destination = LibraryStore.musicDirectory.appendingPathComponent(uniqueName)
            }
            do {
                try FileManager.default.copyItem(at: source, to: destination)
                let track = await makeTrack(from: destination, originalName: source.deletingPathExtension().lastPathComponent)
                tracks.insert(track, at: 0)
            } catch {
                lastError = "Could not import \(source.lastPathComponent): \(error.localizedDescription)"
            }
        }
        LibraryStore.save(tracks)
    }

    private func makeTrack(from url: URL, originalName: String) async -> Track {
        let asset = AVURLAsset(url: url)
        var title = originalName
        var artist = "Unknown Artist"
        var album = "Unknown Album"
        var length: Double = 0
        var artwork: Data?

        if let loadedDuration = try? await asset.load(.duration) {
            let seconds = CMTimeGetSeconds(loadedDuration)
            if seconds.isFinite { length = seconds }
        }
        if let metadata = try? await asset.load(.commonMetadata) {
            for item in metadata {
                let key = item.commonKey?.rawValue
                switch key {
                case AVMetadataKey.commonKeyTitle.rawValue:
                    title = item.stringValue ?? title
                case AVMetadataKey.commonKeyArtist.rawValue:
                    artist = item.stringValue ?? artist
                case AVMetadataKey.commonKeyAlbumName.rawValue:
                    album = item.stringValue ?? album
                case AVMetadataKey.commonKeyArtwork.rawValue:
                    artwork = item.dataValue
                default: break
                }
            }
        }
        return Track(fileName: url.lastPathComponent, title: title, artist: artist, album: album, duration: length, artwork: artwork)
    }

    func play(_ track: Track, context: [Track]? = nil) {
        let source = context.flatMap { $0.isEmpty ? nil : $0 } ?? tracks
        if isShuffleEnabled {
            queue = [track] + source.filter { $0.id != track.id }.shuffled()
            queueIndex = 0
        } else {
            queue = source
            queueIndex = queue.firstIndex(where: { $0.id == track.id }) ?? 0
        }
        start(track)
    }

    func togglePlayback() {
        guard currentTrack != nil || !tracks.isEmpty else { return }
        do {
            if currentTrack == nil, let first = tracks.first {
                play(first)
            } else {
                try audio.togglePlayback()
                refreshPlaybackState()
            }
        } catch { lastError = error.localizedDescription }
    }

    func next() {
        guard !queue.isEmpty else { return }
        if isShuffleEnabled && queueIndex + 1 < queue.count {
            let candidate = Int.random(in: (queueIndex + 1)..<queue.count)
            queue.swapAt(queueIndex + 1, candidate)
            queueIndex += 1
        } else if queueIndex + 1 < queue.count {
            queueIndex += 1
        } else if repeatMode == .all {
            if isShuffleEnabled { queue.shuffle() }
            queueIndex = 0
        } else {
            do { try audio.seek(to: 0) } catch { lastError = error.localizedDescription }
            isPlaying = false
            currentTime = 0
            return
        }
        start(queue[queueIndex])
    }

    func previous() {
        if currentTime > 3 {
            seek(to: 0)
            return
        }
        guard !queue.isEmpty else { return }
        queueIndex = queueIndex > 0 ? queueIndex - 1 : (repeatMode == .all ? queue.count - 1 : 0)
        start(queue[queueIndex])
    }

    func seek(to seconds: Double) {
        do { try audio.seek(to: seconds); refreshPlaybackState() }
        catch { lastError = error.localizedDescription }
    }

    func addToQueue(_ track: Track) {
        queue.append(track)
        if currentTrack == nil { queueIndex = 0 }
    }

    func removeFromQueue(at offsets: IndexSet) {
        queue.remove(atOffsets: offsets)
        if queue.isEmpty { queueIndex = 0 }
        else { queueIndex = min(queueIndex, queue.count - 1) }
    }

    func toggleFavorite(_ track: Track) {
        guard let index = tracks.firstIndex(where: { $0.id == track.id }) else { return }
        tracks[index].isFavorite.toggle()
        if let queuePosition = queue.firstIndex(where: { $0.id == track.id }) {
            queue[queuePosition].isFavorite = tracks[index].isFavorite
        }
        if currentTrack?.id == track.id { currentTrack?.isFavorite = tracks[index].isFavorite }
        LibraryStore.save(tracks)
    }

    func delete(_ track: Track) {
        if currentTrack?.id == track.id {
            audio.stop()
            currentTrack = nil
            isPlaying = false
            lyrics = []
        }
        tracks.removeAll { $0.id == track.id }
        let oldIndex = queueIndex
        queue.removeAll { $0.id == track.id }
        if queue.isEmpty { queueIndex = 0 }
        else { queueIndex = min(oldIndex, queue.count - 1) }
        try? LibraryStore.removeFile(for: track)
        LibraryStore.save(tracks)
    }

    func updateEQ(_ gain: Float, band: Int) { audio.setEQGain(gain, forBand: band) }
    func resetEQ() { audio.resetEQ() }

    func activeLyricIndex(at time: Double? = nil) -> Int? {
        let value = time ?? currentTime
        return lyrics.lastIndex(where: { $0.time <= value })
    }

    func refreshPlaybackState() {
        currentTime = audio.currentTime
        duration = audio.duration
        isPlaying = audio.isPlaying
        updateNowPlayingInfo()
    }

    private func start(_ track: Track) {
        do {
            try audio.load(url: track.fileURL)
            if let index = tracks.firstIndex(where: { $0.id == track.id }) {
                let sameTrack = currentTrack?.id == track.id
                tracks[index].playCount += sameTrack ? 0 : 1
                tracks[index].lastPlayedAt = .now
                currentTrack = tracks[index]
                if queue.indices.contains(queueIndex) { queue[queueIndex] = tracks[index] }
                LibraryStore.save(tracks)
            } else {
                currentTrack = track
            }
            duration = audio.duration
            currentTime = 0
            try audio.play()
            isPlaying = true
            updateNowPlayingInfo()
            Task { [weak self] in
                let lines = await LyricsService.load(for: track)
                guard let self, self.currentTrack?.id == track.id else { return }
                self.lyrics = lines
            }
        } catch {
            lastError = "Playback error: \(error.localizedDescription)"
            isPlaying = false
        }
    }

    private func handleTrackFinished() {
        if repeatMode == .one, let track = currentTrack {
            start(track)
        } else {
            next()
        }
    }

    private func configureRemoteCommands() {
        UIApplication.shared.beginReceivingRemoteControlEvents()
        let center = MPRemoteCommandCenter.shared()
        remoteCommandTargets.append(center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePlayback() }
            return .success
        })
        remoteCommandTargets.append(center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.audio.pause(); self?.refreshPlaybackState() }
            return .success
        })
        remoteCommandTargets.append(center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.next() }
            return .success
        })
        remoteCommandTargets.append(center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.previous() }
            return .success
        })
        remoteCommandTargets.append(center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            Task { @MainActor in self?.seek(to: event.positionTime) }
            return .success
        })
    }

    private func updateNowPlayingInfo() {
        guard let track = currentTrack else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let data = track.artwork, let image = UIImage(data: data) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
