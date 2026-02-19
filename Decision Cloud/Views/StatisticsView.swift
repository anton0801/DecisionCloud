import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var vm: DecisionViewModel
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 60, animated: false)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    Spacer().frame(height: 20)
                    
                    Text("Your Constellation")
                        .font(.system(size: 26, weight: .ultraLight, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Every choice leaves a star")
                        .font(.system(size: 13, weight: .light, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                    
                    Spacer().frame(height: 8)
                    
                    // Big stats
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        StatCard(
                            icon: "bolt.circle.fill",
                            value: "\(vm.decisions.count)",
                            label: "Decisions made",
                            color: .goldAccent
                        )
                        StatCard(
                            icon: "checkmark.seal.fill",
                            value: "\(vm.totalConfirmed)",
                            label: "Confirmed",
                            color: Color(hex: "10B981")
                        )
                        StatCard(
                            icon: "star.fill",
                            value: "\(vm.favoriteDecisions.count)",
                            label: "Favorites",
                            color: Color(hex: "F59E0B")
                        )
                        StatCard(
                            icon: "sparkles",
                            value: vm.frequentTypes,
                            label: "Your style",
                            color: Color(hex: "C084FC")
                        )
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer().frame(height: 40)
                }
            }
        }
        .ignoresSafeArea()
        .navigationTitle("")
        .navigationBarHidden(true)
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        GlassCard {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(color)
                    .shadow(color: color.opacity(0.4), radius: 8)
                Text(value)
                    .font(.system(size: 30, weight: .ultraLight, design: .rounded))
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
