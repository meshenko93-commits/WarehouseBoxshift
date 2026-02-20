//  Created for WarehouseBoxShift in 2026
//  PopupController.swift
//

import SpriteKit

// MARK: - PopupController
final class PopupController {
    private let popup = PopupNode()

    var onConfirmed: (() -> Void)?
    var onCancelled: (() -> Void)?

    init() {
        popup.onAction = { [weak self] type, isLast in
            guard let self else { return }
            
            switch type {
                case .tutorial where isLast:
                    self.onConfirmed?()
                case .choose, .skip:
                    onConfirmed?()
                case .tutorial:
                    break
            }
        }
        
        popup.onClose = { [weak self] type in
            guard let self else { return }

            switch type {
                case .tutorial:
                    self.onConfirmed?()
                case .choose, .skip:
                    onCancelled?()
            }
        }
    }
    
    func present(in scene: SKScene, config: PopupConfig) {
        popup.present(in: scene, config: config)
    }

    func dismiss() {
        popup.dismiss()
    }
}
