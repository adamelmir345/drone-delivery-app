import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    init() {
        // Customize TabBar to fit the modern dark aesthetic
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemMaterialDark)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        ZStack {
            // Background color that sets the tone for the whole app
            Color(hex: "1A1A1A").ignoresSafeArea() // Deep dark background
            Color.theme.background.ignoresSafeArea() // Mocha Mousse overlay
            
            if !appViewModel.isAuthenticated {
                AuthView()
                    .transition(.opacity.combined(with: .scale))
            } else if !appViewModel.hasCompletedOnboarding {
                OnboardingView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                // Main Tab View
                TabView {
                    SkyHubView()
                        .tabItem {
                            Label("Hub", systemImage: "hexagon.fill")
                        }
                    
                    if appViewModel.activeOrder != nil {
                        DroneEyeView()
                            .tabItem {
                                Label("DroneEye", systemImage: "location.north.circle.fill")
                            }
                    }
                    
                    ProfileView()
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle.fill")
                        }
                }
                .accentColor(Color.theme.primary)
                .transition(.opacity)
                
                // Overlays
                if appViewModel.showCheckout {
                    CheckoutFlowView()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(2)
                }
                
                if appViewModel.isAIActive {
                    SkyTalkView()
                        .transition(.opacity.combined(with: .scale))
                        .zIndex(3)
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appViewModel.isAuthenticated)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appViewModel.showCheckout)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appViewModel.isAIActive)
        .animation(.default, value: appViewModel.activeOrder?.id)
    }
}
