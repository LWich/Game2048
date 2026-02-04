import SwiftUI

struct GameBoardView: View {
    @ObservedObject var game: GameLogic
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let spacing: CGFloat = 8
            let totalSpacing = spacing * CGFloat(game.boardSize + 1)
            let tileSize = (size - totalSpacing) / CGFloat(game.boardSize)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.25))
                
                VStack(spacing: spacing) {
                    ForEach(0..<game.boardSize, id: \.self) { row in
                        HStack(spacing: spacing) {
                            ForEach(0..<game.boardSize, id: \.self) { col in
                                let tile = game.board[row][col]
                                TileView(tile: tile, size: tileSize)
                            }
                        }
                    }
                }
                .padding(spacing)
            }
            .frame(width: size, height: size)
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(.horizontal)
    }
}

struct TileView: View {
    let tile: Tile?
    let size: CGFloat
    
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(backgroundColor)
            
            if let tile = tile {
                Text("\(tile.value)")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundColor(textColor)
                    .minimumScaleFactor(0.3) // Автомасштабирование
                    .lineLimit(1)
            }
        }
        .frame(width: size, height: size)
        .scaleEffect(scale)
        
        .onAppear {
            setupAnimation()
        }
        .onChange(of: tile?.id) { _ in
            setupAnimation()
        }
    }
    
    private func setupAnimation() {
        guard let tile = tile else {
            scale = 1.0
            return
        }
        if tile.isNew {
            // Анимация появления: от 0.1 до 1.0 с пружинным эффектом
            scale = 0.1
            withAnimation(.spring(response: 0.3, dampingFraction:
                                    0.5)) {
                scale = 1.0
            }
        } else if tile.isMerged {
            // Анимация слияния: пульсация 1.0 → 1.15 → 1.0
            scale = 1.0
            withAnimation(.easeInOut(duration: 0.1)) {
                scale = 1.15
            }
            withAnimation(.easeInOut(duration: 0.15).delay(0.1)) {
                scale = 1.0
            }
        } else {
            scale = 1.0
        }
    }
    
    private var backgroundColor: Color {
        guard let tile = tile else {
            return Color.gray.opacity(0.15)
        }
        switch tile.value {
        case 2: return Color(red: 0.93, green: 0.89, blue: 0.85)
        case 4: return Color(red: 0.93, green: 0.88, blue: 0.78)
        case 8: return Color(red: 0.95, green: 0.69, blue: 0.47)
        case 16: return Color(red: 0.96, green: 0.58, blue: 0.39)
        case 32: return Color(red: 0.96, green: 0.49, blue: 0.37)
        case 64: return Color(red: 0.96, green: 0.37, blue: 0.23)
        case 128: return Color(red: 0.93, green: 0.81, blue: 0.45)
        case 256: return Color(red: 0.93, green: 0.80, blue: 0.38)
        case 512: return Color(red: 0.93, green: 0.78, blue: 0.31)
        case 1024: return Color(red: 0.93, green: 0.77, blue: 0.25)
        case 2048: return Color(red: 0.93, green: 0.76, blue: 0.18)
        default: return Color(red: 0.3, green: 0.3, blue: 0.3) // >
        2048
        }
    }
    
    private var textColor: Color {
        guard let tile = tile else { return .black }
        return tile.value <= 4 ? Color.black.opacity(0.7) : .white
    }
}
