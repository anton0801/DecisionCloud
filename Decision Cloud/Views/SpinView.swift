import SwiftUI

struct SpinView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var phase: SpinPhase = .idle
    @State private var rotation: Double = 0
    @State private var threadProgress: CGFloat = 0
    @State private var resultOpacity: Double = 0
    @State private var resultScale: CGFloat = 0.3
    @State private var burstParticles = false
    @State private var completedDecision: Decision?
    @State private var showConfirmation = false
    
    enum SpinPhase { case idle, spinning, burst, result }
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 200, animated: true)
            
            VStack(spacing: 32) {
                // Question
                Text(vm.questionText)
                    .font(.system(size: 22, weight: .ultraLight, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 60)
                
                Spacer()
                
                // Fate wheel
                ZStack {
                    // Convergence threads
                    if phase == .spinning || phase == .burst {
                        ForEach(0..<vm.options.count, id: \.self) { i in
                            let angle = Double(i) / Double(vm.options.count) * 360.0
                            ThreadView(angle: angle, progress: threadProgress)
                        }
                    }
                    
                    // Burst particles
                    if burstParticles {
                        ForEach(0..<24, id: \.self) { i in
                            BurstParticle(index: i)
                        }
                    }
                    
                    // Spinning disk
                    ZStack {
                        Circle()
                            .fill(
                                AngularGradient(
                                    gradient: Gradient(stops: gradientStops()),
                                    center: .center
                                )
                            )
                            .frame(width: 220, height: 220)
                            .rotationEffect(.degrees(rotation))
                            .opacity(phase == .result ? 0.2 : 1.0)
                        
                        if phase != .result {
                            // Option labels on wheel
                            ForEach(Array(vm.options.prefix(8).enumerated()), id: \.offset) { idx, opt in
                                let angle = Double(idx) / Double(min(vm.options.count, 8)) * 360
                                Text(opt.text.prefix(8) + (opt.text.count > 8 ? "…" : ""))
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))
                                    .offset(y: -75)
                                    .rotationEffect(.degrees(angle + rotation))
                            }
                        }
                        
                        // Center
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.cosmicDark, Color(hex: "1A0B3B")],
                                    center: .center, startRadius: 0, endRadius: 35
                                )
                            )
                            .frame(width: 70, height: 70)
                            .overlay(Circle().stroke(Color.goldAccent.opacity(0.5), lineWidth: 1))
                        
                        Image(systemName: phase == .spinning ? "sparkles" : "bolt.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.goldAccent)
                            .rotationEffect(.degrees(-rotation))
                    }
                    
                    // Result overlay
                    if phase == .result, let decision = completedDecision {
                        VStack(spacing: 12) {
                            Text("Olympus decided")
                                .font(.system(size: 14, weight: .light, design: .rounded))
                                .foregroundColor(.goldAccent.opacity(0.8))
                            
                            Text(decision.result ?? "")
                                .font(.system(size: 32, weight: .ultraLight, design: .rounded))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .opacity(resultOpacity)
                        .scaleEffect(resultScale)
                    }
                }
                .frame(height: 300)
                
                Spacer()
                
                // CTA
                if phase == .result, let decision = completedDecision {
                    VStack(spacing: 12) {
                        Button {
                            showConfirmation = true
                        } label: {
                            Text("Accept the fate")
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(Color.cosmicDark)
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(
                                    LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                                   startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(Capsule())
                                .shadow(color: .goldAccent.opacity(0.4), radius: 12, y: 4)
                        }
                        .buttonStyle(SpringButtonStyle())
                        
                        Button {
                            resetAndSpin()
                        } label: {
                            Text("Spin again")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(SpringButtonStyle())
                    }
                    .padding(.horizontal, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    
                } else if phase == .idle {
                    Button(action: startSpin) {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                            Text("Spin the fate")
                            Image(systemName: "sparkles")
                        }
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.cosmicDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .goldAccent.opacity(0.4), radius: 14, y: 5)
                    }
                    .padding(.horizontal, 24)
                    .buttonStyle(SpringButtonStyle())
                }
                
                Spacer().frame(height: 80)
            }
        }
        .ignoresSafeArea()
        .sheet(isPresented: $showConfirmation) {
            if let d = completedDecision {
                ConfirmationView(decision: d)
                    .environmentObject(vm)
                    .onDisappear { dismiss() }
            }
        }
    }
    
    private func gradientStops() -> [Gradient.Stop] {
        let colors: [Color] = [
            Color(hex: "4C1D95"), Color(hex: "1E3A5F"), Color(hex: "7C3AED"),
            Color(hex: "1D4ED8"), Color(hex: "5B21B6"), Color(hex: "1E3A5F"),
            Color(hex: "4C1D95"), Color(hex: "2D1B69")
        ]
        return colors.enumerated().map { Gradient.Stop(color: $1, location: Double($0) / Double(colors.count)) }
    }
    
    private func startSpin() {
        phase = .spinning
        HapticManager.shared.heavy()
        
        // Fast spin
        withAnimation(.easeIn(duration: 0.5)) { threadProgress = 0.3 }
        withAnimation(.linear(duration: 2.0).delay(0.1)) { rotation = 1440 }
        
        // Thread convergence
        withAnimation(.easeInOut(duration: 1.2).delay(1.0)) { threadProgress = 1.0 }
        
        var d = Decision(question: vm.questionText, options: vm.options)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            phase = .burst
            burstParticles = true
            HapticManager.shared.notification(.success)
            
            let validOptions = vm.options.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
            d.result = validOptions.randomElement()?.text
            completedDecision = d
            vm.saveDecision(d)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.7, dampingFraction: 0.6)) {
                    phase = .result
                    resultOpacity = 1.0
                    resultScale = 1.0
                }
                burstParticles = false
            }
        }
    }
    
    private func resetAndSpin() {
        withAnimation {
            phase = .idle
            rotation = 0
            threadProgress = 0
            resultOpacity = 0
            resultScale = 0.3
            completedDecision = nil
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { startSpin() }
    }
}

struct ThreadView: View {
    let angle: Double
    let progress: CGFloat
    
    var body: some View {
        let length: CGFloat = 130 * (1 - progress) + 20
        Rectangle()
            .fill(
                LinearGradient(colors: [.goldAccent.opacity(0.8 * Double(progress)), .clear],
                               startPoint: .leading, endPoint: .trailing)
            )
            .frame(width: length, height: 1)
            .offset(x: -length / 2)
            .rotationEffect(.degrees(angle))
    }
}

struct BurstParticle: View {
    let index: Int
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 1
    
    var body: some View {
        Circle()
            .fill(index % 2 == 0 ? Color.goldAccent : Color.white)
            .frame(width: CGFloat(2 + index % 4), height: CGFloat(2 + index % 4))
            .offset(offset)
            .opacity(opacity)
            .onAppear {
                let angle = Double(index) / 24.0 * 2.0 * .pi
                let dist: CGFloat = 80 + CGFloat(index % 4) * 25
                withAnimation(.easeOut(duration: 0.8)) {
                    offset = CGSize(width: cos(angle) * dist, height: sin(angle) * dist)
                    opacity = 0
                }
            }
    }
}
