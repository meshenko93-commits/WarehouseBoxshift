//GameViewModel.swift

import SwiftUI
import Combine
import SpriteKit

// MARK: - GameViewModel
final class GameViewModel: ObservableObject {
    // MARK: Published
    @Published private(set) var scene: GameScene?
    @Published private(set) var gameHeaderModel: GameHeaderModel?
    @Published private(set) var popupViewModel: PopupViewModel?

    @Published private(set) var sceneIsReady = false
    @Published private(set) var popupIsActive = false
    
    // MARK: Private
    private var launchContext: GameLaunchContext
    private let loader: LevelsLoader = .init()
    private let levels = LevelsManager.shared
    private let storage: StorageService = .shared

    private var gameSceneModel: GameSceneModel?
    private(set) var openLevelsPublisher: PassthroughSubject<Void, Never> = .init()
    private var cancellables: Set<AnyCancellable> = []

    // MARK: Init
    init(launchContext: GameLaunchContext) {
        self.launchContext = launchContext
    }
}

extension GameViewModel {
    func setupNewGame() {
        sceneIsReady = false
        scene = nil
        cancellables.removeAll()
        closePopup()
        
        guard
            let level = launchContext.level,
            let mode = launchContext.mode
        else {
            assertionFailure("Invalid launch context")
            return
        }
        createHeaderModel()
        createSceneModel(level: level, mode: mode)
        recreateScene()
        subscribeToSceneModel()
    }

    func restartRound() {
        setupNewGame()
    }
    
    func pause() {
        scene?.viewModel?.setTimerPaused(true)
        setupPopup(type: .pause)
    }
    
    func nextLevel() {
        let currentMode = launchContext.mode
        let newLevel = (launchContext.level ?? 0) + 1
        let newLaunch = GameLaunchContext(mode: currentMode, level: newLevel)
        launchContext = newLaunch
        
        setupNewGame()
    }
}

extension GameViewModel {
    private func setupPopup(type: PopupType) {
        guard let gameHeaderModel else { return }
        popupViewModel = .init(type: type, gameHeaderModel: gameHeaderModel)
        popupViewModel?.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in self?.handlePopupEvent(event) }
            .store(in: &cancellables)
        
        popupIsActive = true
    }
    
    private func closePopup() {
        scene?.viewModel?.setTimerPaused(false)
        popupViewModel = nil
        popupIsActive = false
    }
    
    private func handlePopupEvent(_ event: PopupEvents) {
        switch event {
            case .nextLevel:    nextLevel()
            case .restart:      restartRound()
            case .returnToGame: closePopup()
            case .openLevels:   openLevelsPublisher.send()
        }
    }
    
    private func handleSceneEvent(_ event: GameSceneEvents) {
        switch event {
            case .gameOver:
                setupPopup(type: .gameOver)
            case .win(let coins):
                let isNewLevel = levels.nextAvailableUpdated(for: launchContext.level)
                isNewLevel ? storage.coinsCount += GameConstants.Level.coinsForLevel : ()

                setupPopup(type: .levelComplete(
                    coins: coins,
                    isLast: launchContext.level == levels.lastAvailableLevel(),
                    showCoins: isNewLevel)
                )
            case .updateTime(times: let times):
                gameHeaderModel = .init(
                    level: launchContext.level ?? 1,
                    time: times
                )
            case .skipLevel:
                guard let currentLevel = launchContext.level else { return }
                
                if levels.isFinalLevel(currentLevel) {
                    setupPopup(type: .levelComplete(
                        coins: 0,
                        isLast: true,
                        showCoins: false)
                    )
                } else {
                    levels.nextAvailableUpdated(for: launchContext.level)
                    nextLevel()
                }
        }
    }
}

extension GameViewModel {
    private func createHeaderModel() {
        self.gameHeaderModel = .init(
            level: launchContext.level ?? 1,
            time: launchContext.mode == .hardcore ? GameConstants.Level.hardModeTime : nil
        )
    }
    
    private func createSceneModel(level: Int, mode: GameMode) {
        let levelName = "level_" + level.formattedString
        
        do {
            gameSceneModel = try GameSceneModel(
                levelName: levelName,
                mode: mode,
                loader: loader,
                tutorialIsEnabled: storage.tutorialIsEnabled
            )
        } catch {
            handleLevelLoadError(error)
        }
    }
    
    private func recreateScene() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard
                let url = Bundle.main.url(
                    forResource: GameConstants.Resources.gameSceneName,
                    withExtension: "sks"
                ),
                let data = try? Data(contentsOf: url),
                let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data)
            else {
                print("❌ Failed to load GameScene.sks")
                return
            }
            unarchiver.setClass(GameScene.self, forClassName: "SKScene")
            unarchiver.requiresSecureCoding = false
            defer { unarchiver.finishDecoding() }

            guard let scene = unarchiver.decodeObject(
                forKey: NSKeyedArchiveRootObjectKey
            ) as? GameScene else {
                print("❌ Failed to decode GameScene")
                return
            }
            scene.viewModel = self.gameSceneModel
            scene.scaleMode = .aspectFill

            Task { @MainActor in
                self.scene = scene
                try? await Task.sleep(nanoseconds: 300_000_000)
                withAnimation {
                    self.sceneIsReady = true
                }
            }
        }
    }
    
    private func subscribeToSceneModel() {
        guard let model = gameSceneModel else { return }
        
        model.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in
                self?.handleSceneEvent(event)
            }
            .store(in: &cancellables)
    }
}

extension GameViewModel {
    private func handleLevelLoadError(_ error: Error) {
        print("❌ Level load error:", error)

        if let parseError = error as? LevelParseError {
            print("❌ Parse error:", parseError.description)
        }
        sceneIsReady = false
    }
}
