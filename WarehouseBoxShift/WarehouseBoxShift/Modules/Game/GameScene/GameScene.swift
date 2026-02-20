//GameScene.swift

import SpriteKit
import GameplayKit
import SwiftUI
import Combine

//MARK: - GameScene
class GameScene: SKScene {
    var viewModel: GameSceneModel?
     
    private var lowTimeDangerNode: SKSpriteNode?
    
    // MARK: - Buttons
    private var undoButton: ButtonNode?
    private var findButton: ButtonNode?
    private var chooseButton: ButtonNode?
    private var skipButton: ButtonNode?
    private var leftButton: ButtonNode?
    private var upButton: ButtonNode?
    private var rightButton: ButtonNode?
    private var downButton: ButtonNode?
        
    // MARK: - States
    private(set) var inputEnabled = true
    private var isLowTimeDangerActive = false
    
    // MARK: - Custom objects
    private var board: BoardNode?
    
    // MARK: - Controllers
    private let popupController = PopupController()
    private let buttonController = ButtonController()
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    override func didMove(to view: SKView) {
        configure(view)
        setupGameSubviews()
        setupSubscriptions()
        board?.highlightTargets()
    }
    
    private func configure(_ view: SKView) {
        backgroundColor = .clear
        view.allowsTransparency = true
        view.backgroundColor = .clear
    }

    private func setupSubscriptions() {
        guard let board, let viewModel else { return }
        cancellables.insert(viewModel.$shouldShowTutorial.sink { [weak self] shouldShow in
            if shouldShow {
                self?.buttonController.disableAll()
                self?.showTutorial()
            }
        })
        cancellables.insert(board.$undoSnapshot.sink { [weak self] snapshot in
            self?.updateUdnoButton(snapshot != nil)
        })
        
        if viewModel.mode == .hardcore {
            cancellables.insert(viewModel.$timerValue.sink { [weak self] timeLeft in
                self?.gameOverChecker(for: timeLeft)
            })
        }
    }
}

//MARK: - Setup Subviews
extension GameScene {
    private func setupGameSubviews() {
        setupNodes()
        setupButtons()
        setupBoard()
    }
    
    private func setupNodes() {
        lowTimeDangerNode = self.childNode(withName: "//lowTimeDangerNode") as? SKSpriteNode
    }

    private func setupButtons() {
        undoButton = self.childNode(withName: "//undoButton") as? ButtonNode
        undoButton?.action = { [weak self] in self?.guardInput() { self?.undoButtonAction() } }

        findButton = self.childNode(withName: "//findButton") as? ButtonNode
        findButton?.action = { [weak self] in self?.guardInput() { self?.findButtonAction() } }
        
        chooseButton = self.childNode(withName: "//chooseButton") as? ButtonNode
        chooseButton?.action = { [weak self] in self?.guardInput() { self?.chooseButtonAction() } }
        
        skipButton = self.childNode(withName: "//skipButton") as? ButtonNode
        skipButton?.action = { [weak self] in self?.guardInput() { self?.skipButtonAction() } }
        
        leftButton = self.childNode(withName: "//leftButton") as? ButtonNode
        leftButton?.isMoveButton = true
        leftButton?.tapAction = { [weak self] in self?.guardInput() { self?.board?.handleInputMove(.left) } }
        leftButton?.action = { [weak self] in self?.board?.stopMove() }
        
        upButton = self.childNode(withName: "//upButton") as? ButtonNode
        upButton?.isMoveButton = true
        upButton?.tapAction = { [weak self] in self?.guardInput() { self?.board?.handleInputMove(.up) } }
        upButton?.action = { [weak self] in self?.board?.stopMove() }
        
        rightButton = self.childNode(withName: "//rightButton") as? ButtonNode
        rightButton?.isMoveButton = true
        rightButton?.tapAction = { [weak self] in self?.guardInput() { self?.board?.handleInputMove(.right) } }
        rightButton?.action = { [weak self] in self?.board?.stopMove() }
        
        downButton = self.childNode(withName: "//downButton") as? ButtonNode
        downButton?.isMoveButton = true
        downButton?.tapAction = { [weak self] in self?.guardInput() { self?.board?.handleInputMove(.down) } }
        downButton?.action = { [weak self] in self?.board?.stopMove() }
        
        buttonController.register(.up, node: upButton!, initialState: .enabled)
        buttonController.register(.down, node: downButton!, initialState: .enabled)
        buttonController.register(.left, node: leftButton!, initialState: .enabled)
        buttonController.register(.right, node: rightButton!, initialState: .enabled)

        buttonController.register(.undo, node: undoButton!, initialState: .enabled)

        guard let viewModel else { return }
        buttonController.register(
            .boost1,
            node: skipButton!,
            initialState: viewModel.skipEnable ? .enabled : .unavailable
        )
        buttonController.register(
            .boost2,
            node: chooseButton!,
            initialState: viewModel.chooseEnable ? .enabled : .unavailable
        )
        buttonController.register(
            .boost3,
            node: findButton!,
            initialState: viewModel.hintEnable ? .enabled : .unavailable
        )
    }
    
