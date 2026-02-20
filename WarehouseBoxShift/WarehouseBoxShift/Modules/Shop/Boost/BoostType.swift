//  Created for WarehouseBoxShift in 2025
//  BoostType.swift
//

import Foundation

// MARK: - BoostType
enum BoostType: String, CaseIterable, Identifiable, Codable {
    case skip
    case choose
    case hint
    
    var id: String { rawValue }
    
    var price: Int {
        switch self {
            case .choose, .skip: return 1000
            case .hint:          return 500
        }
    }
    
    var maxCount: Int { 5 }
    
    var baseIcon: String {
        switch self {
            case .skip:   return "boost_item_1"
            case .choose: return "boost_item_2"
            case .hint:   return "boost_item_3"
        }
    }
    
    func iconName(for state: BoostIconState) -> String {
        switch state {
            case .buyable:  return baseIcon
            case .disabled: return baseIcon + "_disabled"
            case .full:     return baseIcon + "_full"
        }
    }
}

enum BoostIconState {
    case buyable
    case disabled
    case full
}
