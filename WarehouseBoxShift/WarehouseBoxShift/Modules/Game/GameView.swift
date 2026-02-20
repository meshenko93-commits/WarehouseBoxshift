//GameView.swift

import SwiftUI
import SpriteKit
import Combine

//MARK: - GameView
struct GameView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    @StateObject var viewModel: GameViewModel
    
    var body: some View {
        BackgroundView()
            .overlay {
                if let scene = viewModel.scene {
                    SpriteView(scene: scene, options: [.allowsTransparency])
                }
            }
            .overlay(alignment: .top) {
                if let gameHeaderModel = viewModel.gameHeaderModel {
                    header(.game(gameHeaderModel))
                }
            }
            .overlay(popupView)
            .overlay {
                if !viewModel.sceneIsReady { loadingView }
            }
            .onReceive(viewModel.openLevelsPublisher) {
                coordinator.closePush()
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
            .onAppear {
                viewModel.setupNewGame()
            }
    }
}


//MARK: - Content
extension GameView {
    private func header(_ type: HeaderType) -> some View {
        HeaderView(type: type) { action in
            switch action {
                case .pause:   viewModel.pause()
                case .restart: viewModel.restartRound()
                case .back:    coordinator.closeAll()
                default:       return
            }
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    @ViewBuilder
    private var popupView: some View {
        Group {
            if let popupViewModel = viewModel.popupViewModel, viewModel.popupIsActive {
                PopupView(viewModel: popupViewModel)
                    .overlay(alignment: .top) {
                        header(.popup)
                    }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .animation(.default, value: viewModel.popupIsActive)
    }
    
    private var loadingView: some View {
        BackgroundView()
            .overlay( Color.black.opacity(0.5) )
            .overlay(
                ProgressView("")
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            )
    }
}

#Preview {
    GameView(viewModel: .init(launchContext: .init(mode: .classic, level: 1)))
        .environmentObject(AppCoordinator())
}
