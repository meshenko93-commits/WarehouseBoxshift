//  Created for WarehouseBoxShift in 2025
//  BoardNode.swift
//

import SpriteKit
import SwiftUI
import Combine

// MARK: - BoardNode
final class BoardNode: SKNode {
    // MARK: Model + config
    private var grid: LevelGrid
    private let mode: GameMode
    private let tileSize: CGFloat

    // MARK: Nodes
    private(set) var heroNode: HeroNode!
    private(set) var blockNodes: [GridPos: BlockNode] = [:]
    private(set) var wallNodes: [GridPos: WallNode] = [:]
    private(set) var groundNodes: [GridPos: GroundNode] = [:]

    // MARK: Highlights
    fileprivate var highlights: [GridPos: SKSpriteNode] = [:]

    // MARK: Movement
    fileprivate var isAnimatingMove: Bool = false
    private var isPlayingHint: Bool = false
    private var isAutoStepping: Bool = false
    private var activeDirection: MoveDirection? = nil
    private let stepDuration: TimeInterval = 0.5

    // MARK: Forced move controller
    private let forcedMove = ForcedBlockMoveController()

    // MARK: Undo
    struct Snapshot {
        let grid: LevelGrid
        let heroPos: GridPos
        let blocks: [GridPos: BlockKind]
    }
    @Published private(set) var undoSnapshot: Snapshot?

    var onSolved: (() -> Void)?
    var onForcedBlockMoveApplied: (() -> Void)?

    init(grid: LevelGrid, mode: GameMode, tileSize: CGFloat) {
        self.grid = grid
        self.mode = mode
        self.tileSize = tileSize
        super.init()
        
        forcedMove.onDidApplyMove = { [weak self] in
            self?.onForcedBlockMoveApplied?()
        }
        build()
        applyHintsFromGrid()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: Geometry
    fileprivate var boardSize: CGSize {
        .init(width: CGFloat(grid.size) * tileSize,
              height: CGFloat(grid.size) * tileSize)
    }

    fileprivate func pointForCell(_ p: GridPos) -> CGPoint {
        .init(
            x: -boardSize.width / 2 + (CGFloat(p.x) * tileSize + tileSize / 2),
            y: -boardSize.height / 2 + (CGFloat(p.y) * tileSize + tileSize / 2)
        )
    }
}

// MARK: - Movement helpers
private extension BoardNode {
    struct MovePlan {
        let from: GridPos
        let to: GridPos
        let dir: MoveDirection
        let blockFrom: GridPos?
        let blockTo: GridPos?
    }

    func moveToCellAction(_ p: GridPos, duration: TimeInterval) -> SKAction {
        let a = SKAction.move(to: pointForCell(p), duration: duration)
        a.timingMode = .linear
        return a
    }

    func nextPos(from p: GridPos, dir: MoveDirection) -> GridPos {
        let d = dir.delta
        return .init(x: p.x + d.dx, y: p.y + d.dy)
    }

    func isInside(_ p: GridPos) -> Bool {
        p.x >= 0 && p.x < grid.size && p.y >= 0 && p.y < grid.size
    }

    func isWall(_ p: GridPos) -> Bool {
        if case .wall = grid[p].occupant { return true }
        return false
    }

    func isBlock(_ p: GridPos) -> Bool {
        if case .block = grid[p].occupant { return true }
        return false
    }

    func isOpenHole(_ p: GridPos) -> Bool {
        if case .hole(let state) = grid[p].ground, case .open = state { return true }
        return false
    }

    func isWalkableForHero(_ p: GridPos) -> Bool {
        !isOpenHole(p)
    }

    func computeMovePlan(dir: MoveDirection) -> MovePlan? {
        let from = heroNode.gridPos
        let to = nextPos(from: from, dir: dir)

        guard isInside(to) else { return nil }
        guard !isWall(to) else { return nil }

        if !isBlock(to) {
            guard isWalkableForHero(to) else { return nil }
        }

        if isBlock(to) {
            let pushTo = nextPos(from: to, dir: dir)
            guard isInside(pushTo) else { return nil }
            guard !isWall(pushTo), !isBlock(pushTo) else { return nil }

            return .init(from: from, to: to, dir: dir, blockFrom: to, blockTo: pushTo)
        }

        return .init(from: from, to: to, dir: dir, blockFrom: nil, blockTo: nil)
    }
}

// MARK: - Public control
extension BoardNode {

