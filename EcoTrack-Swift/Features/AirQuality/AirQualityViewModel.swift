//
//  AirQualityViewModel.swift
//  EcoTrack-Swift
//
//  Created by Arthur Cavalcanti Granja on 06/09/25.
//

import Foundation
import CoreLocation
import Combine

@MainActor
class AirQualityViewModel: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var currentLocation: LocationInfo?
    @Published var airQualityData: AirQualityData?
    @Published var isLoadingLocation = false
    @Published var isLoadingAirQuality = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let locationManager = CLLocationManager()
    private let airQualityService = AirQualityService()
    
    // MARK: - Initialization
    override init() {
        super.init()
        setupLocationManager()
        checkLocationPermission()
    }
    
    // MARK: - Public Methods
    
    /// Request location permission from user
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    /// Refresh air quality data for current location
    func refreshAirQuality() {
        guard let location = currentLocation else { return }
        fetchAirQuality(for: location)
    }
    
    /// Clear current error message
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Methods
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    private func checkLocationPermission() {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        case .denied, .restricted:
            errorMessage = "Acesso à localização negado. Ative nas Configurações do app."
        case .notDetermined:
            // Wait for user action
            break
        @unknown default:
            break
        }
    }
    
    private func startLocationUpdates() {
        guard locationManager.authorizationStatus == .authorizedWhenInUse ||
              locationManager.authorizationStatus == .authorizedAlways else {
            return
        }
        
        isLoadingLocation = true
        locationManager.requestLocation()
    }
    
    private func fetchAirQuality(for location: LocationInfo) {
        isLoadingAirQuality = true
        errorMessage = nil
        
        Task {
            do {
                let data = try await airQualityService.fetchAirQuality(
                    latitude: location.latitude,
                    longitude: location.longitude
                )
                
                self.airQualityData = data
                self.isLoadingAirQuality = false
            } catch {
                self.errorMessage = "Erro ao consultar qualidade do ar: \(error.localizedDescription)"
                self.isLoadingAirQuality = false
                
                // Provide mock data for demonstration
                self.airQualityData = createMockAirQuality()
            }
        }
    }
    
    private func createMockAirQuality() -> AirQualityData {
        let aqi = Int.random(in: 25...150)
        return AirQualityData(
            aqi: aqi,
            pm25: Double.random(in: 10...80),
            pm10: Double.random(in: 15...120),
            no2: Double.random(in: 20...60),
            o3: Double.random(in: 50...120),
            lastUpdated: Date()
        )
    }
}

// MARK: - CLLocationManagerDelegate
extension AirQualityViewModel: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        Task {
            // Get location name using reverse geocoding
            let geocoder = CLGeocoder()
            do {
                let placemarks = try await geocoder.reverseGeocodeLocation(location)
                let placemark = placemarks.first
                
                let locationInfo = LocationInfo(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude,
                    displayName: formatLocationName(from: placemark)
                )
                
                self.currentLocation = locationInfo
                self.isLoadingLocation = false
                
                // Fetch air quality data
                self.fetchAirQuality(for: locationInfo)
                
            } catch {
                let locationInfo = LocationInfo(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude,
                    displayName: "Localização Atual"
                )
                
                self.currentLocation = locationInfo
                self.isLoadingLocation = false
                
                // Fetch air quality data even without location name
                self.fetchAirQuality(for: locationInfo)
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoadingLocation = false
        errorMessage = "Erro ao obter localização: \(error.localizedDescription)"
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startLocationUpdates()
        case .denied, .restricted:
            errorMessage = "Acesso à localização negado. Ative nas Configurações do app."
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
    
    private func formatLocationName(from placemark: CLPlacemark?) -> String {
        guard let placemark = placemark else { return "Localização Atual" }
        
        var components: [String] = []
        
        if let locality = placemark.locality {
            components.append(locality)
        }
        
        if let state = placemark.administrativeArea {
            components.append(state)
        }
        
        if let country = placemark.country {
            components.append(country)
        }
        
        return components.isEmpty ? "Localização Atual" : components.joined(separator: ", ")
    }
}
