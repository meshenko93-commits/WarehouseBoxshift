//  Design.swift
//

import SwiftUI

enum Design {
    private static let referenceWidth: CGFloat = 375
    
    static var baseUnit: CGFloat {
        let size = UIScreen.main.bounds.size
        return min(size.width, size.height) / referenceWidth
    }
    
    static func concertOne(_ size: CGFloat) -> Font {
        .concertOne(size: size * baseUnit)
    }

    static func value(_ value: CGFloat) -> CGFloat {
        value * baseUnit
    }
    
    static func size(_ value: CGSize) -> CGSize {
        .init(width: value.width * baseUnit, height: value.height * baseUnit)
    }
}
