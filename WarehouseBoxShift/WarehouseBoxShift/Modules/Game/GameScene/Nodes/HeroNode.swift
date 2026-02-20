//  Created for WarehouseBoxShift in 2025
//  HeroNode.swift
//

import SpriteKit

protocol GridEntityNode where Self: SKSpriteNode {
    var gridPos: GridPos { get set }
}

// MARK: - HeroNode
final class HeroNode: SKSpriteNode, GridEntityNode {
    var gridPos: GridPos

    private let textures: HeroTextures

    private let stayKey = "hero.stay"
    private let walkKey = "hero.walk"

    init(pos: GridPos, mode: GameMode) {
        self.gridPos = pos
        self.textures = mode.heroTextures
        super.init(texture: textures.stay.first, color: .clear, size: .zero)
        name = "hero"
        startIdle()
    }

    required init?(coder: NSCoder) { fatalError() }

    func startIdle() {
        removeAction(forKey: walkKey)
        if action(forKey: stayKey) != nil { return }

        let stayTextures = textures.stay
        let setIdleTex = SKAction.setTexture(stayTextures[1])
        let blink = SKAction.animate(with: stayTextures, timePerFrame: 0.25)
        let wait = SKAction.wait(forDuration: 1.5)
        let sequence = SKAction.sequence([setIdleTex, wait, blink])
        let repeatForever = SKAction.repeatForever(sequence)
        run(repeatForever, withKey: stayKey)
    }


    func startWalk(direction: MoveDirection) {
        removeAction(forKey: stayKey)

        let textures: [SKTexture]
        switch direction {
            case .up:
                textures = self.textures.walkUp
                xScale = abs(xScale)
            case .down:
                textures = self.textures.walkDown
                xScale = abs(xScale)
            case .left:
                textures = self.textures.walkLeft
                xScale = abs(xScale)
            case .right:
                textures = self.textures.walkLeft
                xScale = -abs(xScale)
        }
        run(.repeatForever(.animate(with: textures, timePerFrame: 0.25)), withKey: walkKey)
    }
}

struct HeroTextures {
    let stay: [SKTexture]
    let walkUp: [SKTexture]
    let walkDown: [SKTexture]
    let walkLeft: [SKTexture]

    init(prefix: String) {
        stay = [
            SKTexture(imageNamed: "\(prefix)_stay_2"),
            SKTexture(imageNamed: "\(prefix)_stay_1")
        ]
        walkUp = [
            SKTexture(imageNamed: "\(prefix)_walk_up_1"),
            SKTexture(imageNamed: "\(prefix)_walk_up_2")
        ]
        walkDown = [
            SKTexture(imageNamed: "\(prefix)_walk_down_1"),
            SKTexture(imageNamed: "\(prefix)_walk_down_2")
        ]
        walkLeft = [
            SKTexture(imageNamed: "\(prefix)_walk_left_1"),
            SKTexture(imageNamed: "\(prefix)_walk_left_2")
        ]
    }
}
