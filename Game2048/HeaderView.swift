import SwiftUI

struct HeaderView: View {
    let score: Int
    let bestScore: Int
    let moves: Int
    
    var body: some View {
        VStack(spacing: 12) {
            Text("2048")
                .font(.system(size: 52, weight: .bold))
                .foregroundColor(.orange)
            
            HStack(spacing: 12) {
                ScoreBoxView(title: "СЧЕТ", value: score, color: .gray)
                ScoreBoxView(title: "ЛУЧШИЙ", value: bestScore, color: .orange)
                ScoreBoxView(title: "ХОДЫ", value: moves, color: .blue)
            }
        }
    }
}

#Preview {
    HeaderView(score: 10, bestScore: 10, moves: 10)
}
