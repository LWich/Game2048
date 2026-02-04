//
//  Game2048App.swift
//  Game2048
//
//  Created by Стрельчения Илья on 26.01.2026.
//

import SwiftUI

@main
struct Game2048App: App {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
