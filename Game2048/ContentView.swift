//
//  ContentView.swift
//  Game2048
//
//  Created by Стрельчения Илья on 26.01.2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameLogic()
    
    @StateObject private var scoreManager = ScoreManager.shared
    
    @State private var showingSettings = false
    @State private var showingScores = false
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    var body: some View {
        NavigationView {
            ZStack {
                (isDarkMode
                 ? Color(red: 0.07, green: 0.09, blue: 0.12)
                 : Color(red: 0.98, green: 0.97, blue: 0.94))
                .ignoresSafeArea()
                
                VStack(spacing: 12) {
                    HeaderView(
                        score: game.score,
                        bestScore: scoreManager.getBestScore(for: game.boardSize),
                        moves: game.movesCount
                    )
                    
                    ControlPanelView(
                        onNewGame: { game.restartGame() },
                        onSettings: { showingSettings = true },
                        onScores: { showingScores = true }
                    )
                    .padding(.horizontal, 15)
                    
                    GameBoardView(game: game)
                        .gesture(
                            DragGesture()
                                .onEnded { gesture in
                                    handleSwipe(gesture)
                                }
                        )
                }
                .padding()
            }
            
            // === МОДАЛЬНЫЕ ОКНА ===
            .sheet(isPresented: $showingSettings) {
                SettingsView(game: game, isPresented:
                                $showingSettings)
            }
            .sheet(isPresented: $showingScores) {
                ScoresView(isPresented: $showingScores)
            }
            // === АЛЕРТЫ ===
            .alert("Поздравляем!", isPresented: $game.didWin) {
                Button("Продолжить", role: .cancel) { }
            } message: {
                Text("Вы достигли 2048! Можете продолжить или начать заново.")
            }
            
            .alert("Игра окончена", isPresented: $game.isGameOver) {
                Button("Начать заново") {
                    scoreManager.addScore(
                        score: game.score,
                        moves: game.movesCount,
                        boardSize: game.boardSize,
                        didWin: game.hasReached2048
                    )
                    game.restartGame()
                }
            } message: {
                Text(
                    String(
                        format: NSLocalizedString("Счет: %d\nХодов: %d", comment: ""),
                        game.score,
                        game.movesCount
                    )
                )
            }
        }
    }
    
    private func handleSwipe(_ gesture: DragGesture.Value) {
        let horizontal = gesture.translation.width
        let vertical = gesture.translation.height
        
        // Определяем доминирующее направление
        if abs(horizontal) > abs(vertical) {
            // Горизонтальный свайп
            if horizontal < 0 {
                game.move(.left)
            } else {
                game.move(.right)
            }
        } else {
            // Вертикальный свайп
            if vertical < 0 {
                game.move(.up)
            } else {
                game.move(.down)
            }
        }
    }
}

#Preview {
    ContentView()
}
