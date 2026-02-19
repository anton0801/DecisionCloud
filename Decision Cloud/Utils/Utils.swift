// SharedComponents.swift
import SwiftUI

// MARK: - Color Extensions
extension Color {
    static let cosmicDark = Color(hex: "0B0E2E")
    static let cosmicMid  = Color(hex: "1A2151")
    static let stellarBlue = Color(hex: "3B5BDB")
    static let goldAccent  = Color(hex: "FFD700")
    static let cosmicPurple = Color(hex: "2D1B69")
    
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Cosmic Background
struct CosmicBackgroundView: View {
    let starCount: Int
    let animated: Bool
    @State private var twinkle = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.cosmicDark, Color(hex: "0D1240"), Color(hex: "1A0B3B")],
                startPoint: .top, endPoint: .bottom
            )
            
            ForEach(0..<starCount, id: \.self) { i in
                StarDot(index: i, twinkle: twinkle)
            }
        }
        .onAppear {
            if animated {
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    twinkle = true
                }
            }
        }
    }
}

struct StarDot: View {
    let index: Int
    let twinkle: Bool
    
    private var x: CGFloat { CGFloat((index * 137 + 50) % 400) / 400.0 }
    private var y: CGFloat { CGFloat((index * 97 + 70) % 800) / 800.0 }
    private var size: CGFloat { CGFloat((index % 3) + 1) * 0.9 }
    private var delay: Double { Double(index % 10) * 0.25 }
    
    var body: some View {
        GeometryReader { geo in
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
                .opacity(twinkle ? (index % 2 == 0 ? 0.9 : 0.3) : (index % 2 == 0 ? 0.3 : 0.8))
                .animation(.easeInOut(duration: 1.5 + Double(index % 5) * 0.3).repeatForever(autoreverses: true).delay(delay), value: twinkle)
                .position(x: geo.size.width * x, y: geo.size.height * y)
        }
    }
}

// MARK: - Particle Ring
struct ParticleRingView: View {
    let color: Color
    @State private var expand = false
    
    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { i in
                Circle()
                    .fill(color.opacity(0.6))
                    .frame(width: 4, height: 4)
                    .offset(y: expand ? -110 : -60)
                    .rotationEffect(.degrees(Double(i) * 22.5))
                    .opacity(expand ? 0 : 0.7)
                    .animation(
                        .easeOut(duration: 1.8).repeatForever(autoreverses: false).delay(Double(i) * 0.05),
                        value: expand
                    )
            }
        }
        .onAppear { expand = true }
    }
}

// MARK: - Glass Card
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 20
    var borderColor: Color = .white.opacity(0.15)
    var padding: CGFloat = 16
    @ViewBuilder let content: Content
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(borderColor, lineWidth: 1)
                    )
            )
    }
}

// MARK: - Gold Card (Favorites)
struct GoldCard<Content: View>: View {
    @ViewBuilder let content: Content
    
    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "1A1400").opacity(0.9), Color(hex: "2A2000").opacity(0.9)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(colors: [.goldAccent, .goldAccent.opacity(0.3), .goldAccent],
                                               startPoint: .topLeading, endPoint: .bottomTrailing),
                                lineWidth: 1.5
                            )
                    )
            )
    }
}

// MARK: - Spring Button Style
struct SpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Confidence Stars
struct ConfidenceStarsView: View {
    @Binding var stars: Int
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...5, id: \.self) { i in
                Image(systemName: i <= stars ? "star.fill" : "star")
                    .foregroundColor(i <= stars ? .goldAccent : .white.opacity(0.3))
                    .font(.system(size: 18))
                    .onTapGesture {
                        withAnimation(.spring()) { stars = i }
                        HapticManager.shared.light()
                    }
            }
        }
    }
}

// MARK: - Haptics
final class HapticManager {
    static let shared = HapticManager()
    private init() {}
    
    func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    func heavy() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}
