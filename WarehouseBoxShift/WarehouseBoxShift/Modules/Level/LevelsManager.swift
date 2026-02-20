//  Created for WarehouseBoxShift in 2025
//  LevelsManager.swift
//

import SwiftUI
import Combine

final class LevelsManager: ObservableObject {
    static let shared: LevelsManager = .init()
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    let levelLimiter: Int = 20
    
    let allLevels: [Int] = Array.init(1...30)
    
    @Published var availableLevels: [Int] = [] {
        willSet(newValue) {
            guard newValue != availableLevels else {return}
            
            let stringArray = newValue.map({ String($0) })
            let string: String = stringArray.joined(separator: ",")
            
            openLevelsInDefaults = string
        }
    }
    
    @AppStorage("openLevelsInDefaults")
    private var openLevelsInDefaults: String = "1"
    
    init() {
        let stored = openLevelsInDefaults.components(separatedBy: ",").compactMap({ Int($0) })
        print("stored: \(stored)")
        availableLevels = stored
    }
    
    @discardableResult
    func nextAvailableUpdated(for currentLevel: Int?) -> Bool {
        guard let currentLevel else { return false }
        let indexOfCurrentLevel: Int = allLevels.firstIndex(where: { currentLevel == $0 } ) ?? 0
        let nextIndexLevel = allLevels.index(after: indexOfCurrentLevel)
        guard allLevels.count > nextIndexLevel else {
            return false
        }
        let newLevel = allLevels[nextIndexLevel]
        if !availableLevels.contains(newLevel) {
            availableLevels.append(newLevel)
            return true
        } else {
            return false
        }
    }
    
    func lastAvailableLevel() -> Int {
        let limit = levelLimiter
        
        return availableLevels
            .filter { $0 <= limit }
            .max()
        ?? 1
    }
    
    func isFinalLevel(_ level: Int) -> Bool {
        let maxPlayable = min(levelLimiter, allLevels.last ?? level)
        return level >= maxPlayable
    }
}
