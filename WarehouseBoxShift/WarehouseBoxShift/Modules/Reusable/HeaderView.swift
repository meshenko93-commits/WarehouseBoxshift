//HeaderView.swift

import SwiftUI
import Combine

//MARK: - HeaderViewModel
final class HeaderViewModel: ObservableObject {
    @Published var coinsCount: Int
    @Published var isSoundOn: Bool
    @Published var isMusicOn: Bool
    
    private let musicService = MusicManager.shared
    private let soundsService = SoundsManager.shared
    private let storage = StorageService.shared
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    init() {
        self.isSoundOn = storage.soundsEnable
        self.isMusicOn = storage.musicEnable
        self.coinsCount = storage.coinsCount
        
        storage.events
            .receive(on: DispatchQueue.main)
            .filter({ $0 == .coinsCountUpdated })
            .sink { [weak self] _ in
                guard let self else { return }
                self.coinsCount = self.storage.coinsCount
            }
            .store(in: &cancellables)
    }
    
    func toggleSound() {
        isSoundOn.toggle()
        soundsService.toggle()
    }
    
    func toggleMusic() {
        isMusicOn.toggle()
        musicService.toggle()
    }
}

//MARK: - HeaderView
struct HeaderView: View {
    @StateObject var viewModel: HeaderViewModel = .init()
        
    let type: HeaderType
    
    let onAction: (HeaderAction) -> Void
    
    var body: some View {
        content
    }
}

//MARK: - Content
extension HeaderView {
    @ViewBuilder
    private var content: some View {
        HStack(spacing: Design.value(20)) {
            switch type {
                case .main:
                    shopButton
                    balance
                    Spacer()
                    musicButton
                    soundButton
                case .game(let headerModel):
                    pauseButton
                    levelView(headerModel.level)
                    Spacer()
                    timeView(headerModel.time)
                    restartButton
                case .titled(let title):
                    backButton
                    balance
                    Spacer()
                    titleView(title)
                case .popup:
                    homeButton
                    balance
                    Spacer()
                    musicButton
                    soundButton
            }
        }
    }
    
    private var pauseButton: some View {
        ButtonTemplate(image: .btnPause, width: Design.value(40)) {
            onAction(.pause)
        }
    }
    
    private var homeButton: some View {
        ButtonTemplate(image: .btnHome, width: Design.value(40)) {
            onAction(.back)
        }
    }
    
    private var restartButton: some View {
        ButtonTemplate(image: .btnRestart, width: Design.value(40)) {
            onAction(.restart)
        }
    }
    
    private var soundButton: some View {
        ButtonTemplate(image: viewModel.isSoundOn ? .btnSoundOn : .btnSoundOff,
                       width: Design.value(40)) {
            viewModel.toggleSound()
        }
    }
        
    private var musicButton: some View {
        ButtonTemplate(image: viewModel.isMusicOn ? .btnMusicOn : .btnMusicOff,
                       width: Design.value(40)) {
            viewModel.toggleMusic()
        }
    }
    
    private var shopButton: some View {
        ButtonTemplate(image: .btnShop,
                       width: Design.value(40)) {
            onAction(.openShop)
        }
    }
    
    private var backButton: some View {
        ButtonTemplate(image: .btnBackward, width: Design.value(40)) {
            onAction(.back)
        }
    }
    
    private func titleView(_ headerTitle: HeaderTitle) -> some View {
        Image(headerTitle.image)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: Design.value(40))
    }
    
    private func levelView(_ level: Int) -> some View {
        infoPill("LEVEL \(level.formattedString)")
    }

    @ViewBuilder
    private func timeView(_ time: TimeInterval?) -> some View {
        if let time {
            infoPill(time.formattedTime)
        }
    }
    
    private func infoPill(_ text: String) -> some View {
        Image(.timerBg)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: Design.value(101), height: Design.value(40))
            .overlay(alignment: .center) {
                Text(text)
                    .font(Design.concertOne(16))
                    .foregroundColor(.customWhite)
                    .offset(y: -2)
            }
    }
    
    private var balance: some View {
        Image(.balanceBg)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: Design.value(101), height: Design.value(40))
            .overlay(alignment: .leading) {
                Text(viewModel.coinsCount.formattedString)
                    .font(Design.concertOne(16))
                    .foregroundColor(.customWhite)
                    .frame(width: Design.value(50), alignment: .leading)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .offset(x: Design.value(30), y: -3)
            }
    }
}

//MARK: - HeaderType
enum HeaderType {
    case main
    case popup
    case game(GameHeaderModel)
    case titled(HeaderTitle)
}

//MARK: - HeaderTitle
enum HeaderTitle {
    case coins
    case boosts
    case mode
    case levels(GameMode)
    
    var image: String {
        switch self {
            case .coins: return "title_coins"
            case .boosts: return "title_boosts"
            case .mode: return "title_mode"
            case .levels(let mode):
                switch mode {
                    case .classic: return "title_classic_mode"
                    case .hardcore: return "title_hardcore_mode"
                }
        }
    }
}

//MARK: - HeaderAction
enum HeaderAction {
    case openShop
    case pause
    case restart
    case back
}

struct GameHeaderModel: Equatable {
    let level: Int
    let time: TimeInterval?
}

#Preview {
    HeaderView(type: .game(.init(level: 1, time: 1))) { _ in }
}
