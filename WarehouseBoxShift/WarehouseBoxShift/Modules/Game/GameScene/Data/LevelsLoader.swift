//  Created for WarehouseBoxShift in 2025
//  BaseCode.swift
//

import Foundation

final class LevelsLoader {
    private let parser: LevelParser

    init(hints: HintProviding = HintsRepository()) {
        self.parser = LevelParser(hints: hints)
    }

    func loadLevel(named name: String) throws -> LevelGrid {
        let data = try loadJSON(named: name)
        return try parser.parse(data: data)
    }

    private func loadJSON(named name: String) throws -> Data {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            throw LevelsLoaderError.fileNotFound(name)
        }
        do { return try Data(contentsOf: url) }
        catch { throw LevelsLoaderError.unreadableData(name) }
    }
}

// MARK: - Loader from Bundle (SpriteKit app тоже использует Bundle.main)
final class LevelParser {
    private let hints: HintProviding

    init(hints: HintProviding) {
        self.hints = hints
    }

    func parse(data: Data) throws -> LevelGrid {
        let dto = try JSONDecoder().decode(LevelDTO.self, from: data)

        let expected = dto.field.size.gridSize
        guard dto.grid.count == expected, dto.grid.allSatisfy({ $0.count == expected }) else {
            throw LevelParseError.invalidGrid
        }

        var cells = Array(
            repeating: Array(repeating: CellState(ground: .empty, occupant: .none), count: expected),
            count: expected
        )
        var heroPos: GridPos?

        for y in 0..<expected {
            for x in 0..<expected {
                let jsonY = expected - 1 - y
                let obj = dto.grid[jsonY][x]
                let p = GridPos(x: x, y: y)

                let state = decodeCellObject(obj)
                cells[y][x] = state

                if case .hero = state.occupant { heroPos = p }
            }
        }
        guard heroPos != nil else { throw LevelParseError.missingHero }

        let hints = hints.scheme(for: dto.id)

        return LevelGrid(
            id: dto.id,
            field: dto.field,
            size: expected,
            hintScheme: hints,
            cells: cells,
            heroPos: heroPos
        )
    }
    
    private func decodeCellObject(_ obj: CellObject?) -> CellState {
        guard let obj else { return CellState(ground: .empty, occupant: .none) }
        switch obj {
            case .hole:          return CellState(ground: .hole(state: .open), occupant: .none)
            case .target:        return CellState(ground: .target(.any), occupant: .none)
            case .target_cube_1: return CellState(ground: .target(.only(.b1)), occupant: .none)
            case .target_cube_2: return CellState(ground: .target(.only(.b2)), occupant: .none)
            case .target_cube_3: return CellState(ground: .target(.only(.b3)), occupant: .none)
                
            case .wall_1:        return CellState(ground: .empty, occupant: .wall(.w1))
            case .wall_2:        return CellState(ground: .empty, occupant: .wall(.w2))
            case .wall_3:        return CellState(ground: .empty, occupant: .wall(.w3))
                
            case .block_1:       return CellState(ground: .empty, occupant: .block(.b1))
            case .block_2:       return CellState(ground: .empty, occupant: .block(.b2))
            case .block_3:       return CellState(ground: .empty, occupant: .block(.b3))
            case .hero:          return CellState(ground: .empty, occupant: .hero)
        }
    }
}

// MARK: - Errors
enum LevelsLoaderError: Error, CustomStringConvertible {
    case fileNotFound(String)
    case unreadableData(String)

    var description: String {
        switch self {
        case .fileNotFound(let name):
            return "Level file '\(name).json' not found in bundle"
        case .unreadableData(let name):
            return "Cannot read data from '\(name).json'"
        }
    }
}

enum LevelParseError: Error, CustomStringConvertible {
    case invalidGrid
    case missingHero

    var description: String {
        switch self {
        case .invalidGrid:
            return "Grid size does not match field size"
        case .missingHero:
            return "Hero is missing in level JSON"
        }
    }
}
