import SwiftUI

struct OnboardingPage {
    let title: String
    let subtitle: String
    let symbolName: String
    let accentColor: Color
}

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    @State private var symbolScale: [CGFloat] = Array(repeating: 0.5, count: 4)
    @State private var symbolOpacity: [Double] = Array(repeating: 0, count: 4)
    @State private var floatOffset: CGFloat = 0
    @State private var particlesVisible = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "When in doubt,\nlook above",
            subtitle: "The stars of Olympus are ready\nto guide your path",
            symbolName: "sparkles",
            accentColor: .goldAccent
        ),
        OnboardingPage(
            title: "Weigh\nyour options",
            subtitle: "Add variants, set their weight,\nlet fate find balance",
            symbolName: "scale.3d",
            accentColor: .stellarBlue
        ),
        OnboardingPage(
            title: "You create choices —\nOlympus picks",
            subtitle: "Zeus himself spins\nthe wheel of fate",
            symbolName: "bolt.circle",
            accentColor: .goldAccent
        ),
        OnboardingPage(
            title: "Every decision\nleaves a star",
            subtitle: "Your history of choices\nbecomes your constellation",
            symbolName: "star.fill",
            accentColor: Color(hex: "C084FC")
        )
    ]
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 100, animated: true)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Illustration area
                ZStack {
                    if particlesVisible {
                        ParticleRingView(color: pages[currentPage].accentColor)
                            .transition(.opacity)
                    }
                    
                    Image(systemName: pages[currentPage].symbolName)
                        .font(.system(size: 100, weight: .ultraLight))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [pages[currentPage].accentColor, .white],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: pages[currentPage].accentColor.opacity(0.7), radius: 30)
                        .scaleEffect(symbolScale[currentPage])
                        .opacity(symbolOpacity[currentPage])
                        .offset(y: floatOffset)
                        .animation(
                            .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                            value: floatOffset
                        )
                }
                .frame(height: 220)
                
                Spacer()
                
                // Text card
                VStack(spacing: 14) {
                    Text(pages[currentPage].title)
                        .font(.system(size: 32, weight: .ultraLight, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                        .id("title_\(currentPage)")
                    
                    Text(pages[currentPage].subtitle)
                        .font(.system(size: 16, weight: .light, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .transition(.opacity)
                        .id("sub_\(currentPage)")
                }
                .padding(.horizontal, 36)
                
                Spacer()
                
                // Page dots
                HStack(spacing: 10) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? Color.goldAccent : Color.white.opacity(0.3))
                            .frame(width: i == currentPage ? 28 : 8, height: 8)
                            .animation(.spring(response: 0.4), value: currentPage)
                    }
                }
                
                Spacer().frame(height: 32)
                
                // Navigation buttons
                HStack(spacing: 16) {
                    if currentPage > 0 {
                        Button(action: prevPage) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                                .frame(width: 52, height: 52)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    Button(action: nextOrFinish) {
                        HStack(spacing: 8) {
                            Text(currentPage == pages.count - 1 ? "Ask a question" : "Continue")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                            Image(systemName: currentPage == pages.count - 1 ? "bolt.fill" : "arrow.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "0B0E2E"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [.goldAccent, Color(hex: "FFA500")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(color: .goldAccent.opacity(0.4), radius: 12, y: 4)
                    }
                    .buttonStyle(SpringButtonStyle())
                }
                .padding(.horizontal, 24)
                .animation(.spring(response: 0.5), value: currentPage)
                
                Spacer().frame(height: 48)
            }
        }
        .ignoresSafeArea()
        .gesture(
            DragGesture()
                .onEnded { val in
                    if val.translation.width < -60 { nextOrFinish() }
                    else if val.translation.width > 60 { prevPage() }
                }
        )
        .onAppear {
            animateCurrentPage()
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                floatOffset = -12
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                particlesVisible = true
            }
        }
    }
    
    private func nextOrFinish() {
        HapticManager.shared.light()
        if currentPage < pages.count - 1 {
            withAnimation(.spring(response: 0.5)) {
                currentPage += 1
            }
            animateCurrentPage()
        } else {
            hasSeenOnboarding = true
        }
    }
    
    private func prevPage() {
        HapticManager.shared.light()
        withAnimation(.spring(response: 0.5)) {
            currentPage -= 1
        }
        animateCurrentPage()
    }
    
    private func animateCurrentPage() {
        symbolScale[currentPage] = 0.5
        symbolOpacity[currentPage] = 0
        withAnimation(.spring(response: 0.7, dampingFraction: 0.65).delay(0.1)) {
            symbolScale[currentPage] = 1.0
            symbolOpacity[currentPage] = 1.0
        }
    }
}