    func handleInputMove(_ dir: MoveDirection) {
        guard !isForcedBlockMoveEnabled() else { return }
        guard !isAnimatingMove else { return }
        guard heroNode != nil else { return }
        if activeDirection == dir { return }
        if computeMovePlan(dir: dir) != nil { saveSnapshotBeforeMove() }

        activeDirection = dir
        heroNode.startWalk(direction: dir)

        if !isAutoStepping {
            isAutoStepping = true
            stepLoop()
        }
    }

    func stopMove() {
        activeDirection = nil

        if !isAnimatingMove, heroNode != nil {
            heroNode.startIdle()
            isAutoStepping = false
        }
    }

    // MARK: Undo API
    func undoLastMove() {
        guard !isAnimatingMove else { return }
        guard let snap = undoSnapshot else { return }

        activeDirection = nil
        isAutoStepping = false
        undoSnapshot = nil

        restore(from: snap)
        SoundsManager.shared.playSound(.move)
    }
}

// MARK: - Auto stepping loop
private extension BoardNode {

    func stepLoop() {
        guard let dir = activeDirection else {
            isAutoStepping = false
            heroNode.startIdle()
            return
        }
        guard !isAnimatingMove else { return }

        guard let plan = computeMovePlan(dir: dir) else {
            activeDirection = nil
            isAutoStepping = false
            heroNode.startIdle()
            return
        }

        perform(plan: plan, duration: stepDuration)
    }

    func perform(plan: MovePlan, duration: TimeInterval) {
        isAnimatingMove = true

        let heroMove = moveToCellAction(plan.to, duration: duration)

        if let blockFrom = plan.blockFrom, let blockTo = plan.blockTo {
            guard let bNode = blockNodes[blockFrom] else {
                isAnimatingMove = false
                activeDirection = nil
                isAutoStepping = false
                heroNode.startIdle()
                return
            }
            bNode.run(moveToCellAction(blockTo, duration: duration))
        }

        heroNode.run(heroMove) { [weak self] in
            guard let self else { return }

            self.applyModelAfterMove(
                heroFrom: plan.from,
                heroTo: plan.to,
                blockFrom: plan.blockFrom,
                blockTo: plan.blockTo
            )

            self.isAnimatingMove = false

            if self.grid.isSolved() {
                self.activeDirection = nil
                self.isAutoStepping = false
                self.heroNode.startIdle()
                self.onSolved?()
                return
            }
            if self.activeDirection != nil {
                self.stepLoop()
            } else {
                self.isAutoStepping = false
                self.heroNode.startIdle()
            }
        }
    }
}

// MARK: - Apply model + Hole logic
private extension BoardNode {
    enum NodeMove {
        case instant
        case animated(duration: TimeInterval)
    }

    func holeTextureName(for state: HoleState) -> String {
        switch state {
        case .open:
            return "hole"
        case .plugged(let kind):
            return "hole_" + kind.image
        }
    }

    func plugHole(at pos: GridPos, by kind: BlockKind) {
        var cell = grid[pos]
        cell.ground = .hole(state: .plugged(by: kind))
        cell.occupant = .none
        grid[pos] = cell

        if let gNode = groundNodes[pos] {
            gNode.texture = SKTexture(imageNamed: holeTextureName(for: .plugged(by: kind)))
        }
    }

    func playBlockFallAndRemove(_ node: BlockNode) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        SoundsManager.shared.playSound(.fall)
        node.removeAllActions()
        node.run(.removeFromParent())
    }

