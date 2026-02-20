//  Created for WarehouseBoxShift in 2025
//  GroundNode.swift
//

import SpriteKit

// MARK: - GroundNode
final class GroundNode: SKSpriteNode {
    let pos: GridPos
    
    init(textureName: String, pos: GridPos) {
        self.pos = pos
        super.init(texture: SKTexture(imageNamed: textureName), color: .clear, size: .zero)
        name = textureName
    }
    required init?(coder: NSCoder) { fatalError() }
}
