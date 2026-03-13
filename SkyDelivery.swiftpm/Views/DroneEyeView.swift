import SwiftUI
import MapKit

struct DroneEyeView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @StateObject private var trackingVM = TrackingViewModel()
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 33.5731, longitude: -7.5898),
        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
    )
    
    // Advanced Drone Innovation States
    @State private var showARView = false
    @State private var isFlashlightOn = false
    @State private var showFaceID = false
    @State private var faceIDSuccess = false
    
    var body: some View {
        ZStack(alignment: .top) {
            // MapLayer
            Map(coordinateRegion: $region, annotationItems: [IdentifiableLocation(coordinate: trackingVM.droneState.location)]) { location in
                MapAnnotation(coordinate: location.coordinate) {
                    AnimatedDroneLogo()
                        .scaleEffect(0.6) // Scale down for map
                        .overlay(Circle().stroke(Color.theme.primary.opacity(0.5), lineWidth: 2).frame(width: 50, height: 50))
                }
            }
            .ignoresSafeArea()
            .colorScheme(.dark)
            
            // Glassmorphism HUD
            VStack {
                HStack {
                    Text("DroneEye Live")
                        .font(.headline)
                        .foregroundColor(Color.theme.text)
                    Spacer()
                    
                    if let order = appViewModel.activeOrder {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(order.status.rawValue.uppercased())
                                .font(.caption2.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.theme.primary)
                                .foregroundColor(.black)
                                .cornerRadius(10)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock.fill")
                                    .font(.caption2)
                                Text("~\(order.estimatedDeliveryTime) mins")
                                    .font(.caption.bold())
                            }
                            .foregroundColor(Color.theme.text)
                        }
                    }
                }
                .padding(.bottom, 15)
                
                HStack(spacing: 20) {
                    HUDComponent(title: "ALTITUDE", value: String(format: "%.0fm", trackingVM.droneState.altitude), icon: "arrow.up.and.down")
                    
                    HUDComponent(title: "SPEED", value: String(format: "%.0f km/h", trackingVM.droneState.speed), icon: "gauge")
                    
                    HUDComponent(title: "BATTERY", value: "\(trackingVM.droneState.battery)%", icon: "battery.100", valueColor: trackingVM.droneState.battery > 20 ? Color.theme.success : Color.theme.alert)
                }
                
                Divider().background(Color.white.opacity(0.3)).padding(.vertical, 8)
                
                // Sustainability Tracker
                HStack(spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .foregroundColor(.green)
                    Text("0 kg CO2 Emitted (100% Electric)")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                    Spacer()
                    Text("-1.2kg vs Car")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            .padding(20)
            .glassmorphic(cornerRadius: 24, opacity: 0.25, blurRadius: 25)
            .padding(.horizontal)
            .padding(.top, 60)
            
            // Picture-in-Picture: Drone POV
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ZStack(alignment: .topLeading) {
                        Image(systemName: "video.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .padding(40)
                            .background(Color.black.opacity(0.8))
                            .frame(width: 140, height: 100)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2), lineWidth: 1))
                            .shadow(radius: 10)
                        
                        HStack(spacing: 4) {
                            Circle().fill(Color.red).frame(width: 6, height: 6)
                            Text("LIVE HD")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(6)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 150) // Space for action buttons
                }
            }
            
            // Bottom Action Bar (Innovations)
            VStack {
                Spacer()
                HStack(spacing: 16) {
                    // AR Target Selector
                    Button(action: { showARView = true }) {
                        VStack(spacing: 6) {
                            Image(systemName: "viewfinder")
                                .font(.title2)
                            Text("AR Target")
                                .font(.caption.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.theme.primary)
                        .foregroundColor(.black)
                        .cornerRadius(16)
                    }
                    
                    // Find My User (Flashlight)
                    Button(action: {
                        withAnimation { isFlashlightOn.toggle() }
                    }) {
                        VStack(spacing: 6) {
                            Image(systemName: isFlashlightOn ? "flashlight.on.fill" : "flashlight.off.fill")
                                .font(.title2)
                            Text("Guide Drone")
                                .font(.caption.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isFlashlightOn ? Color.white : Color.black.opacity(0.6))
                        .foregroundColor(isFlashlightOn ? .black : .white)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.3), lineWidth: 1))
                        .shadow(color: isFlashlightOn ? Color.white.opacity(0.5) : .clear, radius: 10)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            
            // FaceID Biometric Unlock Overlay
            if showFaceID {
                ZStack {
                    Color.black.opacity(0.8).ignoresSafeArea()
                    
                    VStack(spacing: 24) {
                        Image(systemName: "faceid")
                            .font(.system(size: 80))
                            .foregroundColor(faceIDSuccess ? Color.theme.success : Color.theme.primary)
                        
                        Text(faceIDSuccess ? "Identity Verified" : "Medical Delivery")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        
                        Text(faceIDSuccess ? "Package releasing..." : "Please verify your identity to receive prescription medications.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                }
                .transition(.opacity)
                .zIndex(10)
                .onAppear {
                    // Simulate FaceID Scan delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        withAnimation {
                            faceIDSuccess = true
                        }
                        // Dismiss after success
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation {
                                showFaceID = false
                            }
                            // Unlock logic
                            appViewModel.activeOrder?.status = .delivered
                        }
                    }
                }
            }
        }
        .onAppear {
            trackingVM.startTracking()
            checkMedicalFaceID() // Trigger FaceID early for mockup purposes, or when arrived
        }
        .onDisappear {
            trackingVM.stopTracking()
        }
        .onChange(of: trackingVM.droneState.location.latitude) { _ in
            withAnimation(.easeInOut(duration: 1.5)) {
                region.center = trackingVM.droneState.location
            }
        }
        .fullScreenCover(isPresented: $showARView) {
            ARLandingView()
        }
    }
    
    private func checkMedicalFaceID() {
        guard let order = appViewModel.activeOrder else { return }
        let hasMeds = order.items.contains { $0.item.restaurantId == "pharm" }
        if hasMeds && order.status == .dispatched {
            // Usually this would trigger when .arriving, doing it after a delay for testing
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                withAnimation { showFaceID = true }
            }
        }
    }
}

struct IdentifiableLocation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

struct HUDComponent: View {
    let title: String
    let value: String
    let icon: String
    var valueColor: Color = Color.theme.text
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundColor(Color.theme.primary)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(Color.gray)
            }
            Text(value)
                .font(.system(.headline, design: .monospaced))
                .foregroundColor(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