    /// Универсальная логика перемещения блока (с учетом hole), которую можно использовать и для push, и для forced move.
    /// - Parameters:
    ///   - clearSourceOccupant: если true — `grid[from].occupant = .none`. Для push это НЕ нужно (там source становится hero).
    @discardableResult
    func applyBlockMove(
        kind: BlockKind,
        node: BlockNode,
        from: GridPos,
        to: GridPos,
        clearSourceOccupant: Bool,
        nodeMove: NodeMove
    ) -> Bool {
        guard from != to else { return false }
        guard isInside(from), isInside(to) else { return false }

        if clearSourceOccupant {
            grid[from].occupant = .none
        }
        blockNodes[from] = nil

        let landsOnOpenHole: Bool = {
            if case .hole(let state) = grid[to].ground, case .open = state { return true }
            return false
        }()

        if landsOnOpenHole {
            playBlockFallAndRemove(node)
            plugHole(at: to, by: kind)
            return true
        }
        grid[to].occupant = .block(kind)

        node.gridPos = to
        blockNodes[to] = node

        switch nodeMove {
        case .instant:
            node.removeAllActions()
            node.position = pointForCell(to)
        case .animated(let duration):
            node.run(moveToCellAction(to, duration: duration))
        }
        return true
    }

    func applyModelAfterMove(
        heroFrom: GridPos,
        heroTo: GridPos,
        blockFrom: GridPos?,
        blockTo: GridPos?
    ) {
        guard let blockFrom, let blockTo else {
            grid[heroFrom].occupant = .none
            grid[heroTo].occupant = .hero
            heroNode.gridPos = heroTo
            return
        }
        guard case .block(let kind) = grid[blockFrom].occupant else { return }

        grid[heroFrom].occupant = .none
        grid[blockFrom].occupant = .hero
        heroNode.gridPos = heroTo

        guard let blockNode = blockNodes[blockFrom] else { return }

        _ = applyBlockMove(
            kind: kind,
            node: blockNode,
            from: blockFrom,
            to: blockTo,
            clearSourceOccupant: false,
            nodeMove: .instant // визуально блок уже доехал в perform(plan:)
        )
    }
}

// MARK: - Undo internals
fileprivate extension BoardNode {

    func saveSnapshotBeforeMove() {
        var blocks: [GridPos: BlockKind] = [:]
        for y in 0..<grid.size {
            for x in 0..<grid.size {
                let p = GridPos(x: x, y: y)
                if case .block(let k) = grid[p].occupant {
                    blocks[p] = k
                }
            }
        }
        undoSnapshot = Snapshot(grid: grid, heroPos: heroNode.gridPos, blocks: blocks)
    }

    func restore(from snap: Snapshot) {
        grid = snap.grid

        heroNode.removeAllActions()
        heroNode.position = pointForCell(snap.heroPos)
        heroNode.gridPos = snap.heroPos
        heroNode.startIdle()

        for (_, node) in blockNodes {
            node.removeAllActions()
            node.removeFromParent()
        }
        blockNodes.removeAll()

        for (pos, kind) in snap.blocks {
            let n = BlockNode(kind: kind, pos: pos)
            n.position = pointForCell(pos)
            n.size = .init(width: tileSize, height: tileSize)
            n.zPosition = 4
            addChild(n)
            blockNodes[pos] = n
        }
        refreshGroundTexturesFromGrid()
    }

    func refreshGroundTexturesFromGrid() {
        for (pos, node) in groundNodes {
            let cell = grid[pos]
            if let texName = groundTextureName(cell.ground) {
                node.texture = SKTexture(imageNamed: texName)
            } else {
                node.texture = nil
            }
        }
    }
}

