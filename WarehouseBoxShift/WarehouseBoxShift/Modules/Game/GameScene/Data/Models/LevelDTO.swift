//  Created for WarehouseBoxShift in 2025
//  LevelDTO.swift
//

struct LevelDTO: Codable {
    let id: Int
    let field: FieldMeta
    let grid: [[CellObject?]]
}

struct LevelGrid {
    let id: Int
    let field: FieldMeta
    let size: Int
    let hintScheme: LevelHintScheme?
    var cells: [[CellState]]
    var heroPos: GridPos?
    
    subscript(_ p: GridPos) -> CellState {
        get { cells[p.y][p.x] }
        set { cells[p.y][p.x] = newValue }
    }
    
    func isInside(_ p: GridPos) -> Bool {
        p.x >= 0 && p.x < size && p.y >= 0 && p.y < size
    }
    
    func isSolved() -> Bool {
        for y in 0..<size {
            for x in 0..<size {
                let p = GridPos(x: x, y: y)
                let cell = self[p]
                
                guard case .target(let rule) = cell.ground else { continue }
                
                switch rule {
                    case .any:
                        guard case .block = cell.occupant else { return false }
                    case .only(let k):
                        guard case .block(let kind) = cell.occupant, kind == k else { return false }
                }
            }
        }
        return true
    }
}
