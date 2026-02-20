//  Created for WarehouseBoxShift in 2025
//  ShopType.swift
//

import Foundation

enum ShopTab {
    case coins
    case boosts
    
    var title: HeaderTitle {
        switch self {
            case .coins: return .coins
            case .boosts: return .boosts
        }
    }
}
