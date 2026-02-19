import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            
        }
    }
}

#Preview {
    ContentView()
}

struct RootView: View {
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = false
    @StateObject var vm = DecisionViewModel()
    
    var body: some View {
        if !hasSeenOnboarding {
            OnboardingView()
        } else {
            MainTabView()
                .environmentObject(vm)
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                HistoryView()
                    .tag(1)
                TemplatesView()
                    .tag(2)
                FavoritesView()
                    .tag(3)
                SettingsView()
                    .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            CosmicTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
        .environmentObject(vm)
        .preferredColorScheme(.dark)
    }
}

struct CosmicTabBar: View {
    @Binding var selectedTab: Int
    
    private let tabs: [(icon: String, label: String)] = [
        ("bolt.circle.fill", "Olympus"),
        ("clock.fill", "History"),
        ("square.grid.2x2.fill", "Templates"),
        ("star.fill", "Favorites"),
        ("gearshape.fill", "Settings")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button {
                    HapticManager.shared.light()
                    withAnimation(.spring(response: 0.4)) { selectedTab = i }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[i].icon)
                            .font(.system(size: 22))
                            .foregroundColor(selectedTab == i ? .goldAccent : .white.opacity(0.4))
                            .scaleEffect(selectedTab == i ? 1.15 : 1.0)
                            .animation(.spring(response: 0.35), value: selectedTab)
                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(selectedTab == i ? .goldAccent : .white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 20)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(
                            LinearGradient(colors: [.goldAccent.opacity(0.3), .clear],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(height: 1)
                }
        )
    }
}
