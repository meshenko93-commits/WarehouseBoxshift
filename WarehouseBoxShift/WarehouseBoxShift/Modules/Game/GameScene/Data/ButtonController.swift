//  Created for WarehouseBoxShift in 2026
//  ButtonController.swift
//

import Foundation
import SpriteKit

final class ButtonController {
    private struct Entry {
        let node: ButtonNode
        var state: ButtonState
        let key: GameButton
    }
    
    private var entries: [GameButton: Entry] = [:]
    
    // MARK: - Registration
    func register(_ button: GameButton, node: ButtonNode, initialState: ButtonState) {
        let entry = Entry(node: node, state: initialState, key: button)
        entries[button] = entry
        applyState(for: button)
    }
    
    private func applyState(for key: GameButton) {
        guard let entry = entries[key] else { return }
        
        let node = entry.node
        
        switch entry.state {
            case .enabled:
                node.setEnabled(
                    true,
                    active: key.activeTextureName,
                    disabled: key.disabledTextureName
                )
                
            case .disabled:
                node.setEnabled(
                    false,
                    active: key.activeTextureName,
                    disabled: key.disabledTextureName
                )
                
            case .unavailable:
                node.setEnabled(
                    false,
                    active: key.activeTextureName,
                    disabled: key.disabledTextureName
                )
        }
        entries[key] = entry
    }
    
    func enable(_ button: GameButton) {
        guard var entry = entries[button],
              entry.state != .unavailable else { return }
        
        entry.state = .enabled
        entries[button] = entry
        applyState(for: button)
    }
    
    func disable(_ button: GameButton) {
        guard var entry = entries[button],
              entry.state != .unavailable else { return }
        
        entry.state = .disabled
        entries[button] = entry
        applyState(for: button)
    }
    
    func lock(_ button: GameButton) {
        guard var entry = entries[button] else { return }
        
        entry.state = .unavailable
        entries[button] = entry
        applyState(for: button)
    }
    
    func unlock(_ button: GameButton) {
        guard var entry = entries[button] else { return }
        
        entry.state = .disabled
        entries[button] = entry
        applyState(for: button)
    }
    
    func enableAll() {
        entries.keys.forEach { enable($0) }
    }
    
    func disableAll() {
        entries.keys.forEach { disable($0) }
    }
    
    func disable(_ buttons: [GameButton]) {
        buttons.forEach { disable($0) }
    }
    
    func enable(_ buttons: [GameButton]) {
        buttons.forEach { enable($0) }
    }
}