// MARK: - Setup
extension BoardNode {
    fileprivate func build() {
        removeAllChildren()
        blockNodes.removeAll()
        wallNodes.removeAll()
        groundNodes.removeAll()
        undoSnapshot = nil

        setupBackground()

        for y in 0..<grid.size {
            for x in 0..<grid.size {
                let p = GridPos(x: x, y: y)
                let cell = grid[p]

                // ground
                if let groundTex = groundTextureName(cell.ground) {
                    let n = GroundNode(textureName: groundTex, pos: p)
                    n.position = pointForCell(p)
                    n.size = .init(width: tileSize, height: tileSize)
                    n.zPosition = 0
                    addChild(n)
                    groundNodes[p] = n
                }

                // occupant
                switch cell.occupant {
                case .none:
                    break
                case .hero:
                    let n = HeroNode(pos: p, mode: mode)
                    n.position = pointForCell(p)
                    n.size = .init(width: tileSize, height: tileSize)
                    n.zPosition = 10
                    addChild(n)
                    heroNode = n
                case .block(let kind):
                    let n = BlockNode(kind: kind, pos: p)
                    n.position = pointForCell(p)
                    n.size = .init(width: tileSize, height: tileSize)
                    n.zPosition = 4
                    addChild(n)
                    blockNodes[p] = n
                case .wall(let kind):
                    let n = WallNode(kind: kind, pos: p)
                    n.position = pointForCell(p)
                    n.size = .init(width: tileSize, height: tileSize)
                    n.zPosition = 3
                    addChild(n)
                    wallNodes[p] = n
                }
            }
        }
    }

    fileprivate func groundTextureName(_ ground: Ground) -> String? {
        switch ground {
        case .empty:
            return nil

        case .hole(let state):
            return holeTextureName(for: state)

        case .target(let rule):
            switch rule {
            case .any:
                return "target"
            case .only(let k):
                switch k {
                case .b1: return "target_cube_1"
                case .b2: return "target_cube_2"
                case .b3: return "target_cube_3"
                }
            }
        }
    }

    private func setupBackground() {
        let bg = SKSpriteNode(texture: SKTexture(imageNamed: grid.field.backgroundAssetName))
        bg.size = .init(width: boardSize.width + 16, height: boardSize.height + 16)
        bg.position = .zero
        bg.zPosition = 0

        let skinNode = SKSpriteNode(texture: SKTexture(imageNamed: grid.field.skinAssetName))
        skinNode.size = boardSize
        skinNode.position = .zero
        skinNode.zPosition = 0

        bg.addChild(skinNode)
        addChild(bg)
    }
}

// MARK: - Highlight helpers
extension BoardNode {
    func highlightTargets(rule: TargetRule? = nil) {
        for p in targetPositions(rule: rule) {
            highlightCell(p, timed: true)
        }
    }

    func endAnimation(rule: TargetRule? = nil, completion: @escaping () -> Void) {
        SoundsManager.shared.playSound(.salut)

        let positions = targetPositions(rule: rule)
        guard !positions.isEmpty else {
            completion()
            return
        }
        var remaining = positions.count

        for p in positions {
            endAnimationCell(p) {
                remaining -= 1
                if remaining == 0 {
                    completion()
                }
            }
        }
    }

    private func targetPositions(rule: TargetRule? = nil) -> [GridPos] {
        var result: [GridPos] = []
        for y in 0..<grid.size {
            for x in 0..<grid.size {
                let p = GridPos(x: x, y: y)
                guard case .target(let r) = grid[p].ground else { continue }
                if rule == nil || r == rule { result.append(p) }
            }
        }
        return result
    }
    
    func highlightCell(
        _ p: GridPos,
        textureName: String = "target_start",
        timed: Bool = false
    ) {
        guard isInside(p) else { return }
        clearHighlight(at: p, animated: false)

        let n = SKSpriteNode(texture: SKTexture(imageNamed: textureName))
        n.size = CGSize(width: tileSize, height: tileSize)
        n.position = pointForCell(p)
        n.alpha = 0
        n.zPosition = 10
        addChild(n)
        highlights[p] = n

        n.run(.fadeIn(withDuration: 0.3))

        if timed {
            let seq = SKAction.sequence([
                .wait(forDuration: 1),
                .fadeOut(withDuration: 0.3),
                .run { [weak self] in self?.highlights[p] = nil },
                .removeFromParent()
            ])
            n.run(seq, withKey: "auto")
        }
    }

