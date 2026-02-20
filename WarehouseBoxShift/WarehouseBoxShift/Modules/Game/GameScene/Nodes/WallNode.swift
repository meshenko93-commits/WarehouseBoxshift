//  Created for WarehouseBoxShift in 2025
//  WallNode.swift
//

import SpriteKit

// MARK: - WallNode
final class WallNode: SKSpriteNode, GridEntityNode {
    var gridPos: GridPos
    let kind: WallKind
    
    init(kind: WallKind, pos: GridPos) {
        self.kind = kind
        self.gridPos = pos
        super.init(texture: SKTexture(imageNamed: kind.image), color: .clear, size: .zero)
        name = "wall_\(kind.rawValue)"
    }
    required init?(coder: NSCoder) { fatalError() }
}
