import Foundation

struct LyricLine: Identifiable, Hashable {
    let id = UUID()
    let time: Double
    let text: String
}

private struct LRCLibResponse: Decodable {
    let syncedLyrics: String?
}

enum LyricsService {
    static func load(for track: Track) async -> [LyricLine] {
        let sidecar = track.fileURL.deletingPathExtension().appendingPathExtension("lrc")
        if let text = try? String(contentsOf: sidecar, encoding: .utf8) {
            let parsed = parse(text)
            if !parsed.isEmpty { return parsed }
        }
        return await fetchFromLRCLIB(track: track)
    }

    static func parse(_ text: String) -> [LyricLine] {
        let pattern = #"\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\](.*)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let nsText = text as NSString
        var result: [LyricLine] = []

        for match in regex.matches(in: text, range: NSRange(location: 0, length: nsText.length)) {
            guard match.numberOfRanges >= 5 else { continue }
            let minutes = Double(nsText.substring(with: match.range(at: 1))) ?? 0
            let seconds = Double(nsText.substring(with: match.range(at: 2))) ?? 0
            let fractionText = match.range(at: 3).location == NSNotFound ? "0" : nsText.substring(with: match.range(at: 3))
            let fraction = Double("0." + fractionText) ?? 0
            let lyric = nsText.substring(with: match.range(at: 4)).trimmingCharacters(in: .whitespaces)
            result.append(LyricLine(time: minutes * 60 + seconds + fraction, text: lyric))
        }
        return result.sorted { $0.time < $1.time }
    }

    private static func fetchFromLRCLIB(track: Track) async -> [LyricLine] {
        var components = URLComponents(string: "https://lrclib.net/api/get")
        components?.queryItems = [
            URLQueryItem(name: "track_name", value: track.title),
            URLQueryItem(name: "artist_name", value: track.artist),
            URLQueryItem(name: "album_name", value: track.album),
            URLQueryItem(name: "duration", value: String(Int(track.duration.rounded())))
        ]
        guard let url = components?.url else { return [] }

        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 10
            request.setValue("Mystify-iOS/1.0", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            let decoded = try JSONDecoder().decode(LRCLibResponse.self, from: data)
            guard let lyrics = decoded.syncedLyrics else { return [] }
            return parse(lyrics)
        } catch {
            return []
        }
    }
}
