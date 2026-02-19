import SwiftUI

struct CreateDecisionView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showSpinView = false
    @State private var completedDecision: Decision?
    @State private var questionFocused = false
    @FocusState private var focusedField: UUID?
    
    var isReady: Bool {
        !vm.questionText.trimmingCharacters(in: .whitespaces).isEmpty &&
        vm.options.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }.count >= 2
    }
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 80, animated: true)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                                .frame(width: 40, height: 40)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("New Decision")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                        Spacer()
                        Color.clear.frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    
                    // Question field
                    GlassCard(borderColor: questionFocused ? .goldAccent.opacity(0.5) : .white.opacity(0.15)) {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Your question", systemImage: "questionmark.bubble.fill")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.goldAccent.opacity(0.8))
                            
                            TextField("What's on your mind?", text: $vm.questionText, axis: .vertical)
                                .font(.system(size: 18, weight: .light, design: .rounded))
                                .foregroundColor(.white)
                                .accentColor(.goldAccent)
                                .lineLimit(3)
                                .onTapGesture { questionFocused = true }
                        }
                    }
                    .padding(.horizontal, 24)
                    .animation(.easeInOut(duration: 0.25), value: questionFocused)
                    
                    // Options
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Options", systemImage: "list.bullet.circle.fill")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Text("\(vm.options.filter { !$0.text.isEmpty }.count)/8")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(.horizontal, 24)
                        
                        ForEach($vm.options) { $opt in
                            OptionRowView(option: $opt, onDelete: {
                                vm.removeOption(at: opt.id)
                            })
                            .padding(.horizontal, 24)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                        }
                        
                        if vm.options.count < 8 {
                            Button(action: vm.addOption) {
                                HStack(spacing: 8) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.goldAccent)
                                    Text("Add option")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(.goldAccent)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.goldAccent.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.goldAccent.opacity(0.25), lineWidth: 1)
                                )
                            }
                            .padding(.horizontal, 24)
                            .buttonStyle(SpringButtonStyle())
                        }
                    }
                    
                    Spacer().frame(height: 20)
                    
                    // Spin button
                    Button {
                        guard isReady else { return }
                        showSpinView = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "sparkles")
                            Text("Let Olympus decide")
                            Image(systemName: "sparkles")
                        }
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(isReady ? Color.cosmicDark : .white.opacity(0.3))
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(
                            isReady ?
                            LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                           startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [Color.white.opacity(0.1), Color.white.opacity(0.1)],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                        .shadow(color: isReady ? .goldAccent.opacity(0.4) : .clear, radius: 14, y: 5)
                    }
                    .disabled(!isReady)
                    .padding(.horizontal, 24)
                    .buttonStyle(SpringButtonStyle())
                    
                    Spacer().frame(height: 60)
                }
            }
        }
        .ignoresSafeArea()
        .fullScreenCover(isPresented: $showSpinView) {
            SpinView()
                .environmentObject(vm)
                .onDisappear { dismiss() }
        }
    }
}

struct OptionRowView: View {
    @Binding var option: DecisionOption
    let onDelete: () -> Void
    @FocusState private var focused: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(focused ? Color.goldAccent : Color.white.opacity(0.2))
                .frame(width: 8, height: 8)
                .animation(.easeInOut(duration: 0.2), value: focused)
            
            TextField("Option...", text: $option.text)
                .font(.system(size: 16, weight: .light, design: .rounded))
                .foregroundColor(.white)
                .accentColor(.goldAccent)
                .focused($focused)
            
            Button(action: onDelete) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.white.opacity(0.3))
                    .font(.system(size: 20))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(focused ? Color.goldAccent.opacity(0.5) : Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .animation(.easeInOut(duration: 0.2), value: focused)
    }
}
