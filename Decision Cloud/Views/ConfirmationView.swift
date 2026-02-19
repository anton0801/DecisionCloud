import SwiftUI

struct ConfirmationView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @Environment(\.dismiss) var dismiss
    var decision: Decision
    
    @State private var note = ""
    @State private var stars = 3
    @State private var accepted = false
    @State private var shimmer = false
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 60, animated: true)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    Spacer().frame(height: 20)
                    
                    // Zeus badge
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.goldAccent.opacity(0.3), .clear],
                                    center: .center, startRadius: 0, endRadius: 60
                                )
                            )
                            .frame(width: 120, height: 120)
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(
                                LinearGradient(colors: [.goldAccent, .white],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .shadow(color: .goldAccent.opacity(0.5), radius: 12)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Olympus has spoken")
                            .font(.system(size: 13, weight: .light, design: .rounded))
                            .foregroundColor(.goldAccent.opacity(0.8))
                        
                        Text(decision.result ?? "")
                            .font(.system(size: 30, weight: .ultraLight, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    
                    // Confidence rating
                    GlassCard {
                        VStack(spacing: 10) {
                            Text("Confidence in fate")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                            ConfidenceStarsView(stars: $stars)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Note
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Add a note", systemImage: "pencil.line")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                            TextField("What do you feel about this decision?", text: $note, axis: .vertical)
                                .font(.system(size: 15, weight: .light, design: .rounded))
                                .foregroundColor(.white)
                                .accentColor(.goldAccent)
                                .lineLimit(4)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    VStack(spacing: 12) {
                        Button {
                            HapticManager.shared.notification(.success)
                            var updated = decision
                            updated.confidenceStars = stars
                            updated.note = note
                            vm.saveDecision(updated)
                            accepted = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { dismiss() }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                Text(accepted ? "Accepted!" : "Accept decision")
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
                            .shadow(color: .goldAccent.opacity(0.4), radius: 12, y: 4)
                        }
                        .buttonStyle(SpringButtonStyle())
                        
                        Button { dismiss() } label: {
                            Text("Spin again")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 60)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear { vm.resetBuilder() }
    }
}