    private func endAnimationCell(
        _ p: GridPos,
        atlasName: String = "_firework_atlas",
        prefix: String = "firework_animation_",
        frameCount: Int = 13,
        z: CGFloat = 7,
        completion: @escaping () -> Void
    ) {
        guard isInside(p) else { return }

        let atlas = SKTextureAtlas(named: atlasName)
        let textures: [SKTexture] = (1...frameCount).map { i in
            atlas.textureNamed("\(prefix)\(i)")
        }

        let node = SKSpriteNode(texture: textures.first)
        node.size = CGSize(width: tileSize * 2, height: tileSize * 2)
        node.position = pointForCell(p)
        node.zPosition = z
        node.alpha = 0
        addChild(node)

        let timePerFrame: CGFloat = 0.07
        let wait = SKAction.wait(forDuration: 0.5)
        let fadeIn = SKAction.fadeIn(withDuration: 0)
        let fadeOut = SKAction.fadeOut(withDuration: 0)
        let animate = SKAction.animate(with: textures, timePerFrame: timePerFrame, resize: false, restore: false)
        let completion = SKAction.run(completion)

        node.run(.sequence([
            fadeIn,
            animate,
            fadeOut,
            wait,
            .removeFromParent(),
            completion
        ]))
    }

    func clearHighlight(at p: GridPos, animated: Bool = true) {
        guard let node = highlights[p] else { return }

        node.removeAllActions()
        highlights[p] = nil

        if animated {
            node.run(.sequence([.fadeOut(withDuration: 0.2), .removeFromParent()]))
        } else {
            node.removeFromParent()
        }
    }

    func clearAllHighlights(animated: Bool = true) {
        let all = highlights
        highlights.removeAll()

        for (_, node) in all {
            node.removeAllActions()
            if animated {
                node.run(.sequence([.fadeOut(withDuration: 0.2), .removeFromParent()]))
            } else {
                node.removeFromParent()
            }
        }
    }
}

// MARK: - Forced block reposition API + touch routing
extension BoardNode {
    func toggleForcedBlockMove() {
        setForcedBlockMoveEnabled(!isForcedBlockMoveEnabled())
    }

    func setForcedBlockMoveEnabled(_ enabled: Bool) {
        if enabled { stopMove() }
        forcedMove.setEnabled(enabled, board: self)
    }

    func isForcedBlockMoveEnabled() -> Bool {
        forcedMove.isEnabled
    }

    func cancelForcedBlockMove() {
        forcedMove.cancel(board: self)
    }

    func forcedMoveTouchBegan(boardPoint: CGPoint)  { forcedMove.began(boardPoint: boardPoint, board: self) }
    func forcedMoveTouchMoved(boardPoint: CGPoint)  { forcedMove.moved(boardPoint: boardPoint, board: self) }
    func forcedMoveTouchEnded(boardPoint: CGPoint)  { forcedMove.ended(boardPoint: boardPoint, board: self) }
    func forcedMoveTouchCancelled()                 { forcedMove.cancel(board: self) }
}

// MARK: - Touch -> GridPos + forced validation + forced apply (fileprivate for controller)
fileprivate extension BoardNode {
    func cellAtBoardPoint(_ pt: CGPoint) -> GridPos? {
        let lx = pt.x + boardSize.width / 2
        let ly = pt.y + boardSize.height / 2

        guard lx >= 0, ly >= 0 else { return nil }

        let x = Int(lx / tileSize)
        let y = Int(ly / tileSize)

        let p = GridPos(x: x, y: y)
        guard isInside(p) else { return nil }
        return p
    }

    func isPluggedHole(_ p: GridPos) -> Bool {
        if case .hole(let state) = grid[p].ground, case .plugged = state { return true }
        return false
    }

    func isOccupiedByHero(_ p: GridPos) -> Bool {
        if case .hero = grid[p].occupant { return true }
        return false
    }

    func canForcedDropBlock(to p: GridPos) -> Bool {
        guard isInside(p) else { return false }
        guard !isWall(p) else { return false }
        guard !isBlock(p) else { return false }
        guard !isOccupiedByHero(p) else { return false }
        guard !isPluggedHole(p) else { return false }
        return true
    }

    func applyForcedBlockMove(blockFrom: GridPos, blockTo: GridPos) {
        guard blockFrom != blockTo else { return }
        guard case .block(let kind) = grid[blockFrom].occupant else { return }
        guard let node = blockNodes[blockFrom] else { return }

        _ = applyBlockMove(
            kind: kind,
            node: node,
            from: blockFrom,
            to: blockTo,
            clearSourceOccupant: true,
            nodeMove: .instant
        )
        if grid.isSolved() {
            activeDirection = nil
            isAutoStepping = false
            heroNode?.startIdle()
            onSolved?()
        }
    }
}

