import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    @State private var cloud1Offset: CGFloat = 0
    @State private var cloud2Offset: CGFloat = 0
    @State private var starOpacity: Double = 0.3
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            ZStack {
                // Floating clouds
                ForEach(0..<3) { i in
                    Ellipse()
                        .fill(Color.white.opacity(0.04))
                        .frame(width: CGFloat(80 + i * 30), height: CGFloat(30 + i * 8))
                        .offset(x: CGFloat(i * 20 - 20), y: CGFloat(i * 10) + (i == 1 ? cloud1Offset : cloud2Offset))
                }
                
                Image(systemName: icon)
                    .font(.system(size: 60, weight: .ultraLight))
                    .foregroundColor(.white.opacity(starOpacity))
                    .offset(y: cloud1Offset)
            }
            .frame(height: 140)
            .onAppear {
                withAnimation(.easeInOut(duration: 3.5).repeatForever(autoreverses: true)) {
                    cloud1Offset = -12
                    starOpacity = 0.6
                }
                withAnimation(.easeInOut(duration: 4.2).repeatForever(autoreverses: true).delay(0.6)) {
                    cloud2Offset = -8
                }
            }
            
            Text(title)
                .font(.system(size: 20, weight: .ultraLight, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
            
            Text(subtitle)
                .font(.system(size: 14, weight: .light, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)
            
            Spacer()
        }
    }
}
