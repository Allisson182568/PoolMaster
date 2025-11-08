// LocationResolver.swift
import Foundation
import CoreLocation
import MapKit

actor LocationResolver {
    static let shared = LocationResolver()

    /// Resolve um city / location name para coordenadas.
    /// Retorna nil se não conseguiu.
    func resolve(city: String) async -> CLLocationCoordinate2D? {
        let trimmed = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            print("LocationResolver: string vazia")
            return nil
        }

        // 1) Tenta CLGeocoder (mais direto)
        if let geo = try? await geocodeAddress(trimmed) {
            print("LocationResolver: CLGeocoder encontrou -> \(geo.latitude),\(geo.longitude)")
            return geo
        } else {
            print("LocationResolver: CLGeocoder falhou para '\(trimmed)', tentando MKLocalSearch...")
        }

        // 2) Fallback: MKLocalSearch (às vezes encontra melhor nomes de lugares)
        if let mk = try? await searchWithMapKit(trimmed) {
            print("LocationResolver: MKLocalSearch encontrou -> \(mk.latitude),\(mk.longitude)")
            return mk
        } else {
            print("LocationResolver: MKLocalSearch também falhou para '\(trimmed)'")
        }

        // 3) Nada encontrado
        return nil
    }

    // MARK: - Helpers async

    private func geocodeAddress(_ address: String) async throws -> CLLocationCoordinate2D? {
        return try await withCheckedThrowingContinuation { cont in
            let geocoder = CLGeocoder()
            geocoder.geocodeAddressString(address) { placemarks, error in
                if let err = error {
                    print("CLGeocoder error:", err.localizedDescription)
                    cont.resume(throwing: err)
                    return
                }

                if let pm = placemarks?.first, let loc = pm.location {
                    cont.resume(returning: loc.coordinate)
                } else {
                    // sem resultados (não é erro do geocoder, apenas nada encontrado)
                    cont.resume(returning: nil)
                }
            }
        }
    }

    private func searchWithMapKit(_ query: String) async throws -> CLLocationCoordinate2D? {
        return try await withCheckedThrowingContinuation { cont in
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = query
            request.resultTypes = .address // ou .pointOfInterest se preferir
            let search = MKLocalSearch(request: request)
            search.start { response, error in
                if let err = error {
                    print("MKLocalSearch error:", err.localizedDescription)
                    cont.resume(throwing: err)
                    return
                }

                if let first = response?.mapItems.first, let coord = first.placemark.location?.coordinate {
                    cont.resume(returning: coord)
                } else {
                    cont.resume(returning: nil)
                }
            }
        }
    }
}