// MARK: - ForcedBlockMoveController
/// Вынесенный контроллер режима, чтобы не раздувать BoardNode.
/// Он НЕ владеет моделью, он только управляет состоянием выбора/драггинга и дергает BoardNode.
fileprivate final class ForcedBlockMoveController {
    enum State: Equatable {
        case off
        case chooseBlock
        case blockSelected(blockFrom: GridPos)
        case targeting(blockFrom: GridPos)
    }
    private(set) var state: State = .off

    private var selectedBlock: GridPos?
    private var hoverTarget: GridPos?
    private var touchBeganCell: GridPos?

    private let selectedTex = "target_start"
    private let hoverTex = "target"

    var isEnabled: Bool {
        if case .off = state { return false }
        return true
    }
    
    var onDidApplyMove: (() -> Void)?

    func setEnabled(_ enabled: Bool, board: BoardNode) {
        if enabled {
            guard !board.isAnimatingMove else { return }
            state = .chooseBlock
        } else {
            state = .off
        }
        selectedBlock = nil
        hoverTarget = nil
        touchBeganCell = nil
        board.clearAllHighlights(animated: true)
    }

    func cancel(board: BoardNode) {
        state = .chooseBlock
        selectedBlock = nil
        hoverTarget = nil
        touchBeganCell = nil
        board.clearAllHighlights(animated: true)
    }

    // MARK: - Touches
    func began(boardPoint: CGPoint, board: BoardNode) {
        guard isEnabled else { return }
        guard !board.isAnimatingMove else { return }

        let cell = board.cellAtBoardPoint(boardPoint)
        touchBeganCell = cell
        
        switch state {
            case .off:
                return
            case .chooseBlock:
                return
            case .blockSelected:
                state = .targeting(blockFrom: selectedBlock!)
                updateHover(with: cell, board: board)
                return
            case .targeting:
                updateHover(with: cell, board: board)
                return
        }
    }
    
    func moved(boardPoint: CGPoint, board: BoardNode) {
        guard isEnabled else { return }
        guard !board.isAnimatingMove else { return }
        
        let cell = board.cellAtBoardPoint(boardPoint)

        switch state {
        case .off, .chooseBlock:
            return
        case .blockSelected:
            state = .targeting(blockFrom: selectedBlock!)
            updateHover(with: cell, board: board)
        case .targeting:
            updateHover(with: cell, board: board)
        }
    }

    func ended(boardPoint: CGPoint, board: BoardNode) {
        guard isEnabled else { return }
        guard !board.isAnimatingMove else { return }

        let endedCell = board.cellAtBoardPoint(boardPoint)
        
        switch state {
            case .off:
                return
            case .chooseBlock:
                guard let p = endedCell else { return }
                guard board.isBlock(p), board.blockNodes[p] != nil else { return }
                
                selectedBlock = p
                state = .blockSelected(blockFrom: p)
                
                board.clearAllHighlights(animated: true)
                board.highlightCell(p, textureName: selectedTex, timed: false)
                
                SoundsManager.shared.playSound(.choosed)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                return
            case .blockSelected(let blockFrom):
                state = .chooseBlock
                
                let target = finalTarget(blockFrom: blockFrom, endedCell: endedCell, board: board)
                board.clearAllHighlights(animated: true)
                
                guard let blockTo = target else {
                    state = .blockSelected(blockFrom: blockFrom)
                    return
                }
                applyMove(blockFrom: blockFrom, blockTo: blockTo, board: board)
                return
            case .targeting(let blockFrom):
                let target = finalTarget(blockFrom: blockFrom, endedCell: endedCell, board: board)
                
                guard let blockTo = target else {
                    board.clearAllHighlights(animated: true)
                    state = .chooseBlock
                    return
                }
                SoundsManager.shared.playSound(.fall)
                applyMove(blockFrom: blockFrom, blockTo: blockTo, board: board)
                onDidApplyMove?()
                return
        }
    }
    
    func cancelled(board: BoardNode) {
        cancel(board: board)
    }

    // MARK: - Internals
    private func updateHover(with cell: GridPos?, board: BoardNode) {
        guard case .targeting(let blockFrom) = state else { return }
        guard let p = cell else {
            if let old = hoverTarget {
                board.clearHighlight(at: old, animated: true)
                hoverTarget = nil
            }
            return
        }

        let valid = (p != blockFrom) && board.canForcedDropBlock(to: p)
        guard valid else {
            if let old = hoverTarget {
                board.clearHighlight(at: old, animated: true)
                hoverTarget = nil
            }
            return
        }

        if hoverTarget == p { return }

        if let old = hoverTarget {
            board.clearHighlight(at: old, animated: false)
        }
        hoverTarget = p
        board.highlightCell(p, textureName: hoverTex, timed: false)
    }

    private func finalTarget(blockFrom: GridPos, endedCell: GridPos?, board: BoardNode) -> GridPos? {
        if let p = endedCell, p != blockFrom, board.canForcedDropBlock(to: p) {
            return p
        }
        if let h = hoverTarget, h != blockFrom, board.canForcedDropBlock(to: h) {
            return h
        }
        return nil
    }

    private func applyMove(blockFrom: GridPos, blockTo: GridPos, board: BoardNode) {
        board.saveSnapshotBeforeMove()
        board.clearAllHighlights(animated: true)
        hoverTarget = nil
        selectedBlock = nil
        touchBeganCell = nil
        
        board.applyForcedBlockMove(blockFrom: blockFrom, blockTo: blockTo)

        state = .chooseBlock
    }
}

