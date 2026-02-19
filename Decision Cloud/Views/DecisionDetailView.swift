import SwiftUI

struct DecisionDetailView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @Environment(\.dismiss) var dismiss
    var decision: Decision
    
    @State private var note = ""
    @State private var showReleaseAnimation = false
    @State private var starFadeOpacity: Double = 1
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 60, animated: true)
            
            if showReleaseAnimation {
                ReleasedStarView(opacity: $starFadeOpacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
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
                            Button {
                                vm.toggleFavorite(decision)
                                HapticManager.shared.light()
                            } label: {
                                Image(systemName: decision.isFavorite ? "star.fill" : "star")
                                    .font(.system(size: 20))
                                    .foregroundColor(.goldAccent)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 20)
                        
                        // Main content
                        GlassCard {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(decision.question)
                                    .font(.system(size: 22, weight: .ultraLight, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Divider().background(Color.white.opacity(0.1))
                                
                                if let result = decision.result {
                                    HStack(spacing: 10) {
                                        Image(systemName: "bolt.fill")
                                            .foregroundColor(.goldAccent)
                                        Text(result)
                                            .font(.system(size: 20, weight: .light, design: .rounded))
                                            .foregroundColor(.goldAccent)
                                    }
                                }
                                
                                Text(decision.date.formatted(date: .complete, time: .shortened))
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Options used
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Options that were on the table")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.5))
                                ForEach(decision.options) { opt in
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(opt.text == decision.result ? Color.goldAccent : Color.white.opacity(0.2))
                                            .frame(width: 6, height: 6)
                                        Text(opt.text)
                                            .font(.system(size: 15, weight: opt.text == decision.result ? .medium : .light, design: .rounded))
                                            .foregroundColor(opt.text == decision.result ? .goldAccent : .white.opacity(0.7))
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Note
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Your note", systemImage: "pencil.line")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.5))
                                TextField("Add a reflection...", text: $note, axis: .vertical)
                                    .font(.system(size: 15, weight: .light, design: .rounded))
                                    .foregroundColor(.white)
                                    .accentColor(.goldAccent)
                                    .lineLimit(5)
                                    .onSubmit { vm.updateNote(for: decision.id, note: note) }
                            }
                        }
                        .padding(.horizontal, 24)
                        .onAppear { note = decision.note }
                        
                        // Release button
                        if !decision.isReleased {
                            Button {
                                withAnimation {
                                    vm.releaseDecision(decision.id)
                                    showReleaseAnimation = true
                                }
                                HapticManager.shared.medium()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                    Text("Release this star")
                                    Image(systemName: "sparkles")
                                }
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.white.opacity(0.06))
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 1))
                            }
                            .padding(.horizontal, 24)
                            .buttonStyle(SpringButtonStyle())
                        }
                        
                        Spacer().frame(height: 80)
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct ReleasedStarView: View {
    @Binding var opacity: Double
    @State private var starScale: CGFloat = 0.5
    @State private var starOffset: CGFloat = 0
    @State private var particlesVisible = false
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 60, animated: true)
            
            VStack(spacing: 16) {
                if particlesVisible {
                    ForEach(0..<20, id: \.self) { i in
                        BurstParticle(index: i)
                    }
                }
                
                Image(systemName: "star.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(colors: [.goldAccent, .white],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .goldAccent.opacity(0.8), radius: 24)
                    .scaleEffect(starScale)
                    .offset(y: starOffset)
                    .opacity(opacity)
                
                Text("Decision released\ninto the stars")
                    .font(.system(size: 20, weight: .ultraLight, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .opacity(opacity)
            }
        }
        .onAppear {
            particlesVisible = true
            withAnimation(.spring(response: 0.6, dampingFraction: 0.65)) { starScale = 1.2 }
            withAnimation(.easeIn(duration: 1.2).delay(0.5)) {
                starOffset = -200
                opacity = 0
            }
        }
    }
}
