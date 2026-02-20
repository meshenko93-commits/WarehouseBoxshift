
//ShopView.swift

import SwiftUI
import Combine

//MARK: - ShopViewModel
final class ShopViewModel: ObservableObject {
    @Published private(set) var blockerIsActive: Bool = false
    
    @Published private(set) var selectedTab: ShopTab = .coins
    @Published private(set) var coinsItems: [ProductType] = [.item1, .item2, .item3]
    @Published private(set) var boostItems: [BoostItem] = []
    
    private let storeManager = StoreManager.shared
    private let storage = StorageService.shared
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        setupSubscriptions()
        reload()
    }
    
    private func setupSubscriptions() {
        storeManager.purchaseEvent
            .sink { [weak self] product in
                guard let self, let product else { return }
                storage.coinsCount += product.amount
                SoundsManager.shared.playSound(.purchase)
            }
            .store(in: &cancellables)
        
        storeManager.$isPurchaseProcessing
            .receive(on: RunLoop.main)
            .assign(to: &$blockerIsActive)
    }
    
    var coinsEnough: Bool {
        guard let minPrice = boostItems.map(\.type.price).min() else { return false }
        return storage.coinsCount >= minPrice
    }
    
    func handle(_ product: ProductType) {
        storeManager.purchase(product)
    }
    
    
    func handleBoost(type: BoostType) {
        let currentCount = count(for: type)
        guard currentCount < type.maxCount else { return }
        guard storage.coinsCount >= type.price else { return }
        
        storage.coinsCount -= type.price
        setCount(currentCount + 1, for: type)
        
        reload()
        SoundsManager.shared.playSound(.purchase)
    }

    func didTapLeft() { withAnimation { selectedTab = .coins } }
    
    func didTapRight() { withAnimation { selectedTab = .boosts } }
}

extension ShopViewModel {
    private func reload() {
        boostItems = BoostType.allCases.map { type in
            BoostItem(
                type: type,
                count: count(for: type),
                coins: storage.coinsCount
            )
        }
    }
    
    private func count(for type: BoostType) -> Int {
        switch type {
            case .skip:   return storage.skipCount
            case .choose: return storage.chooseCount
            case .hint:   return storage.hintCount
        }
    }
    
    private func setCount(_ count: Int, for type: BoostType) {
        switch type {
            case .skip:   storage.skipCount = count
            case .choose: storage.chooseCount = count
            case .hint:   storage.hintCount = count
        }
    }
}

//MARK: - ShopView
struct ShopView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    @StateObject var viewModel: ShopViewModel = .init()
    
    var body: some View {
        BackgroundView()
            .overlay(contentView)
            .overlay {
                if viewModel.blockerIsActive {
                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .allowsHitTesting(true)
                }
            }
            .transition(.move(edge: .top))
    }
}

extension ShopView {
    private func header(type: HeaderType) -> some View {
        HeaderView(type: type) { action in
            switch action {
                case .openShop: coordinator.openShop()
                case .back:     coordinator.closeAll()
                default: break
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        VStack {
            header(type: .titled(viewModel.selectedTab.title))
            Spacer()
            tabView
            Spacer()
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    private var tabView: some View {
        HStack(spacing: Design.value(24)) {
            leftArrowButton
            
            switch viewModel.selectedTab {
                case .coins:
                    coinsItemsView
                case .boosts:
                    boostItemsView
            }
            rightArrowButton
        }
    }
    
    private var leftArrowButton: some View {
        ButtonTemplate(
            image: viewModel.selectedTab == .boosts ? .sliderLeft : .sliderLeftDisabled,
            width: Design.value(40)
        ) {
            viewModel.didTapLeft()
        }
        .padding(.trailing, Design.value(20))
        .disabled(viewModel.selectedTab == .coins)
    }
    
    private var rightArrowButton: some View {
        ButtonTemplate(
            image: viewModel.selectedTab == .coins ? .sliderRight : .sliderRightDisabled,
            width: Design.value(40)
        ) {
            viewModel.didTapRight()
        }
        .padding(.leading, Design.value(20))
        .disabled(viewModel.selectedTab == .boosts)
    }
    
    private var coinsItemsView: some View {
        ForEach(viewModel.coinsItems) { type in
            StoreItemView(type: type) {
                viewModel.handle(type)
            }
        }
        .transition(.fall(from: .leading))
    }
    
    private var boostItemsView: some View {
        ForEach(viewModel.boostItems) { item in
            BoostItemView(item: item) {
                viewModel.handleBoost(type: item.type)
            }
        }
        .transition(.fall(from: .trailing))
    }
}

// MARK: - StoreButton
struct StoreItemView: View {
    let type: ProductType
    var action: () -> Void
    
    var body: some View {
        ButtonView {
            action()
        } view: {
            Image(type.shopImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: Design.value(100))
        }
    }
}

// MARK: - BoostItemView
struct BoostItemView: View {
    let item: BoostItem
    let onTap: () -> Void

    var body: some View {
        ButtonView {
            onTap()
        } view: {
            Image(item.iconName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: Design.value(100))
                .overlay(alignment: .topTrailing) {
                    Text("\(item.count)/\(item.type.maxCount)")
                        .font(Design.concertOne(12))
                        .foregroundColor(.customPurple)
                        .padding(.trailing, Design.value(7))
                        .padding(.top, Design.value(47))
                }
        }
        .disabled(item.state != .buyable)
    }
}


#Preview {
    ShopView()
}
