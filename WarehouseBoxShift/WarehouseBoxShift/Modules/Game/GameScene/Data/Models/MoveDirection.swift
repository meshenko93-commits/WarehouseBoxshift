//  Created for WarehouseBoxShift in 2025
//  MoveDirection.swift
//


// MARK: - Direction
enum MoveDirection {
    case up, down, left, right

    var delta: (dx: Int, dy: Int) {
        switch self {
        case .up: return (0, 1)
        case .down: return (0, -1)
        case .left: return (-1, 0)
        case .right: return (1, 0)
        }
    }

    var isHorizontal: Bool { self == .left || self == .right }
}
