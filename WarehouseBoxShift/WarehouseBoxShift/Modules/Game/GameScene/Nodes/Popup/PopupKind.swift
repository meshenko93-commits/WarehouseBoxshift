//  Created for WarehouseBoxShift in 2026
//  PopupKind.swift
//


import SpriteKit

enum PopupNodeType: Equatable {
    case tutorial
    case skip
    case choose
}

struct PopupConfig {
    let type: PopupNodeType

    /// Для tutorial = 4, для остальных = 1
    let backgrounds: [SKTexture]

    /// Кнопки
    let closeTexture: SKTexture
    let actionTexture: SKTexture

    /// Если нужно иное действие на последнем слайде tutorial (например START)
    let actionLastTexture: SKTexture?

    init(type: PopupNodeType,
         backgrounds: [SKTexture],
         closeTexture: SKTexture = .init(image: .btnExit),
         actionTexture: SKTexture,
         actionLastTexture: SKTexture? = nil) {
        self.type = type
        self.backgrounds = backgrounds
        self.closeTexture = closeTexture
        self.actionTexture = actionTexture
        self.actionLastTexture = actionLastTexture
    }
}
