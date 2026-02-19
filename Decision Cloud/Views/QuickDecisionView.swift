import SwiftUI

struct QuickDecisionView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedPreset = 0
    @State private var result: String?
    @State private var resultScale: CGFloat = 0.5
    @State private var resultOpacity: Double = 0
    @State private var boltRotation: Double = 0
    
    let presets: [(label: String, options: [String])] = [
        ("Yes / No",         ["Yes", "No"]),
        ("Left / Right",     ["Left", "Right"]),
        ("Now / Later",      ["Now", "Later"]),
        ("Go / Stay",        ["Go", "Stay"]),
        ("Ask / Stay quiet", ["Ask", "Stay quiet"])
    ]
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 80, animated: true)
            
            VStack(spacing: 0) {
                // Handle
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 40, height: 4)
                    .padding(.top, 12)
                
                Text("Quick Choice")
                    .font(.system(size: 24, weight: .ultraLight, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                Spacer()
                
                // Presets
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(0..<presets.count, id: \.self) { i in
                            Button {
                                selectedPreset = i
                                result = nil
                                resultOpacity = 0
                            } label: {
                                Text(presets[i].label)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(selectedPreset == i ? Color.cosmicDark : .white.opacity(0.7))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 9)
                                    .background(
                                        selectedPreset == i ?
                                        AnyView(
                                            LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                                           startPoint: .leading, endPoint: .trailing)
                                                .clipShape(Capsule())
                                        ) :
                                        AnyView(
                                            Capsule()
                                                .fill(Color.white.opacity(0.1))
                                                .overlay(Capsule().stroke(Color.white.opacity(0.15)))
                                        )
                                    )
                            }
                            .buttonStyle(SpringButtonStyle())
                        }
                    }
                    .padding(.horizontal, 24)
                }
                
                Spacer()
                
                // Big result area
                ZStack {
                    if let res = result {
                        VStack(spacing: 8) {
                            Text(res)
                                .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                                .foregroundColor(.white)
                                .shadow(color: .goldAccent.opacity(0.5), radius: 20)
                            Text("Olympus decided")
                                .font(.system(size: 14, weight: .light, design: .rounded))
                                .foregroundColor(.goldAccent.opacity(0.7))
                        }
                        .scaleEffect(resultScale)
                        .opacity(resultOpacity)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "bolt.circle")
                                .font(.system(size: 64, weight: .ultraLight))
                                .foregroundColor(.goldAccent.opacity(0.5))
                                .rotationEffect(.degrees(boltRotation))
                            Text("Tap to decide")
                                .font(.system(size: 16, weight: .light, design: .rounded))
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
                }
                .frame(height: 200)
                .onAppear {
                    withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                        boltRotation = 360
                    }
                }
                
                Spacer()
                
                // Make choice button
                Button {
                    triggerQuickChoice()
                } label: {
                    Text("Make the choice")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.cosmicDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 64)
                        .background(
                            LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                        .shadow(color: .goldAccent.opacity(0.5), radius: 16, y: 6)
                }
                .padding(.horizontal, 24)
                .buttonStyle(SpringButtonStyle())
                
                Spacer().frame(height: 48)
            }
        }
        .ignoresSafeArea()
    }
    
    private func triggerQuickChoice() {
        let opts = presets[selectedPreset].options
        HapticManager.shared.heavy()
        result = nil
        resultScale = 0.3
        resultOpacity = 0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            let d = vm.quickDecision(options: opts)
            result = d.result
            withAnimation(.spring(response: 0.6, dampingFraction: 0.55)) {
                resultScale = 1.0
                resultOpacity = 1.0
            }
        }
    }
}
