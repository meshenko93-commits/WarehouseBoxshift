//  Created for WarehouseBoxShift in 2026
//  GameButton.swift
//

import Foundation

enum GameButton {
    case up
    case down
    case left
    case right
    case undo
    case boost1
    case boost2
    case boost3

    var activeTextureName: String {
        switch self {
        case .up:     return "btn_up"
        case .down:   return "btn_down"
        case .left:   return "btn_left"
        case .right:  return "btn_right"
        case .undo:   return "btn_undo"
        case .boost1: return "btn_boost_1"
        case .boost2: return "btn_boost_2"
        case .boost3: return "btn_boost_3"
        }
    }

    var disabledTextureName: String {
        "\(activeTextureName)_disabled"
    }
}

enum ButtonState {
    case enabled        
    case disabled       
    case unavailable    
}
