//SKAction+extension.swift

import SpriteKit
import SwiftUI

extension SKAction {
    static func soundAction(with soundName: SoundName) -> SKAction {
        @AppStorage("sounds_enable") var soundsEnable: Bool = true
        guard soundsEnable else { return SKAction.run {} }
        return SKAction.playSoundFileNamed(soundName.file, waitForCompletion: false)
    }
}
