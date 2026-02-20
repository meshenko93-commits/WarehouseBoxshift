//  Created for WarehouseBoxShift in 2025
//  ModeView.swift
//

import SwiftUI
import Combine

//MARK: - ModeViewModel
@MainActor
final class ModeViewModel: ObservableObject {
    @Published private(set) var hardcoreIsEnabled: Bool
    @Published private(set) var coinsCount: Int
    
    private let hardcorePrice: Int = 2000
    private let storage = StorageService.shared
    
    var hasEnoughMoney: Bool { coinsCount >= hardcorePrice }
 
    let modeEvent = PassthroughSubject<GameMode, Never>()
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        hardcoreIsEnabled = storage.hardcoreIsEnabled
        coinsCount = storage.coinsCount
        storage.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in
                guard let self else { return }
                switch event {
                    case .hardcoreUpdated:
                        self.hardcoreIsEnabled = self.storage.hardcoreIsEnabled
                    case .coinsCountUpdated:
                        self.coinsCount = self.storage.coinsCount
                    default: break
                }
            }
            .store(in: &cancellables)
    }
    
    private func selectedMode(_ mode: GameMode) {
        modeEvent.send(mode)
    }
    
    func classicTapped() {
        selectedMode(.classic)
    }
    
    func hardcoreTapped() {
        if hardcoreIsEnabled {
            selectedMode(.hardcore)
            return
        }
        guard hasEnoughMoney && !hardcoreIsEnabled else { return }
        coinsCount -= hardcorePrice
        hardcoreIsEnabled = true

        storage.coinsCount -= hardcorePrice
        storage.hardcoreIsEnabled = true
        
        SoundsManager.shared.playSound(.purchase)
    }
}

//MARK: - ModeView
struct ModeView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    @StateObject var viewModel: ModeViewModel = .init()
    
    var body: some View {
        BackgroundView()
            .overlay(contentView)
            .onReceive(viewModel.modeEvent) { mode in
                coordinator.selectMode(mode)
            }
            .transition(.move(edge: .trailing))
    }
}

extension ModeView {
    @ViewBuilder
    private var contentView: some View {
        VStack {
            header(type: .titled(.mode))
            Spacer()
            modeButtons
            Spacer()
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    private func header(type: HeaderType) -> some View {
        HeaderView(type: type) { action in
            switch action {
                case .openShop: coordinator.openShop()
                case .back:     coordinator.popOverlay()
                default: break
            }
        }
    }
    
    private var modeButtons: some View {
        HStack(spacing: Design.value(24)) {
            ButtonView {
                viewModel.classicTapped()
            } view: {
                Image(.modeItemClassic)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(100))
            }
            ButtonView {
                viewModel.hardcoreTapped()
            } view: {
                Image(hardcoreImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: Design.value(100))
            }
            .disabled(!viewModel.hasEnoughMoney && !viewModel.hardcoreIsEnabled)
        }
    }
    
    var hardcoreImage: ImageResource {
        if viewModel.hardcoreIsEnabled {
            return .modeItemHardcoreOpen
        }
        if viewModel.hasEnoughMoney && !viewModel.hardcoreIsEnabled {
            return .modeItemHardcore
        }
        return .modeItemHardcoreDisabled
    }
}

#Preview {
    ModeView()
        .environmentObject(AppCoordinator())
}
