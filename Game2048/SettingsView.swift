import SwiftUI
import Combine

struct SettingsView: View {
    @ObservedObject var game: GameLogic
    @Binding var isPresented: Bool
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Тема оформления")) {
                    Toggle(isOn: $isDarkMode) {
                        Text("Тёмная тема")
                    }
                }
                
                Section(header: Text("Размер игрового поля")) {
                    Picker("Размер", selection: Binding(
                        get: { game.boardSize },
                        set: { newSize in
                            game.changeBoardSize(newSize)
                        }
                    )) {
                        ForEach(GameSize.allCases) { size in
                            Text(size.description).tag(size.rawValue)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    Text("Изменение размера начнет новую игру")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Section {
                    Button(action: {
                        game.restartGame()
                        isPresented = false
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Начать новую игру")
                        }
                        .foregroundColor(.orange)
                    }
                }
            }
            .navigationTitle("Настройки")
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
}
