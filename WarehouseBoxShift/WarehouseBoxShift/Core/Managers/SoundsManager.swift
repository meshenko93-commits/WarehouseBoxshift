
//SoundsManager.swift

import Foundation
import SpriteKit
import AVFoundation
import SwiftUI
import Combine

enum SoundName: String {
    case click
    case purchase
    case fall
    case hint
    case lose
    case win
    case salut
    case choose
    case choosed
    case move
    case skip

    var file: String {
        self.rawValue
    }
}

@MainActor
final class SoundsManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = SoundsManager()
    
    @ObservedObject var storage = StorageService.shared
    @Published var isSoundEnabled: Bool = true
    
    private var soundPlayers: [AVAudioPlayer] = []
    
    private override init() {
        super.init()
        isSoundEnabled = storage.soundsEnable
    }
    
    func playSound(_ named: SoundName) {
        guard storage.soundsEnable,
              let url = Bundle.main.url(forResource: named.file, withExtension: "wav")
        else { return }
        
        do {
            let soundPlayer = try AVAudioPlayer(contentsOf: url)
            soundPlayer.volume = 0.9
            soundPlayer.prepareToPlay()
            soundPlayer.delegate = self
            soundPlayer.play()
            soundPlayers.append(soundPlayer)
        } catch {
            print("Sound error:", error)
        }
    }
    
    func toggle() {
        storage.soundsEnable.toggle()
        isSoundEnabled = storage.soundsEnable
    }
    
    static func preload() {
        _ = SoundsManager.shared
    }
    
    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if let index = soundPlayers.firstIndex(of: player) {
            soundPlayers.remove(at: index)
        }
    }
}
