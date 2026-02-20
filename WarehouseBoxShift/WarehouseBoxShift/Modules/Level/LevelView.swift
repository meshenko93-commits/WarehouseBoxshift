//  Created for WarehouseBoxShift in 2025
//  LevelView.swift
//

import SwiftUI
import Combine

//MARK: - LevelViewModel
@MainActor
final class LevelViewModel: ObservableObject {
    @Published private(set) var items: [LevelItem] = []
    @Published private(set) var isAllAvailableCompleted: Bool = false

    private let levels = LevelsManager.shared
    private var cancellables: Set<AnyCancellable> = []

    init() {
        levels.$availableLevels
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.rebuild(currentLevel: self.levels.lastAvailableLevel())
            }
            .store(in: &cancellables)
    }

    func initialRebuild() {
        rebuild(currentLevel: levels.lastAvailableLevel())
    }
    
    private func rebuild(currentLevel: Int = 1) {
        let availableLimit = levels.levelLimiter
        let all = levels.allLevels
        let openSet = Set(levels.availableLevels.filter { $0 <= availableLimit })

        items = all.map { lvl in
            LevelItem(
                id: lvl,
                isLocked: !openSet.contains(lvl) || lvl > availableLimit,
                isCurrent: lvl == currentLevel
            )
        }
        isAllAvailableCompleted = openSet.count >= availableLimit
    }

    func canOpen(_ level: Int) -> Bool {
        level <= levels.levelLimiter && levels.availableLevels.contains(level)
    }
}

//MARK: - LevelView
struct LevelView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    @StateObject var viewModel: LevelViewModel = .init()
    
    @State private var showGrid = false
    
    var body: some View {
        BackgroundView()
            .overlay(contentView)
            .overlay(alignment: .bottom) { levelsDone }
            .transition(.move(edge: .trailing))
            .onAppear {
                viewModel.initialRebuild()
                withAnimation { showGrid = true }
            }
    }
}

extension LevelView {
    @ViewBuilder
    private var contentView: some View {
        VStack {
            header
            Spacer()
            levelsGrid
            Spacer()
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    @ViewBuilder
    private var header: some View {
        if let mode = coordinator.gameContext.mode {
            HeaderView(type: .titled(.levels(mode))) { action in
                switch action {
                    case .openShop: coordinator.openShop()
                    case .back:     coordinator.popOverlay()
                    default: break
                }
            }
        }
    }
    
    private var levelsGrid: some View {
        let columns = Array(
            repeating: GridItem(
                .fixed(Design.value(44)),
                spacing: Design.value(14)
            ),
            count: 10
        )
        return LazyVGrid(columns: columns, spacing: Design.value(18)) {
            ForEach(viewModel.items) { item in
                LevelCell(item: item) {
                    if viewModel.canOpen(item.id) {
                        coordinator.selectLevel(item.id)
                    }
                }
            }
        }
        .padding(.horizontal, Design.value(16))
        .offset(x: showGrid ? 0 : Design.value(700))
    }
    
    @ViewBuilder
    private var levelsDone: some View {
        if viewModel.isAllAvailableCompleted {
            Image(.lvlsNotification)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: Design.value(17))
                .padding(.bottom, Design.value(20))
        }
    }
}

//MARK: - LevelCell
struct LevelCell: View {
    let item: LevelItem
    let tap: () -> Void

    var body: some View {
        ButtonView {
            tap()
        } view: {
            Image(bgImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: Design.value(40), height: Design.value(40))
        }
        .disabled(item.isLocked)
    }
    
    private var bgImage: String {
        if item.isLocked { return "ic_lvl_lock" }
        
        let defaultPrefix = "ic_lvl"
        let level = "_\(item.id)"
        let isCurrent = item.isCurrent ? "_1" : "_2"
        return defaultPrefix + level + isCurrent
    }
}

struct LevelItem: Identifiable, Equatable {
    let id: Int
    let isLocked: Bool
    let isCurrent: Bool
}

#Preview {
    LevelView()
        .environmentObject(AppCoordinator())
}
