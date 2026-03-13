import SwiftUI

struct SkyHubView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.theme.background.ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Custom Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Welcome back, Adam")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                // Accessibility
                                .accessibilityLabel("Welcome back, User")
                            Text("SkyHub")
                                .font(.system(size: 34, weight: .heavy, design: .rounded))
                                .foregroundColor(Color.theme.primary)
                                .accessibilityAddTraits(.isHeader)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                appViewModel.isAIActive = true
                            }
                        }) {
                            Image(systemName: "waveform.circle.fill")
                                .font(.system(size: 36))
                                .foregroundColor(Color.theme.alert)
                        }
                        .accessibilityLabel("Open SkyTalk Voice Assistant")
                    }
                    .padding(.horizontal)
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("Search restaurants or stores...", text: $appViewModel.searchText)
                            .foregroundColor(Color.theme.text)
                    }
                    .padding(14)
                    .background(Color.theme.glassBackground)
                    .glassmorphic(cornerRadius: 16, opacity: 0.1, blurRadius: 15)
                    .padding(.horizontal)
                    
                    // Categories Scroll
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Category.allCases) { category in
                                CategoryPill(category: category, isSelected: appViewModel.selectedCategory == category)
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            appViewModel.selectedCategory = category
                                            appViewModel.searchText = "" // Reset search on category change
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Sort Options
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(SortOption.allCases) { option in
                                SortPill(title: option.rawValue, isSelected: appViewModel.activeSortOption == option)
                                    .onTapGesture {
                                        withAnimation {
                                            appViewModel.activeSortOption = option
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Main Grid (Restaurants)
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 16)], spacing: 20) {
                            ForEach(appViewModel.filteredRestaurants) { restaurant in
                                NavigationLink(destination: RestaurantDetailView(restaurant: restaurant)) {
                                    RestaurantCard(restaurant: restaurant)
                                }
                                .buttonStyle(MicroAnimationButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 120)
                    }
                }
                .padding(.top)
                
                // Floating Cart Button
                if !appViewModel.cartItems.isEmpty {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: {
                                appViewModel.initiateCheckout()
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "cart.fill")
                                    Text("\(appViewModel.cartItemCount) Items")
                                        .fontWeight(.bold)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .background(Color.theme.primary)
                                .foregroundColor(.black)
                                .clipShape(Capsule())
                                .shadow(color: Color.theme.primary.opacity(0.4), radius: 10, x: 0, y: 5)
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 90)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Components

struct CategoryPill: View {
    let category: Category
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: category.icon)
            Text(category.rawValue)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            ZStack {
                if isSelected {
                    Color.theme.primary
                } else {
                    Color.theme.glassBackground
                }
            }
        )
        .foregroundColor(isSelected ? .black : Color.theme.text)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isSelected ? .clear : Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

struct SortPill: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.caption.bold())
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.theme.text.opacity(0.15) : Color.clear)
            .foregroundColor(isSelected ? Color.theme.text : .gray)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : .gray.opacity(0.3), lineWidth: 1)
            )
    }
}

struct RestaurantCard: View {
    let restaurant: Restaurant
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                AsyncImage(url: URL(string: restaurant.imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle().fill(Color.gray.opacity(0.2)).overlay(ProgressView())
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: .fill)
                    case .failure:
                        Rectangle().fill(Color.gray.opacity(0.2)).overlay(Image(systemName: "photo").foregroundColor(.gray))
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(height: 160)
                .clipped()
                
                if restaurant.isPromo {
                    Text("PROMO")
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.theme.alert)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                        .padding(12)
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(restaurant.name)
                        .font(.title3.bold())
                        .foregroundColor(Color.theme.text)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", restaurant.rating))
                            .fontWeight(.bold)
                            .foregroundColor(Color.theme.text)
                    }
                    .font(.subheadline)
                }
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                        Text("\(restaurant.deliveryEta) min")
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "paperplane.fill")
                        Text("$2.50 Drone Fee")
                    }
                }
                .font(.caption)
                .foregroundColor(.gray)
            }
            .padding(16)
            .background(Color.theme.glassBackground)
        }
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

// 120ms ease-out micro-animation via ButtonStyle
struct MicroAnimationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
