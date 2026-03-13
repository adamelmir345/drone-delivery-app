import SwiftUI

enum CheckoutStep {
    case cart
    case details
    case payment
}

struct CheckoutFlowView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    
    @State private var currentStep: CheckoutStep = .cart
    
    // Step 1: Cart Options
    @State private var removeCutlery = false
    
    // Step 2: Delivery Info
    @State private var deliveryInfo = DeliveryInfo()
    
    // Step 3: Payment
    @State private var selectedPaymentMethod = "Apple Pay"
    @State private var isAuthenticating = false
    @State private var isSuccess = false
    
    let paymentMethods = [
        ("Apple Pay", "applelogo"),
        ("Alipay", "a.circle.fill"),
        ("WeChat Pay", "message.circle.fill")
    ]
    
    var body: some View {
        ZStack {
            // Blurred backdrop overlay
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)
                .onTapGesture {
                    if !isAuthenticating && !isSuccess {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            appViewModel.showCheckout = false
                        }
                    }
                }
            
            VStack {
                
                // Header
                HStack {
                    Text(titleForStep)
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    Spacer()
                    
                    if !isAuthenticating && !isSuccess {
                        Button("Cancel") {
                            withAnimation(.spring()) {
                                appViewModel.showCheckout = false
                            }
                        }
                        .foregroundColor(.gray)
                    }
                }
                .padding(.bottom, 20)
                
                // Progress Indicator
                HStack(spacing: 8) {
                    ProgressStep(isActive: true)
                    ProgressStep(isActive: currentStep == .details || currentStep == .payment)
                    ProgressStep(isActive: currentStep == .payment)
                }
                .padding(.bottom, 24)
                
                // Content
                TabView(selection: $currentStep) {
                    cartStepView
                        .tag(CheckoutStep.cart)
                    
                    detailsStepView
                        .tag(CheckoutStep.details)
                    
                    paymentStepView
                        .tag(CheckoutStep.payment)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)
                
                // Bottom Area (Total & Action)
                if !isSuccess {
                    VStack(spacing: 16) {
                        Divider().background(Color.white.opacity(0.2))
                        
                        HStack {
                            Text("Estimated Arrival")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("~\(estimatedTime) mins")
                                .foregroundColor(Color.theme.primary)
                                .fontWeight(.bold)
                        }
                        
                        HStack {
                            Text("Total")
                                .font(.headline)
                                .foregroundColor(.gray)
                            Spacer()
                            Text(String(format: "$%.2f", totalAmount))
                                .font(.title2.bold())
                                .foregroundColor(Color.theme.success)
                        }
                        
                        actionButton
                    }
                    .padding(.top, 10)
                }
            }
            .padding(30)
            .background(Color.theme.glassBackground)
            .glassmorphic(cornerRadius: 32, opacity: 0.15, blurRadius: 40)
            .padding(.horizontal, 20)
            .frame(maxHeight: currentStep == .details ? 650 : 550) // Taller for form
            .animation(.spring(), value: currentStep)
        }
    }
    
    private var titleForStep: String {
        switch currentStep {
        case .cart: return "Your Order"
        case .details: return "Delivery Details"
        case .payment: return "Payment"
        }
    }
    
    private var totalAmount: Double {
        appViewModel.cartItems.reduce(0) { $0 + $1.total } + 2.50
    }
    
    private var estimatedTime: Int {
        let restaurantIds = Set(appViewModel.cartItems.map { $0.item.restaurantId })
        let cartRestaurants = appViewModel.restaurants.filter { restaurantIds.contains($0.id) }
        let maxPrepTime = cartRestaurants.map { $0.deliveryEta }.max() ?? 15
        return maxPrepTime + 8
    }
    
    // MARK: - Step 1: Cart
    private var cartStepView: some View {
        VStack(spacing: 16) {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(appViewModel.cartItems) { cartItem in
                        HStack(spacing: 16) {
                            AsyncImage(url: URL(string: cartItem.item.imageUrl)) { phase in
                                if let image = phase.image {
                                    image.resizable().aspectRatio(contentMode: .fill)
                                } else {
                                    Color.gray.opacity(0.2)
                                }
                            }
                            .frame(width: 50, height: 50)
                            .cornerRadius(10)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("\(cartItem.quantity)x \(cartItem.item.title)")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Spacer()
                                    Text(String(format: "$%.2f", cartItem.total))
                                        .font(.caption.bold())
                                        .foregroundColor(Color.theme.primary)
                                }
                                
                                if !cartItem.selectedOptions.isEmpty {
                                    let optionsText = cartItem.selectedOptions.map { $0.name }.joined(separator: ", ")
                                    Text(optionsText)
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                        .lineLimit(2)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                    }
                }
            }
            .frame(maxHeight: 200)
            
            Toggle("No Cutlery (Green Choice 🌍)", isOn: $removeCutlery)
                .font(.subheadline)
                .foregroundColor(.white)
                .tint(Color.theme.success)
                .padding()
                .background(Color.theme.success.opacity(0.1))
                .cornerRadius(12)
            
            Spacer()
        }
    }
    
    // MARK: - Step 2: Delivery Info
    private var detailsStepView: some View {
        ScrollView {
            VStack(spacing: 16) {
                
                Group {
                    // Auto-fill Location Mockup
                    Button(action: {
                        withAnimation {
                            deliveryInfo.street = "Boulevard d'Anfa, Casablanca"
                            deliveryInfo.building = "Twin Center"
                        }
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }) {
                        HStack {
                            Image(systemName: "location.fill")
                            Text("Use Current Location")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .padding()
                        .background(Color.theme.primary.opacity(0.15))
                        .foregroundColor(Color.theme.primary)
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.theme.primary.opacity(0.3), lineWidth: 1))
                    }
                    
                    CustomTextField(icon: "map.fill", placeholder: "Street Name", text: $deliveryInfo.street)
                    
                    HStack(spacing: 12) {
                        CustomTextField(icon: "building.2.fill", placeholder: "Building", text: $deliveryInfo.building)
                        CustomTextField(icon: "arrow.up.to.line", placeholder: "Floor", text: $deliveryInfo.floor)
                    }
                    
                    CustomTextField(icon: "door.left.hand.closed", placeholder: "Apt / Unit", text: $deliveryInfo.apartment)
                }
                
                Divider().background(Color.white.opacity(0.2)).padding(.vertical, 8)
                
                Group {
                    CustomTextField(icon: "person.fill", placeholder: "Full Name", text: $deliveryInfo.fullName)
                    CustomTextField(icon: "phone.fill", placeholder: "Phone Number", text: $deliveryInfo.phone)
                }
                
                Spacer()
            }
            .padding(.horizontal, 2)
        }
    }
    
    // MARK: - Step 3: Payment
    private var paymentStepView: some View {
        VStack(spacing: 16) {
            
            if isSuccess {
                VStack(spacing: 20) {
                    Spacer()
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color.theme.success)
                    Text("Payment Confirmed")
                        .font(.title3.bold())
                        .foregroundColor(Color.white)
                    Text("Your drone is preparing for takeoff.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Spacer()
                }
                .transition(.scale.combined(with: .opacity))
            } else {
                VStack(spacing: 12) {
                    ForEach(paymentMethods, id: \.0) { method in
                        Button(action: {
                            selectedPaymentMethod = method.0
                        }) {
                            HStack {
                                Image(systemName: method.1)
                                    .font(.title2)
                                    .frame(width: 30)
                                Text(method.0)
                                    .font(.headline)
                                Spacer()
                                if selectedPaymentMethod == method.0 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color.theme.success)
                                }
                            }
                            .padding()
                            .background(selectedPaymentMethod == method.0 ? Color.white.opacity(0.15) : Color.white.opacity(0.05))
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(selectedPaymentMethod == method.0 ? Color.theme.primary : Color.clear, lineWidth: 2)
                            )
                        }
                    }
                }
                Spacer()
            }
        }
    }
    
    // MARK: - Navigation Button
    private var actionButton: some View {
        Button(action: {
            handleAction()
        }) {
            HStack(spacing: 12) {
                if isAuthenticating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .black))
                } else {
                    Text(buttonTitle)
                        .font(.headline)
                    if currentStep != .payment {
                        Image(systemName: "arrow.right")
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(colors: buttonIsDisabled ? [.gray, .gray.opacity(0.8)] : [Color.theme.primary, Color.theme.primary.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
            )
            .foregroundColor(.black)
            .cornerRadius(20)
            .shadow(color: buttonIsDisabled ? .clear : Color.theme.primary.opacity(0.4), radius: 15, x: 0, y: 8)
        }
        .disabled(buttonIsDisabled || isAuthenticating)
    }
    
    private var buttonTitle: String {
        switch currentStep {
        case .cart: return "Continue to Details"
        case .details: return "Continue to Payment"
        case .payment: return "Pay with \(selectedPaymentMethod)"
        }
    }
    
    private var buttonIsDisabled: Bool {
        if currentStep == .details {
            return !deliveryInfo.isComplete
        }
        return false
    }
    
    private func handleAction() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        switch currentStep {
        case .cart:
            withAnimation(.easeInOut) { currentStep = .details }
        case .details:
            withAnimation(.easeInOut) { currentStep = .payment }
        case .payment:
            simulatePayment()
        }
    }
    
    private func simulatePayment() {
        withAnimation {
            isAuthenticating = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isAuthenticating = false
                isSuccess = true
            }
            
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    appViewModel.placeOrder(deliveryInfo: deliveryInfo, removeCutlery: removeCutlery, paymentMethod: selectedPaymentMethod)
                }
            }
        }
    }
}

struct ProgressStep: View {
    let isActive: Bool
    var body: some View {
        Rectangle()
            .fill(isActive ? Color.theme.primary : Color.white.opacity(0.2))
            .frame(height: 4)
            .cornerRadius(2)
    }
}
