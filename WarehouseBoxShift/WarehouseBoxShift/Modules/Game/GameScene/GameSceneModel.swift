//GameSceneModel.swift

import Foundation
import SwiftUI
import Combine

//MARK: - GameSceneModel
class GameSceneModel {
    private(set) var events: PassthroughSubject<GameSceneEvents, Never> = .init()
    private var timerCancellable: AnyCancellable?
    private var cancellables: Set<AnyCancellable> = .init()
    
    ///Game constants
    private let levelGrid: LevelGrid
    private let gameMode: GameMode
    private let storage: StorageService = .shared
    
    private var isTimerRunning: Bool = false
    
    ///Game variable
    var grid: LevelGrid { levelGrid }
    var mode: GameMode { gameMode }
    
    ///Published variable
    @Published private(set) var skipEnable: Bool
    @Published private(set) var chooseEnable: Bool
    @Published private(set) var hintEnable: Bool
    @Published private(set) var shouldShowTutorial: Bool = false
    @Published private(set) var timerValue: TimeInterval?
    
    init(levelName: String, mode: GameMode, loader: LevelsLoader, tutorialIsEnabled: Bool) throws {
        self.levelGrid = try loader.loadLevel(named: levelName)
        self.gameMode = mode
        self.skipEnable = storage.skipCount > 0
        self.chooseEnable = storage.chooseCount > 0
        self.hintEnable = storage.hintCount > 0
        self.shouldShowTutorial = tutorialIsEnabled
        
        if mode == .hardcore {
            setupTimer()
        }
    }
}

//MARK: - GameSceneModel Public Action
extension GameSceneModel {
    func winGame() {
        events.send(.win(coins: GameConstants.Level.coinsForLevel))
    }
    
    func loseGame() {
        stopTimer()
        events.send(.gameOver)
    }
    
    func tutorialDidFinish() {
        storage.tutorialIsEnabled = false
    }
    
    func useSkip() {
        storage.skipCount -= 1
        events.send(.skipLevel)
    }
    
    func useChoose() {
        storage.chooseCount -= 1
    }
    
    func useHint() {
        storage.hintCount -= 1
    }
    
    func setTimerPaused(_ paused: Bool) {
        if mode == .hardcore {
            paused ? pauseTimer() : resumeTimer()
        }
    }
}

//MARK: - Calculacions and other methods
extension GameSceneModel {
    private func setupTimer() {
        stopTimer()
        timerValue = GameConstants.Level.hardModeTime
        isTimerRunning = true
        
        timerCancellable = Timer
            .publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.updateTime() }
    }
    
    private func updateTime() {
        guard let timerValue, isTimerRunning else { return }
        guard timerValue > 0 else { stopTimer(); return }
        let newValue = timerValue - 1
        self.timerValue = newValue
        events.send(.updateTime(times: newValue))
    }
    
    private func pauseTimer() {
        isTimerRunning = false
    }
    
    private func resumeTimer() {
        isTimerRunning = true
    }
    
    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
        timerValue = nil
    }
}

//MARK: - GameSceneEvents
enum GameSceneEvents {
    case gameOver
    case win(coins: Int)
    case updateTime(times: TimeInterval?)
    case skipLevel
}
