import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var filter: HistoryFilter = .all
    @State private var searchText = ""
    @State private var selectedDecision: Decision?
    
    enum HistoryFilter: String, CaseIterable {
        case all = "All"
        case quick = "Quick"
        case custom = "Thoughtful"
        case released = "Released"
    }
    
    var filtered: [Decision] {
        let base: [Decision]
        switch filter {
        case .all:     base = vm.decisions.filter { !$0.isReleased }
        case .quick:   base = vm.decisions.filter { $0.isQuick && !$0.isReleased }
        case .custom:  base = vm.decisions.filter { !$0.isQuick && !$0.isReleased }
        case .released:base = vm.releasedDecisions
        }
        if searchText.isEmpty { return base }
        return base.filter {
            $0.question.localizedCaseInsensitiveContains(searchText) ||
            ($0.result ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 80, animated: false)
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    HStack {
                        Text("History")
                            .font(.system(size: 28, weight: .ultraLight, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Text("\(vm.activeDecisions.count) decisions")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.horizontal, 24)
                    
                    // Search
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white.opacity(0.4))
                        TextField("Search decisions...", text: $searchText)
                            .font(.system(size: 15, design: .rounded))
                            .foregroundColor(.white)
                            .accentColor(.goldAccent)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 24)
                    
                    // Filter pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(HistoryFilter.allCases, id: \.self) { f in
                                Button {
                                    withAnimation(.spring(response: 0.35)) { filter = f }
                                } label: {
                                    Text(f.rawValue)
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(filter == f ? Color.cosmicDark : .white.opacity(0.6))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(
                                            filter == f ?
                                            AnyView(LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                                                   startPoint: .leading, endPoint: .trailing)
                                                .clipShape(Capsule())) :
                                            AnyView(Capsule().fill(Color.white.opacity(0.08)))
                                        )
                                }
                                .buttonStyle(SpringButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.top, 60)
                .padding(.bottom, 16)
                
                if filtered.isEmpty {
                    EmptyStateView(
                        icon: "clock",
                        title: "Fate not yet set",
                        subtitle: "Your decisions will appear here"
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { decision in
                                DecisionCardView(decision: decision)
                                    .onTapGesture { selectedDecision = decision }
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            withAnimation { vm.deleteDecision(decision.id) }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                        
                                        if !decision.isReleased {
                                            Button {
                                                withAnimation { vm.releaseDecision(decision.id) }
                                                HapticManager.shared.medium()
                                            } label: {
                                                Label("Release", systemImage: "sparkles")
                                            }
                                            .tint(.goldAccent)
                                        }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            vm.toggleFavorite(decision)
                                            HapticManager.shared.light()
                                        } label: {
                                            Label("Favorite", systemImage: decision.isFavorite ? "star.slash" : "star")
                                        }
                                        .tint(decision.isFavorite ? .gray : .yellow)
                                    }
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

struct DecisionCardView: View {
    let decision: Decision
    
    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(decision.isReleased ? Color.white.opacity(0.05) : Color.goldAccent.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: decision.isReleased ? "star" : (decision.isQuick ? "bolt.fill" : "sparkles"))
                    .foregroundColor(decision.isReleased ? .white.opacity(0.3) : .goldAccent)
                    .font(.system(size: 18))
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(decision.question)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(decision.isReleased ? .white.opacity(0.4) : .white)
                    .lineLimit(1)
                
                if let result = decision.result {
                    Text("→ \(result)")
                        .font(.system(size: 13, weight: .light, design: .rounded))
                        .foregroundColor(.goldAccent.opacity(0.8))
                        .lineLimit(1)
                }
                
                Text(decision.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(.white.opacity(0.3))
            }
            
            Spacer()
            
            VStack(spacing: 6) {
                if decision.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.goldAccent)
                        .font(.system(size: 12))
                }
                // Confidence
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { i in
                        Circle()
                            .fill(i <= decision.confidenceStars ? Color.goldAccent : Color.white.opacity(0.2))
                            .frame(width: 5, height: 5)
                    }
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            decision.isFavorite ?
                            LinearGradient(colors: [.goldAccent.opacity(0.6), .goldAccent.opacity(0.1)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [Color.white.opacity(0.08), .clear],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
        )
    }
}
