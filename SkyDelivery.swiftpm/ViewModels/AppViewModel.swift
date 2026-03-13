import Foundation
import Combine
import SwiftUI

class AppViewModel: ObservableObject {
    @Published var selectedCategory: Category = .food
    @Published var searchText: String = ""
    @Published var activeSortOption: SortOption = .recommended
    
    @Published var restaurants: [Restaurant] = []
    @Published var menuItems: [DeliveryItem] = [] // All items flat
    
    @Published var activeOrder: Order?
    @Published var isAIActive: Bool = false
    @Published var showCheckout: Bool = false
    
    // Cart logic
    @Published var cartItems: [CartItem] = []
    
    @Published var isAuthenticated: Bool = false
    @Published var hasCompletedOnboarding: Bool = false
    
    init() {
        loadMockData()
    }
    
    // MARK: - Data Loading
    
    func loadMockData() {
        // --- RESTAURANTS / SHOPS ---
        let mcd = Restaurant(id: "mcd", name: "McDonald's", category: .food, rating: 4.6, deliveryEta: 15, imageUrl: "https://images.unsplash.com/photo-1610440042657-612c34d95e9f?q=80&w=1080&auto=format&fit=crop", isPromo: true, subCategories: ["Meals", "Burgers", "Sides", "Drinks"])
        let kfc = Restaurant(id: "kfc", name: "KFC", category: .food, rating: 4.5, deliveryEta: 20, imageUrl: "https://images.unsplash.com/photo-1513639776629-7b61b0ac49cb?q=80&w=1080&auto=format&fit=crop", isPromo: false, subCategories: ["Buckets", "Burgers", "Sides"])
        let pharm = Restaurant(id: "pharm", name: "Sky Pharmacy", category: .meds, rating: 4.9, deliveryEta: 10, imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ad?q=80&w=1080&auto=format&fit=crop", isPromo: false, subCategories: ["First Aid", "Pain & Fever", "Supplements"])
        let apple = Restaurant(id: "apple", name: "Apple Store", category: .parcels, rating: 4.9, deliveryEta: 45, imageUrl: "https://images.unsplash.com/photo-1622979135225-d2ba269cf1ac?q=80&w=1080&auto=format&fit=crop", isPromo: false, subCategories: ["Mac", "iPad", "Accessories"])
        
        restaurants = [mcd, kfc, pharm, apple]
        
        // --- OPTION GROUPS (Customizations) ---
        let drinkOptions = ItemOptionGroup(name: "Choose Drink", isRequired: true, allowsMultiple: false, choices: [
            ItemOptionChoice(name: "Coca-Cola", extraPrice: 0.0),
            ItemOptionChoice(name: "Sprite", extraPrice: 0.0),
            ItemOptionChoice(name: "Orange Juice", extraPrice: 0.50)
        ])
        
        let sauceOptions = ItemOptionGroup(name: "Extra Sauces", isRequired: false, allowsMultiple: true, choices: [
            ItemOptionChoice(name: "Ketchup", extraPrice: 0.20),
            ItemOptionChoice(name: "BBQ Sauce", extraPrice: 0.50),
            ItemOptionChoice(name: "Sweet & Sour", extraPrice: 0.50)
        ])
        
        let storageOptions = ItemOptionGroup(name: "Storage", isRequired: true, allowsMultiple: false, choices: [
            ItemOptionChoice(name: "256GB", extraPrice: 0.0),
            ItemOptionChoice(name: "512GB", extraPrice: 200.0)
        ])
        
        // --- MENU ITEMS ---
        menuItems = [
            // McDonald's
            DeliveryItem(id: "mcd_1", restaurantId: "mcd", subCategory: "Meals", title: "Big Arch Extra Value Meal", description: "Our new signature Double Beef burger served with medium fries and a drink.", basePrice: 14.99, imageUrl: "https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=1080&auto=format&fit=crop", optionGroups: [drinkOptions, sauceOptions]),
            DeliveryItem(id: "mcd_2", restaurantId: "mcd", subCategory: "Sides", title: "6pc McNuggets", description: "Tender, juicy Chicken McNuggets.", basePrice: 6.50, imageUrl: "https://images.unsplash.com/photo-1562967914-608f82629710?q=80&w=1080&auto=format&fit=crop", optionGroups: [sauceOptions]),
            DeliveryItem(id: "mcd_3", restaurantId: "mcd", subCategory: "Burgers", title: "Sausage McMuffin", description: "Perfectly seasoned sausage on a toasted English Muffin.", basePrice: 4.50, imageUrl: "https://images.unsplash.com/photo-1627308595229-7830f5c92f7f?q=80&w=1080&auto=format&fit=crop", optionGroups: []),
            DeliveryItem(id: "mcd_4", restaurantId: "mcd", subCategory: "Meals", title: "Teriyaki Rice Bowl", description: "Hot, fluffy rice topped with juicy chicken and savory teriyaki sauce.", basePrice: 8.99, imageUrl: "https://images.unsplash.com/photo-1627308595171-d1b5d6721584?q=80&w=1080&auto=format&fit=crop", optionGroups: [drinkOptions]),
            
            // KFC
            DeliveryItem(id: "kfc_1", restaurantId: "kfc", subCategory: "Buckets", title: "Classic XL Bucket", description: "12 pieces of our Original Recipe chicken.", basePrice: 28.99, imageUrl: "https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?q=80&w=1080&auto=format&fit=crop", optionGroups: [sauceOptions]),
            DeliveryItem(id: "kfc_2", restaurantId: "kfc", subCategory: "Burgers", title: "Zinger Burger", description: "100% chicken breast fillet, coated in our Zinger flavoring.", basePrice: 8.50, imageUrl: "https://images.unsplash.com/photo-1615486171431-7e88b594bbfb?q=80&w=1080&auto=format&fit=crop", optionGroups: []),
            DeliveryItem(id: "kfc_3", restaurantId: "kfc", subCategory: "Breakfast", title: "Twisty Macaroni Breakfast", description: "Comforting macaroni soup with original recipe chicken strips.", basePrice: 6.99, imageUrl: "https://images.unsplash.com/photo-1612927601601-6638404737ce?q=80&w=1080&auto=format&fit=crop", optionGroups: [drinkOptions]),
            
            // Pharmacy
            DeliveryItem(id: "pharm_1", restaurantId: "pharm", subCategory: "Pain & Fever", title: "Painkiller Vitar", description: "Fast acting relief.", basePrice: 8.50, imageUrl: "https://images.unsplash.com/photo-1584308666744-24d5c474f2ad?q=80&w=1080&auto=format&fit=crop", optionGroups: []),
            DeliveryItem(id: "pharm_2", restaurantId: "pharm", subCategory: "First Aid", title: "First Aid Kit Pro", description: "Essential emergency supplies.", basePrice: 22.00, imageUrl: "https://images.unsplash.com/photo-1628771065518-0d82f1938462?q=80&w=1080&auto=format&fit=crop", optionGroups: []),
            
            // Apple Store
            DeliveryItem(id: "apple_1", restaurantId: "apple", subCategory: "iPad", title: "iPad Air", description: "Supercharged by M2.", basePrice: 599.00, imageUrl: "https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?q=80&w=1080&auto=format&fit=crop", optionGroups: [storageOptions]),
            DeliveryItem(id: "apple_2", restaurantId: "apple", subCategory: "Accessories", title: "AirPods Pro", description: "Active Noise Cancellation.", basePrice: 249.00, imageUrl: "https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?q=80&w=1080&auto=format&fit=crop", optionGroups: [])
        ]
    }
    
    // MARK: - Computed Properties
    
    var filteredRestaurants: [Restaurant] {
        var base = restaurants.filter { $0.category == selectedCategory }
        
        // Search Filter
        if !searchText.isEmpty {
            base = base.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        // Sort/Filter logic
        switch activeSortOption {
        case .topRated:
            base.sort { $0.rating > $1.rating }
        case .fastest:
            base.sort { $0.deliveryEta < $1.deliveryEta }
        case .promo:
            base = base.filter { $0.isPromo }
        case .recommended:
            base.shuffle() // Just a mockup for recommended
        }
        
        return base
    }
    
    func getMenuItems(for restaurantId: String) -> [DeliveryItem] {
        return menuItems.filter { $0.restaurantId == restaurantId }
    }
    
    func getSubcategories(for restaurantId: String) -> [String] {
        guard let rest = restaurants.first(where: { $0.id == restaurantId }) else { return [] }
        return rest.subCategories
    }
    
    // MARK: - Cart Methods
    
    var cartItemCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }
    
    func addToCart(item: DeliveryItem, options: [ItemOptionChoice], quantity: Int) {
        let cartItem = CartItem(item: item, selectedOptions: options, quantity: quantity)
        cartItems.append(cartItem)
    }
    
    // ... remaining routing methods
    func initiateCheckout() {
        guard !cartItems.isEmpty else { return }
        showCheckout = true
    }
    
    func placeOrder(deliveryInfo: DeliveryInfo, removeCutlery: Bool, paymentMethod: String) {
        
        // Calculate max ETA from restaurants in cart + 8 min drone flight
        let restaurantIds = Set(cartItems.map { $0.item.restaurantId })
        let cartRestaurants = restaurants.filter { restaurantIds.contains($0.id) }
        let maxPrepTime = cartRestaurants.map { $0.deliveryEta }.max() ?? 15
        let totalEta = maxPrepTime + 8
        
        var newOrder = Order(
            id: UUID(),
            items: cartItems,
            status: .pending,
            droneState: nil,
            deliveryInfo: deliveryInfo,
            removeCutlery: removeCutlery,
            paymentMethod: paymentMethod
        )
        newOrder.estimatedDeliveryTime = totalEta
        activeOrder = newOrder
        
        showCheckout = false
        cartItems.removeAll()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.activeOrder?.status = .dispatched
        }
    }
}
