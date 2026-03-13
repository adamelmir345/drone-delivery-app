import Foundation
import Combine
import CoreLocation
import SwiftUI

class TrackingViewModel: ObservableObject {
    @Published var droneState: DroneState
    @Published var route: [CLLocationCoordinate2D] = []
    
    private var timerCancellable: AnyCancellable?
    
    init() {
        // Initial mock state Casablanca
        self.droneState = DroneState(
            altitude: 120.0,
            speed: 45.0,
            battery: 100,
            location: CLLocationCoordinate2D(latitude: 33.5731, longitude: -7.5898)
        )
        
        generateMockRoute()
    }
    
    func startTracking() {
        // Publish updates every 1.5 seconds to simulate telemetry ping
        timerCancellable = Timer.publish(every: 1.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateDroneState()
            }
    }
    
    func stopTracking() {
        timerCancellable?.cancel()
    }
    
    private func updateDroneState() {
        // Simulate dynamic changes using Combine/Publishers logic essentially
        droneState.battery = max(0, droneState.battery - Int.random(in: 0...2))
        
        // Create a slight fluctuation in speed & altitude
        let newSpeed = droneState.speed + Double.random(in: -5...5)
        droneState.speed = min(max(newSpeed, 35.0), 65.0) // Clamp between 35 and 65
        
        let newAlt = droneState.altitude + Double.random(in: -2...2)
        droneState.altitude = min(max(newAlt, 100.0), 150.0) // Clamp between 100 and 150
        
        // Move drone along route by popping first point
        if !route.isEmpty {
            withAnimation(.linear(duration: 1.5)) {
                droneState.location = route.removeFirst()
            }
        }
    }
    
    private func generateMockRoute() {
        // Casablanca trajectory
        let baseLat = 33.5731
        let baseLon = -7.5898
        
        for i in 0..<100 {
            let offsetLat = Double(i) * 0.0001
            let offsetLon = Double(i) * 0.00015
            route.append(CLLocationCoordinate2D(latitude: baseLat + offsetLat, longitude: baseLon + offsetLon))
        }
    }
}
