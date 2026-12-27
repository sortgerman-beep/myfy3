import SwiftUI
import UIKit

extension Color {
    static let mystifyBackground = Color(red: 0.035, green: 0.043, blue: 0.055)
    static let mystifySurface = Color(red: 0.085, green: 0.095, blue: 0.115)
    static let mystifyAccent = Color(red: 0.48, green: 0.92, blue: 0.76)
    static let mystifySecondary = Color(red: 0.55, green: 0.58, blue: 0.63)
}

struct MystifyBackground: View {
    var body: some View {
        ZStack {
            Color.mystifyBackground.ignoresSafeArea()
            RadialGradient(colors: [Color.mystifyAccent.opacity(0.13), .clear], center: .topTrailing, startRadius: 10, endRadius: 430)
                .ignoresSafeArea()
            LinearGradient(colors: [.white.opacity(0.025), .clear, .black.opacity(0.22)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.07), lineWidth: 1))
    }
}

struct TrackArtwork: View {
    let data: Data?
    var size: CGFloat = 54

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [Color.mystifyAccent.opacity(0.38), Color.purple.opacity(0.38), Color.blue.opacity(0.28)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "waveform").font(.system(size: size * 0.34, weight: .medium)).foregroundStyle(.white.opacity(0.85))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.19, style: .continuous))
    }
}

func timeString(_ seconds: Double) -> String {
    guard seconds.isFinite && seconds >= 0 else { return "0:00" }
    let value = Int(seconds)
    return String(format: "%d:%02d", value / 60, value % 60)
}

struct MystifyEmptyState: View {
    let title: String
    let message: String
    let symbol: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 32)).foregroundStyle(Color.mystifySecondary)
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(Color.mystifySecondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.top, 54)
    }
}
