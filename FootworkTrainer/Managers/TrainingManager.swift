import Foundation
import AVFoundation

@Observable
@MainActor
final class TrainingManager {
    // MARK: - Settings
    var intervalSeconds: Double = 2.0  // Time between directions
    var useExtendedDirections: Bool = false  // 4 or 8 directions
    var totalDurationMinutes: Int = 5  // Training duration
    
    // MARK: - State
    private(set) var isRunning = false
    private(set) var currentDirection: Direction?
    private(set) var elapsedSeconds: Int = 0
    private(set) var directionsCount: Int = 0
    
    private var timer: Timer?
    private var directionTimer: Timer?
    private let synthesizer = AVSpeechSynthesizer()
    
    var remainingSeconds: Int {
        max(0, totalDurationMinutes * 60 - elapsedSeconds)
    }
    
    var progress: Double {
        let total = Double(totalDurationMinutes * 60)
        return total > 0 ? Double(elapsedSeconds) / total : 0
    }
    
    var availableDirections: [Direction] {
        useExtendedDirections ? Direction.extended : Direction.basic
    }
    
    // MARK: - Control
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        elapsedSeconds = 0
        directionsCount = 0
        
        // Configure audio session
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        
        // Start elapsed time timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        
        // Announce first direction immediately
        announceRandomDirection()
        
        // Start direction timer
        scheduleNextDirection()
    }
    
    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        directionTimer?.invalidate()
        directionTimer = nil
        currentDirection = nil
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        directionTimer?.invalidate()
        directionTimer = nil
    }
    
    func resume() {
        guard !isRunning else { return }
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        
        scheduleNextDirection()
    }
    
    // MARK: - Private
    
    private func tick() {
        elapsedSeconds += 1
        
        if elapsedSeconds >= totalDurationMinutes * 60 {
            stop()
            speak("训练结束")
        }
    }
    
    private func scheduleNextDirection() {
        directionTimer?.invalidate()
        directionTimer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.announceRandomDirection()
                self?.scheduleNextDirection()
            }
        }
    }
    
    private func announceRandomDirection() {
        guard isRunning else { return }
        
        let directions = availableDirections
        var newDirection = directions.randomElement() ?? .front
        
        // Avoid repeating same direction
        if newDirection == currentDirection, directions.count > 1 {
            newDirection = directions.filter { $0 != currentDirection }.randomElement() ?? newDirection
        }
        
        currentDirection = newDirection
        directionsCount += 1
        speak(newDirection.voiceText)
    }
    
    private func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.2
        utterance.volume = 1.0
        synthesizer.speak(utterance)
    }
}
