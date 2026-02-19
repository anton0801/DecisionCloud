import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var showStats = false
    @State private var showClearConfirm = false
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 60, animated: false)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    Spacer().frame(height: 60)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Settings of Olympus")
                                .font(.system(size: 24, weight: .ultraLight, design: .rounded))
                                .foregroundColor(.white)
                            Text("Zeus customization")
                                .font(.system(size: 13, weight: .light, design: .rounded))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        Spacer()
                        Image(systemName: "gearshape.2.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.goldAccent)
                    }
                    .padding(.horizontal, 24)
                    
                    // Stats shortcut
                    Button { showStats = true } label: {
                        GlassCard {
                            HStack {
                                Image(systemName: "chart.dots.scatter")
                                    .foregroundColor(.goldAccent)
                                    .font(.system(size: 20))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Your Constellation")
                                        .font(.system(size: 15, weight: .medium, design: .rounded))
                                        .foregroundColor(.white)
                                    Text("Statistics & insights")
                                        .font(.system(size: 12, design: .rounded))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.white.opacity(0.3))
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .buttonStyle(SpringButtonStyle())
                    
                    // Selection mode
                    SettingsSection(title: "Selection Mode", icon: "dice") {
                        Picker("Mode", selection: $vm.settings.selectionMode) {
                            Text("Random").tag(AppSettings.SelectionMode.random)
                            Text("Balanced").tag(AppSettings.SelectionMode.balanced)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: vm.settings.selectionMode) { _ in vm.saveSettings() }
                    }
                    
                    // Options
                    SettingsSection(title: "Behavior", icon: "slider.horizontal.3") {
                        VStack(spacing: 0) {
                            Toggle(isOn: $vm.settings.allowRepeat) {
                                SettingsRowLabel(icon: "arrow.clockwise", label: "Repeat fallen variants")
                            }
                            .tint(.goldAccent)
                            .onChange(of: vm.settings.allowRepeat) { _ in vm.saveSettings() }
                            
                            Divider().background(Color.white.opacity(0.1)).padding(.vertical, 8)
                            
                            Toggle(isOn: $vm.settings.confirmBeforeFix) {
                                SettingsRowLabel(icon: "checkmark.circle", label: "Confirm before saving")
                            }
                            .tint(.goldAccent)
                            .onChange(of: vm.settings.confirmBeforeFix) { _ in vm.saveSettings() }
                        }
                    }
                    
                    // Notifications
                    SettingsSection(title: "Zeus Reminds", icon: "bell") {
                        Picker("Frequency", selection: $vm.settings.notificationFrequency) {
                            Text("Rarely").tag(AppSettings.NotificationFrequency.rare)
                            Text("Standard").tag(AppSettings.NotificationFrequency.standard)
                            Text("Off").tag(AppSettings.NotificationFrequency.off)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: vm.settings.notificationFrequency) { _ in vm.saveSettings() }
                    }
                    
                    // History
                    SettingsSection(title: "Fate Archive", icon: "archivebox") {
                        VStack(spacing: 12) {
                            Picker("Retention", selection: $vm.settings.historyRetention) {
                                Text("Keep forever").tag(AppSettings.HistoryRetention.forever)
                                Text("Clear monthly").tag(AppSettings.HistoryRetention.monthly)
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: vm.settings.historyRetention) { _ in vm.saveSettings() }
                            
                            Button {
                                showClearConfirm = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "trash.fill")
                                    Text("Clear fate")
                                }
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.red.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(Color.red.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.red.opacity(0.2)))
                            }
                            .buttonStyle(SpringButtonStyle())
                        }
                    }
                    
                    // App info
                    VStack(spacing: 4) {
                        Text("Decision Cloud")
                            .font(.system(size: 14, weight: .light, design: .rounded))
                            .foregroundColor(.white.opacity(0.3))
                        Text("Powered by Olympus • v1.0")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.white.opacity(0.2))
                    }
                    .padding(.top, 8)
                    
                    Spacer().frame(height: 100)
                }
            }
        }
        .ignoresSafeArea()
        .sheet(isPresented: $showStats) {
            StatisticsView().environmentObject(vm)
        }
        .alert("Clear all decisions?", isPresented: $showClearConfirm) {
            Button("Clear", role: .destructive) { vm.clearAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your fate history.")
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
                .padding(.horizontal, 24)
            
            GlassCard {
                content
            }
            .padding(.horizontal, 24)
        }
    }
}

struct SettingsRowLabel: View {
    let icon: String
    let label: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(.goldAccent.opacity(0.7))
                .font(.system(size: 16))
            Text(label)
                .font(.system(size: 15, weight: .light, design: .rounded))
                .foregroundColor(.white)
        }
    }
}
