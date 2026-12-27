import Foundation

struct Track: Identifiable, Codable, Hashable {
    var id: UUID
    var fileName: String
    var title: String
    var artist: String
    var album: String
    var duration: Double
    var addedAt: Date
    var artwork: Data?
    var isFavorite: Bool
    var playCount: Int
    var lastPlayedAt: Date?

    init(
        id: UUID = UUID(),
        fileName: String,
        title: String,
        artist: String = "Unknown Artist",
        album: String = "Unknown Album",
        duration: Double = 0,
        addedAt: Date = .now,
        artwork: Data? = nil,
        isFavorite: Bool = false,
        playCount: Int = 0,
        lastPlayedAt: Date? = nil
    ) {
        self.id = id
        self.fileName = fileName
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.addedAt = addedAt
        self.artwork = artwork
        self.isFavorite = isFavorite
        self.playCount = playCount
        self.lastPlayedAt = lastPlayedAt
    }

    var fileURL: URL {
        LibraryStore.musicDirectory.appendingPathComponent(fileName)
    }

    var formattedDuration: String {
        guard duration.isFinite, duration > 0 else { return "—:—" }
        let seconds = Int(duration.rounded())
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
