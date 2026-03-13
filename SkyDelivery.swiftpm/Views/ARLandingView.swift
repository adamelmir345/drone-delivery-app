import SwiftUI

struct ARLandingView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var gridOpacity = 0.0
    @State private var isTargetPlaced = false
    
    var body: some View {
        ZStack {
            // Simulated Camera Feed (blurred background for mockup)
            Image(systemName: "camera.macro")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .foregroundColor(Color.gray.opacity(0.3))
                .background(Color.black)
                .ignoresSafeArea()
            
            // UI Overlay
            VStack {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Text("Select Safe Landing Zone")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 30) // Balance
                }
                .padding()
                
                Spacer()
                
                if isTargetPlaced {
                    VStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color.theme.success)
                        Text("Target Locked")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.top, 8)
                    }
                    .padding(30)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
                } else {
                    // AR Grid Mockup
                    ZStack {
                        Rectangle()
                            .stroke(Color.theme.primary.opacity(gridOpacity), lineWidth: 4)
                            .frame(width: 200, height: 200)
                        
                        Image(systemName: "viewfinder")
                            .font(.system(size: 80))
                            .foregroundColor(Color.theme.primary.opacity(gridOpacity))
                    }
                    .rotation3DEffect(.degrees(60), axis: (x: 1, y: 0, z: 0))
                    
                    Spacer()
                    
                    Button("Lock Target") {
                        withAnimation(.spring()) {
                            isTargetPlaced = true
                        }
                        
                        // Auto-dismiss after lockdown
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(30)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                gridOpacity = 1.0
            }
        }
    }
}
