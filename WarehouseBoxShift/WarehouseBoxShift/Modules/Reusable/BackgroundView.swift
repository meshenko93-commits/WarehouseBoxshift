//BackgroundView.swift

import SwiftUI
import Combine

//MARK: - BackgroundView
struct BackgroundView: View {
    var body: some View {
        GeometryReader { geo in
            Image(.bg)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
        }
        .ignoresSafeArea()
    }
}
