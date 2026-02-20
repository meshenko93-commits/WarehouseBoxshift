//  MainView.swift

import SwiftUI
import Combine

//MARK: - MainView
struct MainView: View {
    @EnvironmentObject private var coordinator: AppCoordinator
    
    var body: some View {
        NavigationView {
            BackgroundView()
                .overlay(contentView)
                .overlay(overlayStackView)
                .overlay(pushLinks)
                .fullScreenCover(isPresented: modalBinding(.share), content: {
                    ActivityView(text: Links.appId.rawValue)
                })
                .fullScreenCover(isPresented: modalBinding(.contact), content: {
                    SafariWebView(url: .init(string: Links.contactUs.rawValue)!)
                })
                .fullScreenCover(isPresented: modalBinding(.privacy), content: {
                    SafariWebView(url: .init(string: Links.privacyPolicy.rawValue)!)
                })
                .animation(.default, value: coordinator.overlayStack)
                .ignoresSafeArea()
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private func modalBinding(_ route: AppCoordinator.ModalRoute) -> Binding<Bool> {
        Binding(
            get: { coordinator.modal == route },
            set: { if !$0 { coordinator.closeModal() } }
        )
    }
}

extension MainView {
    private var pushLinks: some View {
        Group {
            NavigationLink(
                "",
                destination: GameView(viewModel: .init(launchContext: coordinator.gameContext)),
                isActive: Binding(
                    get: { coordinator.push == .game },
                    set: { if !$0 { coordinator.closePush() } }
                )
            )
        }
    }
    
    @ViewBuilder
    private var overlayStackView: some View {
        ForEach(Array(coordinator.overlayStack.enumerated()), id: \.element) { index, route in
            overlayView(for: route)
                .zIndex(Double(index + 1))
        }
    }
    
    @ViewBuilder
    private func overlayView(for route: AppCoordinator.OverlayRoute) -> some View {
        switch route {
            case .mode:  ModeView()
            case .level: LevelView()
            case .shop:  ShopView()
        }
    }
}

//MARK: - Content
extension MainView {
    @ViewBuilder
    private var contentView: some View {
        VStack {
            header
            Spacer()
            playButton
            Spacer()
            utilitiesView
        }
        .frame(width: Design.value(620))
        .padding(.vertical, Design.value(20))
    }
    
    private var header: some View {
        HeaderView(type: .main) { action in
            switch action {
                case .openShop: coordinator.openShop()
                case .back:     coordinator.popOverlay()
                default: break
            }
        }
    }
    
    private var playButton: some View {
        ButtonTemplate(image: .btnStart, width: Design.value(123)) {
            coordinator.openMode()
        }
    }
    
    private var utilitiesView: some View {
        HStack {
            ButtonTemplate(image: .btnShare, width: Design.value(40)) {
                coordinator.openShare()
            }
            Spacer()
            ButtonTemplate(image: .btnPrivacyPolicy, width: Design.value(40)) {
                coordinator.openPrivacy()
            }
            Spacer()
            ButtonTemplate(image: .btnContactUs, width: Design.value(40)) {
                coordinator.openContact()
            }
        }
    }
}


#Preview {
    MainView()
        .environmentObject(AppCoordinator())
}
