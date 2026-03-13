import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var notificationsEnabled = true
    @State private var darkModeEnabled = true
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // User Header
                        HStack(spacing: 16) {
                            Circle()
                                .fill(LinearGradient(colors: [Color.theme.primary, Color.theme.alert], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 80, height: 80)
                                .overlay(
                                    Text("AE")
                                        .font(.title.bold())
                                        .foregroundColor(.white)
                                )
                                .shadow(color: Color.theme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Adam Elmir")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                Text("adam@skydelivery.com")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // Settings Groups
                        
                        // 1. Order History
                        SettingsGroup(title: "Orders") {
                            SettingsRow(icon: "clock.fill", title: "Order History", value: "12 Orders")
                            SettingsRow(icon: "star.fill", title: "Favorites", value: "3 Items")
                        }
                        
                        // 2. Payment & Address
                        SettingsGroup(title: "Account") {
                            SettingsRow(icon: "creditcard.fill", title: "Payment Methods", value: "Apple Pay")
                            SettingsRow(icon: "map.fill", title: "Saved Addresses", value: "Home, Work")
                        }
                        
                        // 3. Preferences
                        SettingsGroup(title: "Preferences") {
                            ToggleRow(icon: "bell.fill", title: "Push Notifications", isOn: $notificationsEnabled)
                            ToggleRow(icon: "moon.fill", title: "Dark Mode", isOn: $darkModeEnabled)
                        }
                        
                        // Logout Button
                        Button(action: {
                            withAnimation(.spring()) {
                                appViewModel.isAuthenticated = false
                            }
                        }) {
                            Text("Log Out")
                                .font(.headline)
                                .foregroundColor(Color.theme.alert)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.05))
                                .glassmorphic(cornerRadius: 16, opacity: 0.05)
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Subcomponents

struct SettingsGroup<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.footnote.weight(.semibold))
                .foregroundColor(.gray)
                .padding(.horizontal, 8)
            
            VStack(spacing: 0) {
                content
            }
            .background(Color.white.opacity(0.05))
            .glassmorphic(cornerRadius: 20, opacity: 0.08, blurRadius: 15)
        }
        .padding(.horizontal)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color.theme.primary)
                .frame(width: 30)
            
            Text(title)
                .font(.body)
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        Divider().background(Color.white.opacity(0.1)).padding(.leading, 60)
    }
}

struct ToggleRow: View {
    let icon: String
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color.theme.primary)
                .frame(width: 30)
            
            Toggle(title, isOn: $isOn)
                .font(.body)
                .foregroundColor(.white)
                .tint(Color.theme.success)
        }
        .padding()
        Divider().background(Color.white.opacity(0.1)).padding(.leading, 60)
    }
}
