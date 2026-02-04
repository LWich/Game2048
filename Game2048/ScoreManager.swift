import Foundation
import Combine

struct ScoreRecord: Identifiable, Codable, Comparable {
    let id = UUID()
    let score: Int
    let moves: Int
    let boardSize: Int
    let date: Date
    let didWin: Bool

    static func < (lhs: ScoreRecord, rhs: ScoreRecord) -> Bool {
        lhs.score < rhs.score
    }
}

class ScoreManager: ObservableObject {
    static let shared = ScoreManager()
    
    private let scoresKey = "highScores"
    
    @Published var scores: [ScoreRecord] = []
    
    private init() {
        loadScores()
    }
    
    func addScore(score: Int, moves: Int, boardSize: Int, didWin: Bool) {
        let record = ScoreRecord(
            score: score,
            moves: moves,
            boardSize: boardSize,
            date: Date(),
            didWin: didWin
        )
        
        scores.append(record)
        scores.sort(by: >)
        scores = Array(scores.prefix(10))
        
        saveScores()
    }
    
    func getBestScore(for size: Int) -> Int {
        scores
            .filter { $0.boardSize == size }
            .map { $0.score }
            .max() ?? 0
    }
    
    func clearScores() {
        scores.removeAll()
        saveScores()
    }
    
    private func saveScores() {
        if let encoded = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(encoded, forKey: scoresKey)
        }
    }
    
    private func loadScores() {
        guard let data = UserDefaults.standard.data(forKey: scoresKey) else {
            return
        }
        
        guard let decoded = try? JSONDecoder().decode([ScoreRecord].self, from: data) else {
            return
        }
        
        scores = decoded
    }
}
