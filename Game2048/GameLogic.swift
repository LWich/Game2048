import Foundation
import Combine

class GameLogic: ObservableObject {
    @Published var board: [[Tile?]] = []
    
    @Published var score: Int = 0
    
    @Published var movesCount: Int = 0
    
    @Published var isGameOver: Bool = false
    
    @Published var didWin: Bool = false
    
    @Published var hasReached2048: Bool = false
    
    @Published var boardSize: Int = 4
    
    init(size: Int = 4) {
        self.boardSize = size
        setupGame()
    }
    
    func setupGame(size: Int? = nil) {
        if let newSize = size {
            boardSize = newSize
        }
        
        board = Array(
            repeating: Array(
                repeating: nil,
                count: boardSize
            ),
            count: boardSize
        )
        
        score = 0
        movesCount = 0
        isGameOver = false
        didWin = false
        hasReached2048 = false
        
        addRandomTile()
        addRandomTile()
    }
    
    func restartGame() {
        setupGame()
    }
    
    func changeBoardSize(_ size: Int) {
        setupGame(size: size)
    }
    
    func move(_ direction: MoveDirection) {
        guard !isGameOver else { return }
        
        let previousBoard = board
        var pointsEarned = 0
        
        switch direction {
        case .left:
            (board, pointsEarned) = moveLeft(board)
        case .right:
            (board, pointsEarned) = moveRight(board)
        case .up:
            (board, pointsEarned) = moveUp(board)
        case .down:
            (board, pointsEarned) = moveDown(board)
        }
        
        let moved = (board != previousBoard)
        
        if moved {
            score += pointsEarned
            movesCount += 1
        }
        
        checkForWin()
        
        resetAnimationFlags()
        
        addRandomTile()
        
        let gameOver = isGameOverCheck()
        isGameOver = gameOver
        
        if gameOver && !hasReached2048 {
            SoundManager.shared.playLose()
        }
    }
    
    private func moveRight(_ board: [[Tile?]]) -> ([[Tile?]], Int) {
        var newBoard = board
        var totalPoints = 0
        
        for row in 0..<boardSize {
            var line = newBoard[row].compactMap { $0 }
            
            let (mergedLine, points) = merge(line)
            totalPoints += points
            
            let newLine = Array(repeating: nil as Tile?, count: boardSize - mergedLine.count) + mergedLine
            
            newBoard[row] = newLine
        }
        
        return (newBoard, totalPoints)
    }
    
    private func moveLeft(_ board: [[Tile?]]) -> ([[Tile?]], Int) {
        var newBoard = board
        var totalPoints = 0
        
        for row in 0..<boardSize {
            var line = newBoard[row].compactMap { $0 }
            
            let (mergedLine, points) = merge(line)
            totalPoints += points
            
            let newLine = mergedLine + Array(repeating: nil as Tile?, count: boardSize - mergedLine.count)
            
            newBoard[row] = newLine
        }
        
        return (newBoard, totalPoints)
    }
    
    private func moveUp(_ board: [[Tile?]]) -> ([[Tile?]], Int) {
        var newBoard = board
        var totalPoints = 0
        
        for col in 0..<boardSize {
            var line: [Tile] = []
            for row in 0..<boardSize {
                if let tile = newBoard[row][col] {
                    line.append(tile)
                }
            }
            
            let (mergedLine, points) = merge(line)
            totalPoints += points
            
            for row in 0..<boardSize {
                if row < mergedLine.count {
                    newBoard[row][col] = mergedLine[row]
                } else {
                    newBoard[row][col] = nil as Tile?
                }
            }
        }
        
        return (newBoard, totalPoints)
    }
    
    private func moveDown(_ board: [[Tile?]]) -> ([[Tile?]], Int) {
        var newBoard = board
        var totalPoints = 0
        for col in 0..<boardSize {
            // Собираем столбец снизу вверх
            var line: [Tile] = []
            for row in (0..<boardSize).reversed() {
                if let tile = newBoard[row][col] {
                    line.append(tile)
                }
            }
            let (mergedLine, points) = merge(line)
            totalPoints += points
            // Записываем снизу вверх
            for row in (0..<boardSize).reversed() {
                let index = boardSize - 1 - row // Обратный индекс
                if index < mergedLine.count {
                    newBoard[row][col] = mergedLine[index]
                } else {
                    newBoard[row][col] = nil
                }
            }
        }
        return (newBoard, totalPoints)
    }
    
    private func merge(_ line: [Tile]) -> ([Tile], Int) {
        guard line.count > 1 else { return (line, 0) }
        
        var newLine: [Tile] = []
        var points = 0
        var i = 0
        
        while i < line.count {
            if i < line.count - 1 && line[i].value == line[i+1].value {
                var mergedTile = line[i]
                mergedTile.value *= 2
                mergedTile.isMerged = true
                
                newLine.append(mergedTile)
                points += mergedTile.value
                
                i += 2
            } else {
                newLine.append(line[i])
                
                i += 1
            }
        }
        
        return (newLine, points)
    }
    
    private func addRandomTile() {
        var emptyCells: [(Int, Int)] = []
        
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                if board[row][col] == nil {
                    emptyCells.append((row, col))
                }
            }
        }
        
        guard !emptyCells.isEmpty else { return }
        
        let randomIndex = Int.random(in: 0..<emptyCells.count)
        let (row, col) = emptyCells[randomIndex]
        
        let value = Double.random(in: 0...1) < 0.9 ? 2 : 4
        
        var newTile = Tile(value: value)
        newTile.isNew = true
        
        board[row][col] = newTile
    }
    
    private func checkForWin() {
        guard !hasReached2048 else { return }
        
        for row in board {
            for tile in row {
                if let tile = tile, tile.value == 2048 {
                    hasReached2048 = true
                    didWin = true
                    
                    SoundManager.shared.playWin()
                    
                    return
                }
            }
        }
    }
    
    private func resetAnimationFlags() {
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                board[row][col]?.isNew = false
                board[row][col]?.isMerged = false
            }
        }
    }
    
    private func isGameOverCheck() -> Bool {
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                if board[row][col] == nil {
                    return false
                }
            }
        }
        
        for row in 0..<boardSize {
            for col in 0..<boardSize {
                let currentValue = board[row][col]?.value
                
                if col < boardSize - 1 {
                    if board[row][col + 1]?.value == currentValue {
                        return false
                    }
                }
                
                if row < boardSize - 1 {
                    if board[row + 1][col]?.value == currentValue {
                        return false
                    }
                }
            }
        }
        
        return true
    }
}
