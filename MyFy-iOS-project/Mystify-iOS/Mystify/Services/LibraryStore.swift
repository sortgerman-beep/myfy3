import Foundation

final class LibraryStore {
    static let musicDirectory: URL = {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("MystifyMusic", isDirectory: true)
    }()

    private static var libraryURL: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("mystify-library.json")
    }

    static func prepare() throws {
        try FileManager.default.createDirectory(at: musicDirectory, withIntermediateDirectories: true)
    }

    static func load() -> [Track] {
        do {
            try prepare()
            let data = try Data(contentsOf: libraryURL)
            let decoded = try JSONDecoder().decode([Track].self, from: data)
            return decoded.filter { FileManager.default.fileExists(atPath: $0.fileURL.path) }
                .sorted { $0.addedAt > $1.addedAt }
        } catch {
            return []
        }
    }

    static func save(_ tracks: [Track]) {
        do {
            try prepare()
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(tracks)
            try data.write(to: libraryURL, options: .atomic)
        } catch {
            print("Mystify library save failed: \(error.localizedDescription)")
        }
    }

    static func removeFile(for track: Track) throws {
        if FileManager.default.fileExists(atPath: track.fileURL.path) {
            try FileManager.default.removeItem(at: track.fileURL)
        }
        let sidecar = track.fileURL.deletingPathExtension().appendingPathExtension("lrc")
        if FileManager.default.fileExists(atPath: sidecar.path) {
            try FileManager.default.removeItem(at: sidecar)
        }
    }
}
