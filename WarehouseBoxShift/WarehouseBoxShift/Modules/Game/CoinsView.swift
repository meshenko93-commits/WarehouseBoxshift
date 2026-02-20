//  Created for WarehouseBoxShift in 2025
//  CoinsView.swift
//

import SwiftUI

//MARK: - CoinsView
struct CoinsView: View {
    var body: some View {
        GeometryReader { geo in
            ZigZagCoinsView(
                image: Image(.elCoin),
                from: CGPoint(x: geo.size.width / 2 + Design.value(30),
                              y: geo.size.height / 2),
                to: CGPoint(x: geo.size.width / 2 - Design.value(230),
                            y: -geo.size.height / 3 - Design.value(0)),
                count: 15
            )
        }
    }
}

//MARK: - ZigZagCoinsView
struct ZigZagCoinsView: View {
    let image: Image
    let from: CGPoint
    let to: CGPoint
    let count: Int
    let duration: Double = 1.2
    let delayBetween: Double = 0.1
    let amplitude: CGFloat = 15
    let zigzags: Int = 1
    
    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                SingleCoinView(
                    image: image,
                    from: from,
                    to: to,
                    duration: duration,
                    delay: Double(index) * delayBetween,
                    amplitude: amplitude,
                    zigzags: zigzags
                )
            }
        }
    }
}

//MARK: - SingleCoinView
struct SingleCoinView: View {
    let image: Image
    let from: CGPoint
    let to: CGPoint
    let duration: Double
    let delay: Double
    let amplitude: CGFloat
    let zigzags: Int
    
    @State private var progress: CGFloat = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        image
            .resizable()
            .frame(width: Design.value(32), height: Design.value(32))
            .modifier(
                ZigZagMotion(
                    progress: progress,
                    from: from,
                    to: to,
                    amplitude: amplitude,
                    zigzags: zigzags
                )
            )
            .opacity(opacity)
            .onAppear {
                progress = 0
                
                withAnimation(
                    .easeOut(duration: duration)
                    .delay(delay)
                ) {
                    progress = 1
                }
                withAnimation(
                    .easeOut(duration: 0.2)
                    .delay(delay + duration - 0.2)
                ) {
                    opacity = 0
                }
            }
    }
}

//MARK: - ZigZagMotion
struct ZigZagMotion: AnimatableModifier {
    var progress: CGFloat
    let from: CGPoint
    let to: CGPoint
    let amplitude: CGFloat
    let zigzags: Int
    
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    
    func body(content: Content) -> some View {
        let x = from.x + (to.x - from.x) * progress
        let y = from.y + (to.y - from.y) * progress
        
        let dx = to.x - from.x
        let dy = to.y - from.y
        let length = max(sqrt(dx * dx + dy * dy), 0.0001)
        
        let nx = -dy / length
        let ny =  dx / length
        
        let wave = sin(progress * CGFloat(zigzags) * .pi * 2)
        
        let offsetX = x + nx * amplitude * wave
        let offsetY = y + ny * amplitude * wave
        
        return content
            .position(x: offsetX, y: offsetY)
    }
}

#Preview {
    PopupView(viewModel: .init(type: .levelComplete(coins: 500, isLast: true, showCoins: true), gameHeaderModel: .init(level: 1, time: 1)))
        .overlay(alignment: .top) {
            HeaderView(type: .popup) {_ in
                
            }
        }
}