    private func setupBoard() {
        guard let vm = viewModel else {
            print("❌ GameScene.viewModel is nil. Board will not be created.")
            return
        }
        let board = BoardNode(
            grid: vm.grid,
            mode: vm.mode,
            tileSize: GameConstants.Level.tileSize
        )
        self.board = board
        board.onSolved = { [weak self] in self?.winGame() }
        board.onForcedBlockMoveApplied = { [weak self] in self?.handleFinishedBlockMove() }
        board.position = .zero
        addChild(board)
    }
    
    private func winGame() {
        guard inputEnabled else { return }
        setInputEnabled(false)
        viewModel?.setTimerPaused(true)
        
        board?.endAnimation { [weak self] in
            self?.viewModel?.winGame()
        }
    }
    
    private func gameOverChecker(for time: TimeInterval?) {
        guard let time else { return }

        if time <= 0, inputEnabled {
            setInputEnabled(false)
            viewModel?.loseGame()
            return
        }
        let shouldEnableDanger = time <= GameConstants.Level.lowTimeDangerThreshold

        if shouldEnableDanger != isLowTimeDangerActive {
            isLowTimeDangerActive = shouldEnableDanger
            setLowTimeDangerEnabled(shouldEnableDanger)
        }
    }
}

//MARK: - Update UI
extension GameScene {
    private func setLowTimeDangerEnabled(_ enabled: Bool) {
        lowTimeDangerNode?.removeAction(forKey: "lowTimeDanger")

        if enabled {
            lowTimeDangerNode?.alpha = 0
            lowTimeDangerNode?.isHidden = false

            let fadeIn = SKAction.fadeIn(withDuration: 0.3)
            let blink = SKAction.repeatForever(
                .sequence([
                    .fadeAlpha(to: 0.4, duration: 0.4),
                    .fadeAlpha(to: 1.0, duration: 0.4)
                ])
            )

            lowTimeDangerNode?.run(.sequence([fadeIn, blink]), withKey: "lowTimeDanger")
        } else {
            lowTimeDangerNode?.run(.fadeOut(withDuration: 0.2)) { [weak self] in
                self?.lowTimeDangerNode?.isHidden = true
            }
        }
    }
    
    private func updateUdnoButton(_ isAvailable: Bool) {
        if isAvailable {
            buttonController.enable(.undo)
        } else {
            buttonController.disable(.undo)
        }
    }
}

//MARK: - Buttons action
extension GameScene {
    private func undoButtonAction() {
        board?.undoLastMove()
    }

    private func skipButtonAction() {
        viewModel?.setTimerPaused(true)
        buttonController.disableAll()
        setupSkipPopup()
    }
    
    private func chooseButtonAction() {
        if let board, board.isForcedBlockMoveEnabled() {
            board.toggleForcedBlockMove()
            viewModel?.setTimerPaused(false)
            buttonController.enableAll()
        } else {
            viewModel?.setTimerPaused(true)
            buttonController.disableAll()
            setupChoosePopup()
        }
    }
    
