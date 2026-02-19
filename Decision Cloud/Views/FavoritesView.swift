import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var selectedDecision: Decision?
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 80, animated: false)
            
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Favorites")
                            .font(.system(size: 28, weight: .ultraLight, design: .rounded))
                            .foregroundColor(.white)
                        Text("Your most important decisions")
                            .font(.system(size: 13, weight: .light, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    Spacer()
                    Image(systemName: "star.fill")
                        .foregroundColor(.goldAccent)
                        .font(.system(size: 22))
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                if vm.favoriteDecisions.isEmpty {
                    EmptyStateView(
                        icon: "star",
                        title: "No starred decisions",
                        subtitle: "Swipe right on any decision to add it to favorites"
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 14) {
                            ForEach(vm.favoriteDecisions) { d in
                                GoldCard {
                                    HStack(spacing: 14) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(d.question)
                                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                                .foregroundColor(.white)
                                                .lineLimit(2)
                                            
                                            if let result = d.result {
                                                HStack(spacing: 6) {
                                                    Image(systemName: "bolt.fill")
                                                        .font(.system(size: 11))
                                                    Text(result)
                                                        .font(.system(size: 14, weight: .light, design: .rounded))
                                                }
                                                .foregroundColor(.goldAccent)
                                            }
                                            
                                            HStack(spacing: 2) {
                                                ForEach(1...5, id: \.self) { i in
                                                    Image(systemName: i <= d.confidenceStars ? "star.fill" : "star")
                                                        .font(.system(size: 10))
                                                        .foregroundColor(i <= d.confidenceStars ? .goldAccent : .white.opacity(0.2))
                                                }
                                                Spacer()
                                                Text(d.date.formatted(date: .abbreviated, time: .omitted))
                                                    .font(.system(size: 11, design: .rounded))
                                                    .foregroundColor(.white.opacity(0.3))
                                            }
                                        }
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.goldAccent.opacity(0.5))
                                            .font(.system(size: 14))
                                    }
                                }
                                .onTapGesture { selectedDecision = d }
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .ignoresSafeArea()
        .sheet(item: $selectedDecision) { d in
            DecisionDetailView(decision: d)
                .environmentObject(vm)
        }
    }
}
