//  Created for WarehouseBoxShift in 2025
//  BlockNode.swift
//

import SpriteKit

// MARK: - BlockNode
final class BlockNode: SKSpriteNode, GridEntityNode {
    var gridPos: GridPos
    let kind: BlockKind
    var hintInfo: HintInfo?

    init(kind: BlockKind, pos: GridPos) {
        self.kind = kind
        self.gridPos = pos
        super.init(texture: SKTexture(imageNamed: kind.image), color: .clear, size: .zero)
        name = "block_\(kind.rawValue)"
    }
    required init?(coder: NSCoder) { fatalError() }
}
