import AVFoundation
import Foundation

@MainActor
final class AudioPlaybackEngine {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let equalizer = AVAudioUnitEQ(numberOfBands: 8)
    private var audioFile: AVAudioFile?
    private var totalFrames: AVAudioFramePosition = 0
    private var sampleRate: Double = 44_100
    private var seekOffset: Double = 0
    private var playbackStartedAt: Date?

    var onPlaybackFinished: (() -> Void)?
    private(set) var isPlaying = false
    private(set) var duration: Double = 0

    let frequencies: [Float] = [60, 120, 250, 500, 1_000, 2_000, 4_000, 8_000]

    init() {
        engine.attach(player)
        engine.attach(equalizer)
        engine.connect(player, to: equalizer, format: nil)
        engine.connect(equalizer, to: engine.mainMixerNode, format: nil)

        for (index, band) in equalizer.bands.enumerated() {
            band.filterType = .parametric
            band.frequency = frequencies[index]
            band.bandwidth = 1.0
            band.gain = 0
            band.bypass = false
        }
        equalizer.globalGain = 0
    }

    func load(url: URL) throws {
        try configureAudioSession()
        player.stop()
        playbackStartedAt = nil
        seekOffset = 0
        isPlaying = false

        let file = try AVAudioFile(forReading: url)
        audioFile = file
        totalFrames = file.length
        sampleRate = file.processingFormat.sampleRate
        duration = sampleRate > 0 ? Double(totalFrames) / sampleRate : 0

        if engine.isRunning { engine.stop() }
        engine.prepare()
        try engine.start()
        schedule(from: 0)
    }

    func play() throws {
        guard audioFile != nil else { return }
        if !engine.isRunning { try engine.start() }
        guard !player.isPlaying else { return }
        player.play()
        playbackStartedAt = .now
        isPlaying = true
    }

    func pause() {
        guard isPlaying else { return }
        updateClock()
        player.pause()
        playbackStartedAt = nil
        isPlaying = false
    }

    func togglePlayback() throws {
        if isPlaying { pause() } else { try play() }
    }

    func stop() {
        player.stop()
        playbackStartedAt = nil
        seekOffset = 0
        isPlaying = false
    }

    var currentTime: Double {
        guard isPlaying, let started = playbackStartedAt else { return min(seekOffset, duration) }
        return min(max(0, seekOffset + Date.now.timeIntervalSince(started)), duration)
    }

    func seek(to seconds: Double) throws {
        guard audioFile != nil else { return }
        let shouldResume = isPlaying
        player.stop()
        playbackStartedAt = nil
        isPlaying = false
        seekOffset = min(max(0, seconds), max(0, duration))
        schedule(from: seekOffset)
        if shouldResume { try play() }
    }

    func setEQGain(_ gain: Float, forBand index: Int) {
        guard equalizer.bands.indices.contains(index) else { return }
        equalizer.bands[index].gain = min(max(gain, -12), 12)
    }

    func resetEQ() {
        equalizer.bands.forEach { $0.gain = 0 }
        equalizer.globalGain = 0
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default, options: [.allowAirPlay, .allowBluetoothA2DP])
        try session.setActive(true)
    }

    private func schedule(from seconds: Double) {
        guard let file = audioFile, sampleRate > 0 else { return }
        let startFrame = AVAudioFramePosition(seconds * sampleRate)
        let safeStart = min(max(0, startFrame), totalFrames)
        let remaining = AVAudioFrameCount(max(0, totalFrames - safeStart))
        guard remaining > 0 else {
            onPlaybackFinished?()
            return
        }
        player.scheduleSegment(file, startingFrame: safeStart, frameCount: remaining, at: nil) { [weak self] in
            Task { @MainActor in
                guard let self, self.isPlaying else { return }
                self.isPlaying = false
                self.playbackStartedAt = nil
                self.seekOffset = self.duration
                self.onPlaybackFinished?()
            }
        }
    }

    private func updateClock() {
        seekOffset = currentTime
    }
}
