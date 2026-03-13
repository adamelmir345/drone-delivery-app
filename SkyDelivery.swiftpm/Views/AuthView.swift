import SwiftUI

struct AuthView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    @State private var email = ""
    @State private var password = ""
    @State private var isLogin = true
    @State private var isLoading = false
    
    // Animate background a bit
    @State private var offset1 = CGSize(width: 50, height: -50)
    @State private var offset2 = CGSize(width: -80, height: 120)
    
    var body: some View {
        ZStack {
            // Animated Abstract Background
            Color(hex: "0D0D0D").ignoresSafeArea() // Pitch dark background
            
            Circle()
                .fill(Color.theme.primary.opacity(0.3))
                .frame(width: 300, height: 300)
                .offset(offset1)
                .blur(radius: 60)
            
            Circle()
                .fill(Color.theme.alert.opacity(0.2))
                .frame(width: 250, height: 250)
                .offset(offset2)
                .blur(radius: 80)
            
            // Content
            VStack {
                Spacer()
                
                // Logo or Title Area
                VStack(spacing: 8) {
                    AnimatedDroneLogo()
                    
                    Text("SkyDelivery")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("The future of autonomous delivery.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 40)
                
                // Auth Form Glassmorphic Card
                VStack(spacing: 20) {
                    Picker("Mode", selection: $isLogin) {
                        Text("Log In").tag(true)
                        Text("Sign Up").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 10)
                    .colorScheme(.dark) // force dark appearance for accurate unselected color
                    
                    VStack(spacing: 15) {
                        CustomTextField(icon: "envelope.fill", placeholder: "Email", text: $email)
                        
                        CustomSecureField(icon: "lock.fill", placeholder: "Password", text: $password)
                        
                        if !isLogin {
                            CustomSecureField(icon: "lock.rotation", placeholder: "Confirm Password", text: .constant(""))
                        }
                    }
                    
                    // Action Button
                    Button(action: {
                        login()
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .black))
                            } else {
                                Text(isLogin ? "Log In" : "Create Account")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            LinearGradient(
                                colors: [Color.theme.primary, Color.theme.primary.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.black)
                        .cornerRadius(16)
                        .shadow(color: Color.theme.primary.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
                    .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)
                    .padding(.top, 10)
                    
                    Text("OR")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.vertical, 5)
                    
                    // Social Sign In
                    Button(action: {
                        login()
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "applelogo")
                                .font(.title3)
                            Text("Continue with Apple")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(16)
                    }
                }
                .padding(24)
                .background(Color.white.opacity(0.05))
                .glassmorphic(cornerRadius: 30, opacity: 0.1, blurRadius: 25)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                offset1 = CGSize(width: -60, height: 80)
                offset2 = CGSize(width: 50, height: -150)
            }
        }
    }
    
    private func login() {
        isLoading = true
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isLoading = false
                appViewModel.isAuthenticated = true
            }
        }
    }
}

struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 20)
            TextField("", text: $text)
                .placeholder(when: text.isEmpty) {
                    Text(placeholder).foregroundColor(.gray.opacity(0.7))
                }
                .foregroundColor(.white)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

struct CustomSecureField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 20)
            SecureField("", text: $text)
                .placeholder(when: text.isEmpty) {
                    Text(placeholder).foregroundColor(.gray.opacity(0.7))
                }
                .foregroundColor(.white)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

// Extension to help with setting placeholders in dark mode properly
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {

        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Drone Animations
struct AnimatedDroneLogo: View {
    @State private var isFloating = false
    @State private var propellersSpinning = false
    
    var body: some View {
        ZStack {
            // Shadow
            Ellipse()
                .fill(Color.black.opacity(0.6))
                .frame(width: 90, height: 12)
                .scaleEffect(isFloating ? 0.8 : 1.1)
                .opacity(isFloating ? 0.3 : 0.6)
                .offset(y: 70)
            
            // Drone Structure
            VStack(spacing: 0) {
                // Propellers & Arms
                HStack(spacing: 40) {
                    PropellerView(isSpinning: $propellersSpinning)
                    PropellerView(isSpinning: $propellersSpinning)
                }
                .offset(y: 8)
                .zIndex(1)
                
                // Body
                ZStack {
                    Capsule()
                        .fill(LinearGradient(colors: [Color.theme.primary, Color.theme.primary.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 70, height: 30)
                        .shadow(color: Color.theme.primary.opacity(0.4), radius: 10, x: 0, y: 5)
                    
                    // Camera/Eye
                    Circle()
                        .fill(Color.theme.alert)
                        .frame(width: 10, height: 10)
                        .offset(x: 20)
                        .shadow(color: Color.theme.alert, radius: 4, x: 0, y: 0)
                }
                
                // Landing Gear
                HStack(spacing: 20) {
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addLine(to: CGPoint(x: -8, y: 15))
                    }
                    .stroke(Color.gray, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 10, height: 15)
                    
                    Path { path in
                        path.move(to: CGPoint(x: 10, y: 0))
                        path.addLine(to: CGPoint(x: 18, y: 15))
                    }
                    .stroke(Color.gray, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 10, height: 15)
                }
            }
            .offset(y: isFloating ? -12 : 5)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                isFloating.toggle()
            }
            withAnimation(.linear(duration: 0.1).repeatForever(autoreverses: false)) {
                propellersSpinning.toggle()
            }
        }
        .padding(.bottom, 20)
    }
}

struct PropellerView: View {
    @Binding var isSpinning: Bool
    
    var body: some View {
        ZStack {
            Capsule()
                .fill(Color.gray.opacity(0.8))
                .frame(width: 34, height: 5)
            Circle()
                .fill(Color.white)
                .frame(width: 6, height: 6)
        }
        .rotation3DEffect(.degrees(isSpinning ? 360 : 0), axis: (x: 0, y: 1, z: 0))
    }
}
