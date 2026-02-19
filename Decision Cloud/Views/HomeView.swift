import SwiftUI

struct HomeView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var showCreateDecision = false
    @State private var showQuickDecision = false
    @State private var orbitRotation: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var showShakeHint = false
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 150, animated: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Decision Cloud")
                            .font(.system(size: 28, weight: .ultraLight, design: .rounded))
                            .foregroundColor(.white)
                        Text("Olympus awaits your question")
                            .font(.system(size: 13, weight: .light, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                    // Stats pill
                    HStack(spacing: 6) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 12))
                        Text("\(vm.activeDecisions.count)")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(.goldAccent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.goldAccent.opacity(0.12))
                    .clipShape(Capsule())
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                Spacer()
                
                // Fate disk
                ZStack {
                    // Outer orbit rings
                    ForEach(0..<3) { i in
                        Ellipse()
                            .stroke(Color.goldAccent.opacity(0.08 + Double(i) * 0.04), lineWidth: 1)
                            .frame(
                                width: CGFloat(220 + i * 50),
                                height: CGFloat(220 + i * 50) * 0.35
                            )
                            .rotationEffect(.degrees(orbitRotation * Double(i + 1) * 0.4))
                    }
                    
                    // Orbiting stars
                    ForEach(0..<8, id: \.self) { i in
                        Circle()
                            .fill(Color.goldAccent.opacity(0.7))
                            .frame(width: CGFloat(3 + i % 3), height: CGFloat(3 + i % 3))
                            .offset(y: -90 - CGFloat(i % 3) * 18)
                            .rotationEffect(.degrees(orbitRotation + Double(i) * 45))
                    }
                    
                    // Main disk
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color(hex: "2D1B69"),
                                        Color(hex: "1A2151"),
                                        Color(hex: "0B0E2E")
                                    ],
                                    center: .center,
                                    startRadius: 10,
                                    endRadius: 85
                                )
                            )
                            .frame(width: 170, height: 170)
                            .overlay(
                                Circle()
                                    .stroke(
                                        LinearGradient(colors: [.goldAccent.opacity(0.8), .clear, .goldAccent.opacity(0.4)],
                                                       startPoint: .top, endPoint: .bottom),
                                        lineWidth: 2
                                    )
                            )
                            .shadow(color: .goldAccent.opacity(0.25), radius: 20)
                            .scaleEffect(pulseScale)
                        
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 52, weight: .ultraLight))
                            .foregroundStyle(
                                LinearGradient(colors: [.goldAccent, .white, .goldAccent],
                                               startPoint: .top, endPoint: .bottom)
                            )
                            .shadow(color: .goldAccent.opacity(0.6), radius: 12)
                    }
                    .onTapGesture { showCreateDecision = true }
                }
                .frame(height: 280)
                
                // Shake hint
                if showShakeHint {
                    Text("Shake for quick choice")
                        .font(.system(size: 12, weight: .light, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                        .transition(.opacity)
                }
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 14) {
                    Button {
                        HapticManager.shared.medium()
                        showCreateDecision = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "plus.circle.fill")
                            Text("Set a choice")
                        }
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(Color.cosmicDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .goldAccent.opacity(0.35), radius: 12, y: 5)
                    }
                    .buttonStyle(SpringButtonStyle())
                    
                    Button {
                        HapticManager.shared.light()
                        showQuickDecision = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "bolt.fill")
                            Text("Quick choice")
                        }
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                    }
                    .buttonStyle(SpringButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 100)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 12).repeatForever(autoreverses: false)) {
                orbitRotation = 360
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                pulseScale = 1.06
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation { showShakeHint = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation { showShakeHint = false }
                }
            }
        }
        .sheet(isPresented: $showCreateDecision) {
            CreateDecisionView()
                .environmentObject(vm)
        }
        .sheet(isPresented: $showQuickDecision) {
            QuickDecisionView()
                .environmentObject(vm)
        }
        .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
            showQuickDecision = true
        }
    }
}
