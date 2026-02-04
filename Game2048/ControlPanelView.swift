import SwiftUI

struct ControlPanelView: View {
    let onNewGame: () -> Void
    let onSettings: () -> Void
    let onScores: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            ControlButtonView(
                title: "Новая игра",
                icon: "arrow.counterclockwise",
                color: .orange,
                action: onNewGame
            )
            
            ControlButtonView(
                title: "Настройки",
                icon: "gear",
                color: .gray,
                action: onSettings
            )
            
            ControlButtonView(
                title: "Рекорды",
                icon: "list.number",
                color: .blue,
                action: onScores
            )
        }
    }
}

#Preview {
    ControlPanelView(
        onNewGame: {},
        onSettings: {},
        onScores: {}
    )
}
