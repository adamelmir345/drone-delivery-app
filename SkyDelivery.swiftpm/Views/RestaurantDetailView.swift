import SwiftUI

struct RestaurantDetailView: View {
    let restaurant: Restaurant
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedItem: DeliveryItem?
    @State private var showCustomization = false
    
    var body: some View {
        ZStack {
            Color.theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    
                    // Header Image
                    ZStack(alignment: .topLeading) {
                        AsyncImage(url: URL(string: restaurant.imageUrl)) { phase in
                            if let image = phase.image {
                                image.resizable().aspectRatio(contentMode: .fill)
                            } else {
                                Color.gray.opacity(0.3)
                            }
                        }
                        .frame(height: 250)
                        .clipped()
                        
                        // Back Button (Custom to avoid default blue)
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.title3.bold())
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                        .padding(.top, 50)
                        .padding(.leading, 16)
                    }
                    
                    // Restaurant Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text(restaurant.name)
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.theme.primary)
                        
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill").foregroundColor(.yellow)
                                Text(String(format: "%.1f", restaurant.rating)).fontWeight(.bold).foregroundColor(.white)
                            }
                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill").foregroundColor(.gray)
                                Text("\(restaurant.deliveryEta) min").foregroundColor(.gray)
                            }
                            if restaurant.isPromo {
                                Text("PROMO")
                                    .font(.caption.bold())
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Color.theme.alert).cornerRadius(6)
                            }
                        }
                    }
                    .padding(20)
                    
                    Divider().background(Color.white.opacity(0.2)).padding(.horizontal)
                    
                    // Menu Sections
                    ForEach(appViewModel.getSubcategories(for: restaurant.id), id: \.self) { subCategory in
                        let items = appViewModel.getMenuItems(for: restaurant.id).filter { $0.subCategory == subCategory }
                        
                        // Only show section if it has items
                        if !items.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text(subCategory)
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.top, 20)
                                
                                ForEach(items) { item in
                                    MenuItemRow(item: item)
                                        .onTapGesture {
                                            selectedItem = item
                                            showCustomization = true
                                        }
                                        .buttonStyle(MicroAnimationButtonStyle())
                                }
                            }
                        }
                    }
                    
                    Spacer().frame(height: 100) // Padding for cart
                }
            }
            .edgesIgnoringSafeArea(.top)
        }
        .navigationBarHidden(true)
        .sheet(item: $selectedItem) { item in
            ItemCustomizationView(item: item)
                .environmentObject(appViewModel)
                .presentationDetents([.fraction(0.85), .large])
                .presentationDragIndicator(.visible)
        }
    }
}

struct MenuItemRow: View {
    let item: DeliveryItem
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline)
                    .foregroundColor(Color.theme.text)
                
                Text(item.description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                Text(String(format: "$%.2f", item.basePrice))
                    .font(.subheadline.bold())
                    .foregroundColor(Color.theme.success)
            }
            
            Spacer()
            
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: URL(string: item.imageUrl)) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Color.gray.opacity(0.2)
                    }
                }
                .frame(width: 80, height: 80)
                .cornerRadius(12)
                
                // AR Preview Button
                Button(action: {
                    // Action for AR preview (mockup)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }) {
                    Image(systemName: "cube.transparent.fill")
                        .font(.caption)
                        .padding(6)
                        .background(Color.black.opacity(0.6))
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
                .padding(-5) // Slight offset for visual pop
            }
        }
        .padding(16)
        .background(Color.theme.glassBackground)
        .glassmorphic(cornerRadius: 16, opacity: 0.05, blurRadius: 10)
        .padding(.horizontal, 20)
    }
}
