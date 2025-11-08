//
//  InventoryItemModel.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import Foundation

struct InventoryItemModel: Identifiable, Codable {
    var id: UUID
    var name: String
    var unitQuantity: Double
    var unitPrice: Double
    var stockQuantity: Double
}

actor InventoryService {
    static let shared = InventoryService()
    private var items: [InventoryItemModel] = []

    // simple in-memory register (you can persist via Core Data later)
    func register(_ item: InventoryItemModel) {
        items.append(item)
    }

    func list() -> [InventoryItemModel] { items }

    func estimatedMonthlyCost() -> Double {
        // naive: cost of used items monthly. For prototype, sum unitPrice * used fraction
        // If no items, return 0
        guard !items.isEmpty else { return 0.0 }
        return items.map { $0.unitPrice * 0.25 }.reduce(0, +) // assume 25% of unit used/month
    }

    func suggestions(forWeeklyUsage usage: Int, weather: WeatherSnapshot?) -> [String] {
        var s: [String] = []
        if let precip = weather?.precipProbability, precip > 0.5 {
            s.append("Reduza a dosagem de cloro em dias chuvosos.")
        }
        if usage < 2 {
            s.append("Considere reduzir aspiração — baixo uso.")
        }
        return s
    }
}