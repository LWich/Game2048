import SwiftUI
import Foundation

struct Tile: Identifiable, Equatable {
    let id = UUID()
    
    var value: Int
    
    var isNew: Bool = false
    var isMerged: Bool = false
    
    static func == (lhs: Tile, rhs: Tile) -> Bool {
        lhs.id == rhs.id && lhs.value == rhs.value
    }
}

enum MoveDirection {
    case up
    case down
    case left
    case right
}

enum GameSize: Int, CaseIterable, Identifiable {
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    
    var id: Int { rawValue }
    
    var description: String {
        "\(rawValue)x\(rawValue)"
    }
}