// MARK: - Hints
extension BoardNode {
    private func applyHintsFromGrid() {
        guard let scheme = grid.hintScheme else { return }

        for (startPos, info) in scheme.mapping {
            if let node = blockNodes[startPos] {
                node.hintInfo = info
            } else {
                print("❌ Hint bind error (level \(grid.id)): no block at \(startPos) for order \(info.order)")
            }
        }
    }
    
    func playHint(completion: @escaping () -> Void) {
        guard !isPlayingHint else { return }

        let items: [(node: BlockNode, info: HintInfo)] =
            blockNodes.values.compactMap { node in
                guard let info = node.hintInfo else { return nil }
                return (node, info)
            }
            .sorted { $0.info.order < $1.info.order }

        guard !items.isEmpty else {
            completion()
            return
        }
        stopMove()
        isPlayingHint = true
        clearAllHighlights(animated: true)

        let showTargetDelay: TimeInterval = 0.8
        let pairVisibleDelay: TimeInterval = 0.8
        let fadeOutDuration: TimeInterval = 0.2

        var actions: [SKAction] = []

        for item in items {
            let blockNode = item.node
            let targetPos = item.info.target

            actions.append(.run { [weak self] in
                guard let self else { return }

                let blockPos = blockNode.gridPos
                self.highlightCell(blockPos, timed: false)

                if blockPos == targetPos {
                    return
                }
                self.run(.sequence([
                    .wait(forDuration: showTargetDelay),
                    .run {
                        self.highlightCell(targetPos, timed: false)
                    }
                ]))
            })
            actions.append(.wait(forDuration: showTargetDelay + pairVisibleDelay))
            actions.append(.run { [weak self] in
                guard let self else { return }
                self.clearAllHighlights(animated: true)
            })
            actions.append(.wait(forDuration: fadeOutDuration))
        }
        actions.append(.run { [weak self] in
            guard let self else { return }
            self.isPlayingHint = false
            completion()
        })
        run(.sequence(actions), withKey: "hint_sequence")
    }
}

#Preview {
    GameView(viewModel: .init(launchContext: .init(mode: .classic, level: 1)))
}
