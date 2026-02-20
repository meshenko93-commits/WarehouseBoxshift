//  Created for WarehouseBoxShift in 2025
//  CellObject.swift
//

import Foundation

struct CellState: Equatable {
    var ground: Ground
    var occupant: Occupant
}

enum CellObject: String, Codable {
    // ground
    case hole
    case target
    case target_cube_1, target_cube_2, target_cube_3

    // actors/obstacles
    case wall_1, wall_2, wall_3
    case block_1, block_2, block_3
    case hero
}

enum Ground: Equatable {
    case empty
    case hole(state: HoleState)
    case target(TargetRule)
}

enum HoleState: Equatable {
    case open
    case plugged(by: BlockKind)
}

enum TargetRule: Equatable {
    case any
    case only(BlockKind)
}

enum BlockKind: Int, Equatable {
    case b1 = 1, b2 = 2, b3 = 3
    
    var image: String {
        switch self {
            case .b1: return "block_1"
            case .b2: return "block_2"
            case .b3: return "block_3"
        }
    }
}

enum Occupant: Equatable {
    case none
    case wall(WallKind)
    case hero
    case block(BlockKind)
}

enum WallKind: Int, Equatable {
    case w1 = 1, w2 = 2, w3 = 3
    
    var image: String {
        switch self {
            case .w1: return "wall_1"
            case .w2: return "wall_2"
            case .w3: return "wall_3"
        }
    }
}

struct HintInfo: Equatable {
    let order: Int
    let target: GridPos
}
