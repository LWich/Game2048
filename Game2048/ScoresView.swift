import SwiftUI

struct ScoresView: View {
    @Binding var isPresented: Bool
    @StateObject private var scoreManager = ScoreManager.shared
    
    var body: some View {
        NavigationView {
            List {
                if scoreManager.scores.isEmpty {
                    Section {
                        Text("Пока нет рекордов")
                            .font(.headline)
                            .foregroundColor(.gray)
                            .italic()
                            .frame(maxWidth: .infinity,
                            alignment: .center)
                            .padding()
                    }
                } else {
                    ForEach(scoreManager.scores) { record in
                        ScoreRow(record: record)
                    }
                    
                    Section {
                        Button(action: {
                            scoreManager.clearScores()
                        }) {
                            HStack {
                                Image(systemName: "trash")
                                Text("Очистить историю")
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }
        }
        .navigationTitle("Рекорды")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Готово") {
                    isPresented = false
                }
            }
        }
    }
}

struct ScoreRow: View {
    let record: ScoreRecord
    
    var body: some View {
        HStack(spacing: 12) {
            // Левая часть: основная информация
            VStack(alignment: .leading, spacing: 4) {
                Text(
                    String(
                        format: NSLocalizedString("%d очков", comment: ""),
                        record.score
                    )
                )
                    .font(.headline)
                HStack(spacing: 8) {
                    Label("\(record.moves)"
                          , systemImage:
                            "arrow.forward")
                    .font(.caption)
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(record.boardSize)×\(record.boardSize)")
                        .font(.caption)
                }
                .foregroundColor(.gray)
            }
            Spacer()
            // Правая часть: статус и дата
            VStack(alignment: .trailing, spacing: 4) {
                if record.didWin {
                    Text("🏆 Победа!")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
                Text(record.date, style: .date)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
}
