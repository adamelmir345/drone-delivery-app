import Foundation
import CoreLocation

// MARK: - Enums
enum Category: String, CaseIterable, Identifiable {
    case food = "Food"
    case meds = "Meds"
    case parcels = "Parcels"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .meds: return "cross.case.fill"
        case .parcels: return "shippingbox.fill"
        }
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case recommended = "Recommended"
    case topRated = "Top Rated"
    case fastest = "Fastest Delivery"
    case promo = "Offers"
    
    var id: String { self.rawValue }
}

// MARK: - Core Entities

struct Restaurant: Identifiable, Hashable {
    let id: String
    let name: String
    let category: Category
    let rating: Double
    let deliveryEta: Int
    let imageUrl: String // Banner image
    let isPromo: Bool
    
    // Subcategories (e.g., Burgers, Drinks)
    let subCategories: [String]
}

struct ItemOptionChoice: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let extraPrice: Double
}

struct ItemOptionGroup: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let isRequired: Bool
    let allowsMultiple: Bool
    let choices: [ItemOptionChoice]
}

struct DeliveryItem: Identifiable, Hashable {
    let id: String
    let restaurantId: String
    let subCategory: String
    let title: String
    let description: String
    let basePrice: Double
    let imageUrl: String
    let optionGroups: [ItemOptionGroup]
}

// MARK: - Cart & Ordering

struct CartItem: Identifiable {
    let id = UUID()
    let item: DeliveryItem
    let selectedOptions: [ItemOptionChoice]
    var quantity: Int
    
    var unitTotal: Double {
        item.basePrice + selectedOptions.reduce(0) { $0 + $1.extraPrice }
    }
    
    var total: Double {
        unitTotal * Double(quantity)
    }
}

struct DroneState {
    var altitude: Double // meters
    var speed: Double // km/h
    var battery: Int // percentage 0-100
    var location: CLLocationCoordinate2D
}

enum OrderStatus: String {
    case pending = "Pending"
    case dispatched = "Dispatched"
    case flying = "In Transit"
    case arriving = "Arriving"
    case delivered = "Delivered"
}

struct DeliveryInfo {
    var street: String = ""
    var building: String = ""
    var floor: String = ""
    var apartment: String = ""
    var fullName: String = ""
    var phone: String = ""
    
    var isComplete: Bool {
        !street.isEmpty && !building.isEmpty && !fullName.isEmpty && !phone.isEmpty
    }
}

struct Order: Identifiable {
    let id: UUID
    var items: [CartItem]
    var status: OrderStatus
    var droneState: DroneState?
    var deliveryInfo: DeliveryInfo?
    var removeCutlery: Bool = false
    var paymentMethod: String = ""
    
    var subtotal: Double {
        items.reduce(0) { $0 + $1.total }
    }
    
    var total: Double {
         subtotal + 2.50 // delivery fee
    }
    
    var estimatedDeliveryTime: Int = 25 // in minutes
}

