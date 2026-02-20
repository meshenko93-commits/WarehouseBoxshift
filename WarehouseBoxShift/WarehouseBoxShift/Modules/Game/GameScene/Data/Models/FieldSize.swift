//  Created for WarehouseBoxShift in 2025
//  FieldSize.swift
//

import Foundation

struct FieldMeta: Codable, Equatable {
    let size: FieldSize
    let skin: Int
}

extension FieldMeta {
    var backgroundAssetName: String {
        size.bgAssetName
    }

    var skinAssetName: String {
        size.skinAssetName(skin: skin)
    }
}

enum FieldSize: Int, Codable {
    case size5 = 5
    case size6 = 6

    var gridSize: Int { rawValue }

    var bgAssetName: String {
        switch self {
        case .size5: return "game_field_bg_5x5"
        case .size6: return "game_field_bg_6x6"
        }
    }

    func skinAssetName(skin: Int) -> String {
        switch self {
        case .size5:
            return "game_field_5x5_\(skin)"
        case .size6:
            return "game_field_6x6_\(skin)"
        }
    }
}
