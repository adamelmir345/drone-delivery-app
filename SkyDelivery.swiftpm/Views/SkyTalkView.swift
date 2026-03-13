import SwiftUI

struct SkyTalkView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    @State private var phase: CGFloat = 0
    @State private var amplitude: CGFloat = 10
    
    var body: some View {
        ZStack {
            // Blurred background
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        appViewModel.isAIActive = false
                    }
                }
            
            VStack(spacing: 40) {
                Spacer()
                
                Text("How can I help you today?")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .accessibilityLabel("AI Voice Assistant: How can I help you today?")
                
                // Neon Gradient Sine Wave Animation
                SineWave(phase: phase, amplitude: amplitude)
                    .stroke(
                        LinearGradient(
                            colors: [Color.theme.primary, Color.theme.alert, Color.theme.success],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(height: 120)
                    .padding(.horizontal, 40)
                    .shadow(color: Color.theme.alert.opacity(0.6), radius: 15, x: 0, y: 0)
                    .shadow(color: Color.theme.primary.opacity(0.6), radius: 25, x: 0, y: 0)
                
                Text("Listening...")
                    .font(.headline)
                    .foregroundColor(Color.theme.primary)
                    .opacity(0.8)
                    .accessibilityAddTraits(.updatesFrequently)
                
                Spacer()
                
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        appViewModel.isAIActive = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.bottom, 60)
                .accessibilityLabel("Close AI Assistant")
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                amplitude = 45
            }
        }
    }
}

// Custom Shape for the Sine Wave
struct SineWave: Shape {
    var phase: CGFloat
    var amplitude: CGFloat
    
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(phase, amplitude) }
        set {
            phase = newValue.first
            amplitude = newValue.second
        }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midHeight = height / 2
        
        let wavelength = width / 1.5
        
        path.move(to: CGPoint(x: 0, y: midHeight))
        
        for x in stride(from: 0, to: width, by: 1) {
            let relativeX = x / wavelength
            let y = midHeight + sin((relativeX * .pi * 2) + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
    }
}
