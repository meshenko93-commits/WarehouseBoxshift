//  Created for WarehouseBoxShift in 2025
//  PopupViewModel.swift
//

import SwiftUI
import Combine

//MARK: - PopupViewModel
final class PopupViewModel: ObservableObject {
    @Published var type: PopupType
    @Published var gameHeaderModel: GameHeaderModel
    
    private(set) var events: PassthroughSubject<PopupEvents, Never> = .init()
    
    init(type: PopupType, gameHeaderModel: GameHeaderModel) {
        self.type = type
        self.gameHeaderModel = gameHeaderModel
    }
    func onLevelsTapped()       { events.send(.openLevels) }
    func onRestartTapped()      { events.send(.restart) }
    func onReturnToGameTapped() { events.send(.returnToGame) }
    func onNextLevelTapped()    { events.send(.nextLevel) }
}

// MARK: - PopupView
struct PopupView: View {
    @ObservedObject var viewModel: PopupViewModel
    
    var body: some View {
        BackgroundView()
            .overlay(alignment: .bottom) { content }
            .overlay(logo(viewModel.type.logo))
            .overlay(coinsView)
            .ignoresSafeArea()
            .transition(.move(edge: .bottom))
            .onAppear {
                switch viewModel.type {
                    case .levelComplete:
                        SoundsManager.shared.playSound(.win)
                    case .gameOver:
                        SoundsManager.shared.playSound(.lose)
                    default:
                        break
                }
            }
    }
}

extension PopupView {
    @ViewBuilder
    private var content: some View {
        HStack {
            switch viewModel.type {
                case .pause:
                    levelsButton
                    Spacer()
                    returnButton
                case .gameOver:
                    levelsButton
                    Spacer()
                    restartButton
                    Spacer()
                    nextLevelButton(isEnabled: false)
                case .levelComplete(_, let isLast, _):
                    levelsButton
                    Spacer()
                    restartButton
                    Spacer()
                    nextLevelButton(isEnabled: !isLast)
            }
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    private func logo(_ image: String) -> some View {
        Image(image)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: Design.value(57))
    }
    
    private var returnButton: some View {
        ButtonTemplate(image: .btnPlay, width: Design.value(40)) {
            viewModel.onReturnToGameTapped()
        }
    }
    
    private var levelsButton: some View {
        ButtonTemplate(image: .btnLvls, width: Design.value(40)) {
            viewModel.onLevelsTapped()
        }
    }
    
    private var restartButton: some View {
        ButtonTemplate(image: .btnRestart, width: Design.value(40)) {
            viewModel.onRestartTapped()
        }
    }
    
    private func nextLevelButton(isEnabled: Bool) -> some View {
        ButtonTemplate(image: isEnabled ? .btnNext : .btnNextDisabled, width: Design.value(40)) {
            viewModel.onNextLevelTapped()
        }
        .disabled(!isEnabled)
    }

    @ViewBuilder
    private var coinsView: some View {
        if case .levelComplete(let coins, let isLast, let isNewLevel) = viewModel.type {
            ZStack {
                if isNewLevel {
                    ZStack {
                        Text("+" + coins.formattedString)
                            .font(Design.concertOne(18))
                            .foregroundStyle(.customWhite)
                            .padding(.trailing, Design.value(10))
                        
                        CoinsView()
                    }
                }
                if isLast {
                    Image(.lvlsNotification)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: Design.value(17))
                        .padding(.top, Design.value(50))
                }
            }
            .padding(.top, Design.value(125))
        }
    }
}

enum PopupType: Equatable {
    case pause
    case gameOver
    case levelComplete(coins: Int, isLast: Bool, showCoins: Bool)
    
    var logo: String {
        switch self {
            case .pause:         return "title_pause"
            case .gameOver:      return "title_lose"
            case .levelComplete: return "title_win"
        }
    }
}

// MARK: - PopupEvents
enum PopupEvents {
    case nextLevel
    case restart
    case returnToGame
    case openLevels
}

#Preview {
    PopupView(viewModel: .init(type: .levelComplete(coins: 500, isLast: true, showCoins: true), gameHeaderModel: .init(level: 1, time: 1)))
        .overlay(alignment: .top) {
            HeaderView(type: .popup) {_ in
                
            }
        }
}
