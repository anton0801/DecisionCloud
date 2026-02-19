import SwiftUI

struct TemplatesView: View {
    @EnvironmentObject var vm: DecisionViewModel
    @State private var showCreate = false
    @State private var selectedTemplate: DecisionTemplate?
    
    let templates: [DecisionTemplate] = [
        DecisionTemplate(title: "Go or Stay", icon: "arrow.left.arrow.right", options: ["Go", "Stay"]),
        DecisionTemplate(title: "Buy or Wait", icon: "cart", options: ["Buy now", "Wait"]),
        DecisionTemplate(title: "Ask or Stay quiet", icon: "bubble.left.and.bubble.right", options: ["Ask", "Stay quiet"]),
        DecisionTemplate(title: "Accept or Decline", icon: "hand.thumbsup.hand.thumbsdown", options: ["Accept", "Decline"]),
        DecisionTemplate(title: "Start now or Tomorrow", icon: "calendar", options: ["Start now", "Tomorrow"]),
        DecisionTemplate(title: "Tell or Keep secret", icon: "eye.slash", options: ["Tell", "Keep it"]),
        DecisionTemplate(title: "Call or Text", icon: "phone.and.waveform", options: ["Call", "Text"]),
        DecisionTemplate(title: "Stay in or Go out", icon: "house.and.flag", options: ["Stay in", "Go out"]),
    ]
    
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ZStack {
            CosmicBackgroundView(starCount: 80, animated: false)
            
            VStack(spacing: 0) {
                HStack {
                    Text("Templates")
                        .font(.system(size: 28, weight: .ultraLight, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 8)
                
                Text("Tap a template to decide instantly")
                    .font(.system(size: 13, weight: .light, design: .rounded))
                    .foregroundColor(.white.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(templates) { tmpl in
                            TemplateCardView(template: tmpl)
                                .onTapGesture {
                                    selectedTemplate = tmpl
                                    vm.questionText = tmpl.title
                                    vm.options = tmpl.options.map { DecisionOption(text: $0) }
                                    showCreate = true
                                    HapticManager.shared.medium()
                                }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 100)
                }
            }
        }
        .ignoresSafeArea()
        .sheet(isPresented: $showCreate) {
            SpinView()
                .environmentObject(vm)
                .onDisappear { vm.resetBuilder() }
        }
    }
}

struct TemplateCardView: View {
    let template: DecisionTemplate
    @State private var pressed = false
    
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "2D1B69"), Color(hex: "1A2151")],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                    .overlay(Circle().stroke(Color.goldAccent.opacity(0.3), lineWidth: 1))
                Image(systemName: template.icon)
                    .font(.system(size: 22))
                    .foregroundColor(.goldAccent)
            }
            
            Text(template.title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            HStack(spacing: 4) {
                ForEach(template.options.prefix(2), id: \.self) { opt in
                    Text(opt)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.08))
                        .clipShape(Capsule())
                }
            }
            
            Text("Use")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Color.cosmicDark)
                .padding(.horizontal, 20)
                .padding(.vertical, 7)
                .background(LinearGradient(colors: [.goldAccent, Color(hex: "FFA500")],
                                           startPoint: .leading, endPoint: .trailing))
                .clipShape(Capsule())
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
        )
        .scaleEffect(pressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.3), value: pressed)
    }
}