    private func findButtonAction() {
        viewModel?.setTimerPaused(true)
        viewModel?.useHint()
        buttonController.lock(.boost3)
        buttonController.disableAll()
        board?.playHint { [weak self] in
            self?.viewModel?.setTimerPaused(false)
            self?.buttonController.enableAll()
        }
    }
}

//MARK: - Calculacions and other methods
extension GameScene {
    private func play(_ name: SoundName) {
        SoundsManager.shared.playSound(name)
    }
    
    private func guardInput(_ action: () -> Void) {
        guard inputEnabled else { return }
        action()
    }
    
    private func setInputEnabled(_ enabled: Bool) {
        inputEnabled = enabled
    }
    
    private func applyFontForLabels(to node: SKNode) {
        if let label = node as? SKLabelNode {
            label.fontName = GameConstants.Resources.fontName
        }
        node.children.forEach { applyFontForLabels(to: $0) }
    }
    
    private func handleFinishedBlockMove() {
        board?.toggleForcedBlockMove()
        buttonController.lock(.boost2)
        buttonController.enableAll()
        viewModel?.useChoose()
    }
}

//MARK: - Setup nodes and settings
extension GameScene {
    private func showTutorial() {
        let config = PopupConfig(
            type: .tutorial,
            backgrounds: [
                SKTexture(image: .tutorial1),
                SKTexture(image: .tutorial2),
                SKTexture(image: .tutorial3),
                SKTexture(image: .tutorial4)
            ],
            actionTexture: SKTexture(image: .btnOk),
            actionLastTexture: SKTexture(image: .btnConfirm)
        )
        popupController.onConfirmed = { [weak self] in
            self?.viewModel?.tutorialDidFinish()
            self?.buttonController.enableAll()
        }
        popupController.present(in: self, config: config)
    }
    
    private func setupSkipPopup() {
        let config = PopupConfig(
            type: .skip,
            backgrounds: [.init(image: .notificationBoost1)],
            actionTexture: .init(image: .btnConfirm)
        )
        popupController.onConfirmed = { [weak self] in
            self?.viewModel?.useSkip()
            SoundsManager.shared.playSound(.skip)
        }
        popupController.onCancelled = { [weak self] in
            self?.viewModel?.setTimerPaused(false)
            self?.buttonController.enableAll()
        }
        popupController.present(in: self, config: config)
    }
    
    private func setupChoosePopup() {
        let config = PopupConfig(
            type: .choose,
            backgrounds: [.init(image: .notificationBoost2)],
            actionTexture: .init(image: .btnOk)
        )
        popupController.onConfirmed = { [weak self] in
            self?.buttonController.enable(.boost2)
            self?.board?.toggleForcedBlockMove()
            SoundsManager.shared.playSound(.choose)
        }
        popupController.onCancelled = { [weak self] in
            self?.viewModel?.setTimerPaused(false)
            self?.buttonController.enableAll()
        }
        popupController.present(in: self, config: config)
    }
}

extension GameScene {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let board else { return }
        let scenePoint = t.location(in: self)
        let boardPoint = board.convert(scenePoint, from: self)

        if board.isForcedBlockMoveEnabled() {
            board.forcedMoveTouchBegan(boardPoint: boardPoint)
            return
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let board else { return }
        let scenePoint = t.location(in: self)
        let boardPoint = board.convert(scenePoint, from: self)

        if board.isForcedBlockMoveEnabled() {
            board.forcedMoveTouchMoved(boardPoint: boardPoint)
            return
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first, let board else { return }
        let scenePoint = t.location(in: self)
        let boardPoint = board.convert(scenePoint, from: self)

        if board.isForcedBlockMoveEnabled() {
            board.forcedMoveTouchEnded(boardPoint: boardPoint)
            return
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let board else { return }
        if board.isForcedBlockMoveEnabled() {
            board.forcedMoveTouchCancelled()
            return
        }
    }
}

struct GameView999_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(launchContext: .init(mode: .classic, level: 1)))
    }
}
