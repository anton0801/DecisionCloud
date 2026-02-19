import SwiftUI

struct SplashView: View {
    @State private var scale: CGFloat = 0.3
    @State private var opacity: Double = 0
    @State private var rotationAngle: Double = 0
    @State private var starsOpacity: Double = 0
    @State private var subtitleOffset: CGFloat = 30
    @State private var isFinished = false
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 120, animated: true)
            
            VStack(spacing: 16) {
                ZStack {
                    // Outer glow rings
                    ForEach(0..<3) { i in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.goldAccent.opacity(0.6 - Double(i) * 0.15), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1.5
                            )
                            .frame(width: CGFloat(120 + i * 30), height: CGFloat(120 + i * 30))
                            .rotationEffect(.degrees(rotationAngle + Double(i) * 30))
                            .opacity(starsOpacity)
                    }
                    
                    // Zeus bolt symbol
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.goldAccent, .white, .goldAccent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .goldAccent.opacity(0.8), radius: 20)
                        .scaleEffect(scale)
                        .opacity(opacity)
                }
                
                VStack(spacing: 6) {
                    Text("Decision Cloud")
                        .font(.system(size: 38, weight: .ultraLight, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(opacity)
                    
                    Text("Olympus decides")
                        .font(.system(size: 16, weight: .light, design: .rounded))
                        .foregroundColor(.goldAccent.opacity(0.85))
                        .offset(y: subtitleOffset)
                        .opacity(opacity)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear { animateSplash() }
        .fullScreenCover(isPresented: $isFinished) {
            RootView()
        }
    }
    
    private func animateSplash() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.2)) {
            scale = 1.0
            opacity = 1.0
        }
        withAnimation(.easeOut(duration: 0.9).delay(0.4)) {
            starsOpacity = 1.0
            subtitleOffset = 0
        }
        withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
            rotationAngle = 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isFinished = true
            }
        }
    }
}
