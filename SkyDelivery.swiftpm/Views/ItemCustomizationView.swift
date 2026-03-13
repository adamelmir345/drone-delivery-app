import SwiftUI

struct ItemCustomizationView: View {
    let item: DeliveryItem
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.presentationMode) var presentationMode
    
    // Track selected choices by the option group ID
    @State private var selections: [UUID: Set<ItemOptionChoice>] = [:]
    @State private var quantity: Int = 1
    
    init(item: DeliveryItem) {
        self.item = item
        // Initialize with empty sets or defaults if needed later
        var initialSelections: [UUID: Set<ItemOptionChoice>] = [:]
        for group in item.optionGroups {
            initialSelections[group.id] = []
        }
        self._selections = State(initialValue: initialSelections)
    }
    
    var body: some View {
        ZStack {
            Color.theme.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // Item Header Image
                AsyncImage(url: URL(string: item.imageUrl)) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Color.gray.opacity(0.3)
                    }
                }
                .frame(height: 200)
                .clipped()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        
                        // Title & Desc
                        VStack(alignment: .leading, spacing: 8) {
                            Text(item.title)
                                .font(.title.bold())
                                .foregroundColor(Color.theme.primary)
                            
                            Text(item.description)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .lineLimit(3)
                        }
                        .padding(.top, 20)
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        // Option Groups
                        ForEach(item.optionGroups) { group in
                            OptionGroupSection(
                                group: group,
                                selectedChoices: binding(for: group.id)
                            )
                        }
                        
                        Spacer().frame(height: 120) // padding for floating bar
                    }
                    .padding(.horizontal, 20)
                }
            }
            .edgesIgnoringSafeArea(.top)
            
            // Bottom Action Bar
            VStack {
                Spacer()
                
                VStack(spacing: 16) {
                    
                    // Quantity Control
                    HStack {
                        Spacer()
                        Group {
                            Button(action: { if quantity > 1 { quantity -= 1 } }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            }
                            Text("\(quantity)")
                                .font(.title2.bold())
                                .frame(width: 40, alignment: .center)
                                .foregroundColor(.white)
                            Button(action: { quantity += 1 }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title)
                                    .foregroundColor(Color.theme.primary)
                            }
                        }
                        Spacer()
                    }
                    
                    // Add to Cart / Validation
                    Button(action: {
                        addToCart()
                    }) {
                        HStack {
                            Text("Add to Cart")
                            Spacer()
                            Text(String(format: "$%.2f", totalAmount))
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(canAddToCart ? Color.theme.primary : Color.gray.opacity(0.5))
                        .foregroundColor(canAddToCart ? .black : .gray)
                        .cornerRadius(16)
                    }
                    .disabled(!canAddToCart)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.theme.background)
                .overlay(
                    Rectangle().frame(width: nil, height: 1, alignment: .top).foregroundColor(Color.white.opacity(0.1)), alignment: .top
                )
            }
        }
    }
    
    // MARK: - Logic
    
    private func binding(for groupId: UUID) -> Binding<Set<ItemOptionChoice>> {
        Binding(
            get: { self.selections[groupId] ?? [] },
            set: { self.selections[groupId] = $0 }
        )
    }
    
    private var totalAmount: Double {
        let optionsPrice = selections.values.flatMap { $0 }.reduce(0) { $0 + $1.extraPrice }
        return (item.basePrice + optionsPrice) * Double(quantity)
    }
    
    private var canAddToCart: Bool {
        // Check if all required groups have at least 1 selection
        for group in item.optionGroups where group.isRequired {
            if let selected = selections[group.id], selected.isEmpty {
                return false
            }
        }
        return true
    }
    
    private func addToCart() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        // Flatten selections
        let allSelectedOptions = Array(selections.values.flatMap { $0 })
        
        appViewModel.addToCart(item: item, options: allSelectedOptions, quantity: quantity)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - Components

struct OptionGroupSection: View {
    let group: ItemOptionGroup
    @Binding var selectedChoices: Set<ItemOptionChoice>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            HStack {
                Text(group.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                if group.isRequired {
                    Text("Required")
                        .font(.caption.bold())
                        .foregroundColor(Color.theme.alert)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.theme.alert.opacity(0.2))
                        .cornerRadius(6)
                } else {
                    Text("Optional")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.top, 10)
            
            ForEach(group.choices) { choice in
                Button(action: {
                    toggleSelection(choice)
                }) {
                    HStack {
                        Text(choice.name)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        if choice.extraPrice > 0 {
                            Text(String(format: "+$%.2f", choice.extraPrice))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        if selectedChoices.contains(choice) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color.theme.success)
                        } else {
                            Image(systemName: "circle")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(16)
                    .background(selectedChoices.contains(choice) ? Color.theme.success.opacity(0.1) : Color.white.opacity(0.05))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedChoices.contains(choice) ? Color.theme.success : Color.clear, lineWidth: 1)
                    )
                }
            }
        }
    }
    
    private func toggleSelection(_ choice: ItemOptionChoice) {
        if group.allowsMultiple {
            if selectedChoices.contains(choice) {
                selectedChoices.remove(choice)
            } else {
                selectedChoices.insert(choice)
            }
        } else {
            // Single choice (radio button behavior)
            selectedChoices.removeAll()
            selectedChoices.insert(choice)
        }
    }
}
