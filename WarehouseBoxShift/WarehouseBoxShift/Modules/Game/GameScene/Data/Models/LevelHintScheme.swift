//  Created for WarehouseBoxShift in 2026
//  LevelHintScheme.swift
//


protocol HintProviding {
    func scheme(for levelNumber: Int) -> LevelHintScheme?
}

final class HintsRepository: HintProviding {
    private let schemes: [Int: LevelHintScheme] = [
        1: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 2): HintInfo(order: 1, target: GridPos(x: 3, y: 2)),
        ]),
        2: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 2): HintInfo(order: 1, target: GridPos(x: 1, y: 1)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 3, y: 2)),
        ]),
        3: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 2): HintInfo(order: 1, target: GridPos(x: 3, y: 2)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 1, y: 1)),
        ]),
        4: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 2): HintInfo(order: 1, target: GridPos(x: 3, y: 2)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 1, y: 1)),
        ]),
        5: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 3): HintInfo(order: 1, target: GridPos(x: 3, y: 2)),
            GridPos(x: 1, y: 1): HintInfo(order: 2, target: GridPos(x: 4, y: 2)),
        ]),
        6: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 3): HintInfo(order: 1, target: GridPos(x: 0, y: 4)),
            GridPos(x: 3, y: 3): HintInfo(order: 2, target: GridPos(x: 4, y: 4)),
            GridPos(x: 3, y: 1): HintInfo(order: 3, target: GridPos(x: 4, y: 0)),
            GridPos(x: 1, y: 1): HintInfo(order: 4, target: GridPos(x: 0, y: 0)),
        ]),
        7: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 3): HintInfo(order: 1, target: GridPos(x: 0, y: 3)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 0, y: 2)),
            GridPos(x: 3, y: 1): HintInfo(order: 3, target: GridPos(x: 0, y: 1)),
            GridPos(x: 3, y: 3): HintInfo(order: 4, target: GridPos(x: 0, y: 0)),
        ]),
        8: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 3): HintInfo(order: 1, target: GridPos(x: 1, y: 3)),
            GridPos(x: 1, y: 2): HintInfo(order: 2, target: GridPos(x: 2, y: 2)),
            GridPos(x: 3, y: 1): HintInfo(order: 3, target: GridPos(x: 2, y: 1)),
        ]),
        9: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 3): HintInfo(order: 1, target: GridPos(x: 4, y: 2)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 4, y: 0)),
            GridPos(x: 2, y: 1): HintInfo(order: 3, target: GridPos(x: 4, y: 3)),
        ]),
        10: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 2): HintInfo(order: 1, target: GridPos(x: 1, y: 4)),
            GridPos(x: 4, y: 4): HintInfo(order: 2, target: GridPos(x: 0, y: 4)),
            GridPos(x: 3, y: 3): HintInfo(order: 3, target: GridPos(x: 1, y: 3)),
            GridPos(x: 3, y: 0): HintInfo(order: 4, target: GridPos(x: 5, y: 0)),
            GridPos(x: 3, y: 1): HintInfo(order: 5, target: GridPos(x: 0, y: 5)),
        ]),
        11: LevelHintScheme(mapping: [
            GridPos(x: 3, y: 1): HintInfo(order: 1, target: GridPos(x: 4, y: 1)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 5, y: 1)),
            GridPos(x: 3, y: 4): HintInfo(order: 3, target: GridPos(x: 5, y: 2)),
            GridPos(x: 2, y: 3): HintInfo(order: 4, target: GridPos(x: 5, y: 3)),
            GridPos(x: 1, y: 4): HintInfo(order: 5, target: GridPos(x: 5, y: 4)),
            GridPos(x: 1, y: 1): HintInfo(order: 6, target: GridPos(x: 5, y: 5)),
        ]),
        12: LevelHintScheme(mapping: [
            GridPos(x: 3, y: 0): HintInfo(order: 1, target: GridPos(x: 4, y: 0)),
            GridPos(x: 1, y: 0): HintInfo(order: 2, target: GridPos(x: 3, y: 0)),
            GridPos(x: 4, y: 4): HintInfo(order: 3, target: GridPos(x: 5, y: 2)),
            GridPos(x: 3, y: 2): HintInfo(order: 4, target: GridPos(x: 3, y: 2)),
            GridPos(x: 1, y: 2): HintInfo(order: 5, target: GridPos(x: 1, y: 2))
        ]),
        13: LevelHintScheme(mapping: [
            GridPos(x: 3, y: 2): HintInfo(order: 1, target: GridPos(x: 4, y: 4)),
            GridPos(x: 1, y: 4): HintInfo(order: 2, target: GridPos(x: 5, y: 4)),
            GridPos(x: 2, y: 3): HintInfo(order: 3, target: GridPos(x: 4, y: 3)),
            GridPos(x: 2, y: 0): HintInfo(order: 4, target: GridPos(x: 0, y: 0)),
            GridPos(x: 2, y: 1): HintInfo(order: 5, target: GridPos(x: 5, y: 5))
        ]),
        14: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 1): HintInfo(order: 1, target: GridPos(x: 2, y: 0)),
            GridPos(x: 3, y: 1): HintInfo(order: 2, target: GridPos(x: 3, y: 0)),
            GridPos(x: 3, y: 4): HintInfo(order: 3, target: GridPos(x: 3, y: 5)),
            GridPos(x: 2, y: 4): HintInfo(order: 4, target: GridPos(x: 2, y: 5)),
            GridPos(x: 1, y: 3): HintInfo(order: 5, target: GridPos(x: 2, y: 3)),
            GridPos(x: 4, y: 3): HintInfo(order: 6, target: GridPos(x: 3, y: 3)),
            GridPos(x: 4, y: 2): HintInfo(order: 7, target: GridPos(x: 3, y: 2)),
            GridPos(x: 1, y: 2): HintInfo(order: 8, target: GridPos(x: 2, y: 2))
        ]),
        15: LevelHintScheme(mapping: [
            GridPos(x: 2, y: 0): HintInfo(order: 1, target: GridPos(x: 1, y: 0)),
            GridPos(x: 4, y: 0): HintInfo(order: 2, target: GridPos(x: 2, y: 0)),
            GridPos(x: 1, y: 4): HintInfo(order: 3, target: GridPos(x: 0, y: 2)),
            GridPos(x: 2, y: 2): HintInfo(order: 4, target: GridPos(x: 2, y: 2)),
            GridPos(x: 4, y: 2): HintInfo(order: 5, target: GridPos(x: 4, y: 2))
        ]),
        16: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 1): HintInfo(order: 1, target: GridPos(x: 2, y: 3)),
            GridPos(x: 3, y: 1): HintInfo(order: 2, target: GridPos(x: 2, y: 4)),
        ]),
        17: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 1): HintInfo(order: 1, target: GridPos(x: 0, y: 0)),
            GridPos(x: 1, y: 3): HintInfo(order: 2, target: GridPos(x: 0, y: 4)),
            GridPos(x: 3, y: 3): HintInfo(order: 3, target: GridPos(x: 4, y: 4)),
            GridPos(x: 3, y: 1): HintInfo(order: 4, target: GridPos(x: 4, y: 0)),
        ]),
        18: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 2): HintInfo(order: 1, target: GridPos(x: 1, y: 1)),
            GridPos(x: 2, y: 1): HintInfo(order: 2, target: GridPos(x: 2, y: 2)),
            GridPos(x: 3, y: 3): HintInfo(order: 3, target: GridPos(x: 3, y: 2)),
        ]),
        19: LevelHintScheme(mapping: [
            GridPos(x: 1, y: 2): HintInfo(order: 1, target: GridPos(x: 2, y: 4)),
            GridPos(x: 2, y: 2): HintInfo(order: 2, target: GridPos(x: 4, y: 4)),
            GridPos(x: 3, y: 2): HintInfo(order: 3, target: GridPos(x: 1, y: 4)),
        ]),
        20: LevelHintScheme(mapping: [
            GridPos(x: 4, y: 3): HintInfo(order: 1, target: GridPos(x: 4, y: 4)),
            GridPos(x: 3, y: 2): HintInfo(order: 2, target: GridPos(x: 4, y: 5)),
            GridPos(x: 2, y: 2): HintInfo(order: 3, target: GridPos(x: 3, y: 5)),
            GridPos(x: 1, y: 3): HintInfo(order: 4, target: GridPos(x: 2, y: 5)),
            GridPos(x: 1, y: 1): HintInfo(order: 5, target: GridPos(x: 1, y: 5)),
            GridPos(x: 4, y: 1): HintInfo(order: 6, target: GridPos(x: 0, y: 5)),
        ])
    ]

    func scheme(for levelNumber: Int) -> LevelHintScheme? {
        schemes[levelNumber]
    }
}

struct LevelHintScheme {
    let mapping: [GridPos: HintInfo]
}


import SwiftUI
struct GameView993339_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(launchContext: .init(mode: .classic, level: 1)))
    }
}
