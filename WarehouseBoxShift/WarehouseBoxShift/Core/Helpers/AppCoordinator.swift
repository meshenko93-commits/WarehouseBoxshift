//  Created for WarehouseBoxShift in 2025
//  AppCoordinator.swift
//


import SwiftUI
import Combine

final class AppCoordinator: ObservableObject {
    @Published var overlayStack: [OverlayRoute] = []
    @Published var modal: ModalRoute? = nil
    @Published var push: PushRoute? = nil

    enum OverlayRoute: Hashable { case shop, mode, level }
    enum ModalRoute: Hashable { case share, contact, privacy }
    enum PushRoute: Hashable { case game }
    
    private var isTransitioning = false
    private let transitionDuration: TimeInterval = 0.35
    
    private(set) var gameContext = GameLaunchContext()

    private func lockTransitions() {
        isTransitioning = true
        DispatchQueue.main.asyncAfter(deadline: .now() + transitionDuration) { [weak self] in
            self?.isTransitioning = false
        }
    }

    func pushOverlay(_ route: OverlayRoute) {
        guard !isTransitioning else { return }
        guard !overlayStack.contains(route) else { return }
        lockTransitions()
        overlayStack.append(route)
    }

    func popOverlay() {
        guard !isTransitioning else { return }
        guard !overlayStack.isEmpty else { return }
        lockTransitions()
        _ = overlayStack.popLast()
    }

    func popToRootOverlay() {
        guard !isTransitioning else { return }
        guard !overlayStack.isEmpty else { return }
        lockTransitions()
        overlayStack.removeAll()
    }

    func startGame() {
        guard !isTransitioning else { return }
        lockTransitions()
        push = .game
    }

    func closeAll() {
        guard !isTransitioning else { return }
        lockTransitions()
        overlayStack.removeAll()
        push = nil
    }
    
    func closePush() {
        push = nil
    }
    
    func closeModal() {
        modal = nil
    }
    
    // Convenience
    func openShop()    { pushOverlay(.shop) }
    func openMode()    { pushOverlay(.mode) }
    func openLevel()   { pushOverlay(.level) }
    func openShare()   { modal = .share }
    func openContact() { modal = .contact }
    func openPrivacy() { modal = .privacy }
}

extension AppCoordinator {
    func selectMode(_ mode: GameMode) {
        gameContext.mode = mode
        openLevel()
    }
    
    func selectLevel(_ level: Int) {
        gameContext.level = level
        startGame()
    }
}

struct GameLaunchContext: Equatable {
    var mode: GameMode?
    var level: Int?
}

enum GameMode {
    case classic
    case hardcore
    
    var heroTextures: HeroTextures {
        switch self {
        case .classic:
            return HeroTextures(prefix: "character")
        case .hardcore:
            return HeroTextures(prefix: "character_h")
        }
    }
}
