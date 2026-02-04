import Foundation
import AVFoundation

final class SoundManager {
    static let shared = SoundManager()
    
    private var player: AVAudioPlayer?
    
    private init() {}
    
    func playWin() {
        playSound(named: "win")
    }
    
    func playLose() {
        playSound(named: "lose")
    }
    
    private func playSound(named name: String, withExtension ext: String = "wav") {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            print("⚠️ Sound file \(name).\(ext) not found in bundle")
            return
        }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.play()
        } catch {
            print("⚠️ Failed to play sound \(name): \(error.localizedDescription)")
        }
    }
}

