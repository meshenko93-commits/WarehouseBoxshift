//  Created for WarehouseBoxShift in 2026
//  PopupNode.swift
//

import SpriteKit

// MARK: - PopupNode
final class PopupNode: SKNode {
    private let dimNode = SKSpriteNode()
    private let panelNode = SKSpriteNode()

    private var closeButton: ButtonNode!
    private var actionButton: ButtonNode!

    private var config: PopupConfig!
    private var pageIndex: Int = 0

    var onClose: ((_ type: PopupNodeType) -> Void)?
    var onAction: ((_ type: PopupNodeType, _ isLast: Bool) -> Void)?
    
    override init() {
        super.init()
        dimNode.zPosition = 0
        panelNode.zPosition = 1
        addChild(dimNode)
        addChild(panelNode)
    }

    required init?(coder: NSCoder) { fatalError() }

    func present(in scene: SKScene, config: PopupConfig) {
        self.config = config
        self.pageIndex = 0

        position = .zero
        zPosition = 10
        scene.addChild(self)
        
        dimNode.texture = .init(image: .bgNotification)
        dimNode.size = scene.size
        dimNode.position = .zero
        dimNode.alpha = 0

        closeButton?.removeFromParent()
        actionButton?.removeFromParent()

        closeButton = ButtonNode(texture: config.closeTexture)
        actionButton = ButtonNode(texture: config.actionTexture)

        closeButton.action = { [weak self] in
            guard let self else { return }
            self.dismiss()
            self.onClose?(self.config.type)
        }

        actionButton.action = { [weak self] in
            self?.handleAction()
        }
        panelNode.addChild(closeButton)
        panelNode.addChild(actionButton)

        applyPage(animated: false)
        animateIn(scene: scene)
    }

    func dismiss() {
        guard let scene else {
            removeFromParent()
            return
        }
        let endY = -scene.size.height * 0.6
        dimNode.run(.fadeOut(withDuration: 0.15))

        let moveDown = SKAction.move(to: CGPoint(x: 0, y: endY), duration: 0.18)
        moveDown.timingMode = .easeIn
        panelNode.run(moveDown) { [weak self] in
            self?.removeFromParent()
        }
    }

    private func handleAction() {
        let isLast = pageIndex == config.backgrounds.count - 1
        onAction?(config.type, isLast)

        guard !isLast else {
            dismiss()
            return
        }
        pageIndex += 1
        applyPage(animated: true)
    }

    private func applyPage(animated: Bool) {
        let bg = config.backgrounds[pageIndex]

        let apply = { [weak self] in
            guard let self else { return }
            self.panelNode.texture = bg
            self.panelNode.size = bg.size()
            self.updateActionTextureIfNeeded()
            self.layoutButtons()
        }

        if animated {
            panelNode.run(.fadeOut(withDuration: 0.08)) {
                apply()
                self.panelNode.run(.fadeIn(withDuration: 0.08))
            }
        } else {
            apply()
        }
    }

    private func updateActionTextureIfNeeded() {
        let isLastTutorial = (config.type == .tutorial) && (pageIndex == config.backgrounds.count - 1)

        if isLastTutorial, let last = config.actionLastTexture {
            actionButton.texture = last
            actionButton.size = last.size()
        } else {
            actionButton.texture = config.actionTexture
            actionButton.size = config.actionTexture.size()
        }
    }

    private func layoutButtons() {
        closeButton.position = CGPoint(
            x: panelNode.size.width / 2 - 8,
            y: panelNode.size.height / 2 - 8
        )
        actionButton.position = CGPoint(
            x: 0,
            y: -panelNode.size.height / 2 + actionButton.size.height / 2 + 24
        )
    }

    private func animateIn(scene: SKScene) {
        let startY = -scene.size.height * 0.6
        panelNode.position = CGPoint(x: 0, y: startY)

        dimNode.run(.fadeAlpha(to: 1, duration: 0.15))

        let moveUp = SKAction.move(to: .zero, duration: 0.22)
        moveUp.timingMode = .easeOut
        panelNode.run(moveUp)
    }
}

import SwiftUI
#Preview {
    GameView(viewModel: .init(launchContext: .init(mode: .classic, level: 1)))
}
