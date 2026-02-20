
//StorageService.swift

import Foundation
import SwiftUI
import Combine

enum StorageServiceEvents {
    case coinsCountUpdated
    case skipCountUpdated
    case chooseCountUpdated
    case hintCountUpdated
    case hardcoreUpdated
}

final class StorageService: ObservableObject {
    static let shared: StorageService = .init()
    
    var events: PassthroughSubject<StorageServiceEvents, Never> = .init()
    private init() {}
    
    @AppStorage("sounds_enable") var soundsEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("music_enable") var musicEnable: Bool = true {
        didSet { objectWillChange.send() }
    }
    
    @AppStorage("tutorial_is_enabled") var tutorialIsEnabled: Bool = true

    @AppStorage("hardcore_is_enabled") var hardcoreIsEnabled: Bool = false {
        didSet { events.send(.hardcoreUpdated); objectWillChange.send() }
    }
    @AppStorage("coins_count") var coinsCount: Int = 0 {
        didSet { events.send(.coinsCountUpdated); objectWillChange.send() }
    }
    @AppStorage("skip_count") var skipCount: Int = 0 {
        didSet { events.send(.skipCountUpdated); objectWillChange.send() }
    }
    @AppStorage("choose_count") var chooseCount: Int = 0 {
        didSet { events.send(.chooseCountUpdated); objectWillChange.send() }
    }
    @AppStorage("hint_count") var hintCount: Int = 0 {
        didSet { events.send(.hintCountUpdated); objectWillChange.send() }
    }
}

//MARK: - Preload
extension StorageService {
    static func preload() {
        let _ = SoundsManager.shared
    }
}
