import Foundation

enum Direction: String, CaseIterable, Identifiable {
    case front = "前"
    case back = "后"
    case left = "左"
    case right = "右"
    case frontLeft = "左前"
    case frontRight = "右前"
    case backLeft = "左后"
    case backRight = "右后"
    
    var id: String { rawValue }
    
    var voiceText: String { rawValue }
    
    /// Standard 4 directions
    static let basic: [Direction] = [.front, .back, .left, .right]
    
    /// All 8 directions
    static let extended: [Direction] = Direction.allCases
}
