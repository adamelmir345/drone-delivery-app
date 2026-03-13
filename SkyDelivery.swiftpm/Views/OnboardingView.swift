import SwiftUI
import MapKit

struct OnboardingView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    @State private var currentStep = 0
    @State private var favoriteCategory: Category = .food
    @State private var isDroneFlying = false
    
    var body: some View {
        ZStack {
            Color.theme.background.ignoresSafeArea()
            Color(hex: "0D0D0D").opacity(0.8).ignoresSafeArea() // Darker overlay
            
            if currentStep == 0 {
                preferencesStep
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else if currentStep == 1 {
                tutorialStep
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else {
                mapTransitionStep
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentStep)
    }
    
    // MARK: - Step 1: Preferences
    private var preferencesStep: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("What brings you to\nSkyDelivery?")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("Help us tailor your autonomous experience.")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            VStack(spacing: 16) {
                ForEach(Category.allCases, id: \.self) { category in
                    Button(action: {
                        withAnimation {
                            favoriteCategory = category
                        }
                    }) {
                        HStack(spacing: 20) {
                            Image(systemName: category.icon)
                                .font(.title2)
                                .foregroundColor(favoriteCategory == category ? .black : Color.theme.primary)
                                .frame(width: 30)
                            
                            Text(category.rawValue)
                                .font(.title3.bold())
                                .foregroundColor(favoriteCategory == category ? .black : .white)
                            
                            Spacer()
                            
                            if favoriteCategory == category {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.black)
                            }
                        }
                        .padding()
                        .background(favoriteCategory == category ? Color.theme.primary : Color.white.opacity(0.05))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(favoriteCategory == category ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
                        )
                    }
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            Button("Next Step") {
                withAnimation { currentStep = 1 }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Step 2: Tutorial
    private var tutorialStep: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Abstract illustration
            ZStack {
                Circle().fill(Color.theme.primary.opacity(0.2)).frame(width: 200, height: 200).blur(radius: 40)
                Image(systemName: "shippingbox.and.arrow.backward.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color.theme.primary)
            }
            
            Text("How it Works")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 24) {
                TutorialRow(icon: "1.circle.fill", title: "Order", desc: "Select items from your favorite spots.")
                TutorialRow(icon: "2.circle.fill", title: "Fly", desc: "Our drones take off and fly directly to you, bypassing all traffic.")
                TutorialRow(icon: "3.circle.fill", title: "Drop", desc: "The drone hovers and gently lowers your package via tether.")
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button("See it in action") {
                withAnimation { currentStep = 2 }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Step 3: Map Transition
    @State private var droneReachedTarget = false
    @State private var packageDropped = false
    
    private var mapTransitionStep: some View {
        ZStack {
            // Static Map Background (mocking Casablanca)
            Map(coordinateRegion: .constant(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 33.5731, longitude: -7.5898), span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))))
                .ignoresSafeArea()
                .colorScheme(.dark) // Force dark map
                .disabled(true)
            
            // Dark vignette overlay
            LinearGradient(colors: [.black, .clear, .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .opacity(0.7)
            
            VStack {
                Text("Deploying your Hub...")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .padding(.top, 60)
                
                Spacer()
            }
            
            GeometryReader { geo in
                // The Recipient (Person) standing at the center
                VStack(spacing: 0) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                    // Ground shadow for person
                    Ellipse()
                        .fill(Color.black.opacity(0.6))
                        .frame(width: 30, height: 6)
                        .offset(y: -4)
                }
                .position(x: geo.size.width / 2 + 40, y: geo.size.height / 2 + 80)
                
                // The Package
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color.theme.primary)
                    // If it's dropped, position it near the person, otherwise attach it to the drone
                    .position(
                        x: packageDropped ? geo.size.width / 2 + 30 : (droneReachedTarget ? geo.size.width / 2 : (isDroneFlying ? geo.size.width / 2 : -100)),
                        y: packageDropped ? geo.size.height / 2 + 80 : (droneReachedTarget ? geo.size.height / 2 + 20 : (isDroneFlying ? geo.size.height / 2 - 50 : geo.size.height / 2 + 150))
                    )
                    .opacity(isDroneFlying ? 1 : 0)
                
                // The Animated Drone
                AnimatedDroneLogo()
                    .scaleEffect(1.2)
                    .position(x: droneReachedTarget ? geo.size.width / 2 + 200 : (isDroneFlying ? geo.size.width / 2 : -100),
                              y: droneReachedTarget ? -100 : (isDroneFlying ? geo.size.height / 2 - 50 : geo.size.height / 2 + 150))
                    // Tilt slightly over the journey, level out when hovering
                    .rotationEffect(.degrees(droneReachedTarget ? -20 : (isDroneFlying ? 0 : 15)))
            }
        }
        .onAppear {
            // 1. Drone flies in from left to center
            withAnimation(.easeOut(duration: 1.5)) {
                isDroneFlying = true
            }
            
            // 2. Drone hovers, package drops
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    packageDropped = true
                }
                
                // 3. Drone flies away (up and right) after dropping
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    withAnimation(.easeIn(duration: 1.0)) {
                        droneReachedTarget = true
                    }
                    
                    // 4. End onboarding when sequence finishes
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            appViewModel.hasCompletedOnboarding = true
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Helper Components

struct TutorialRow: View {
    let icon: String
    let title: String
    let desc: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(Color.theme.primary)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                Text(desc)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .frame(maxWidth: .infinity)
            .frame(height: 55)
            .background(Color.theme.primary)
            .foregroundColor(.black)
            .cornerRadius(16)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}
