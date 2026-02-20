//  Created for WarehouseBoxShift in 2025
//  BoostView.swift
//

import Foundation

struct BoostItem: Identifiable {
    let type: BoostType
    var count: Int
    var coins: Int

    var isFull: Bool { count >= type.maxCount }
    var canAfford: Bool { coins >= type.price }
    var state: BoostIconState {
        if isFull { return .full }
        return canAfford ? .buyable : .disabled
    }
    var iconName: String { type.iconName(for: state) }

    var id: String { type.id }
}
