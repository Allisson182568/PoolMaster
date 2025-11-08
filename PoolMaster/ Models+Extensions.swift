import Foundation
import CoreData

// DTOs
struct PoolDTO: Identifiable {
    var id: UUID
    var name: String
    var volumeLiters: Double
    var lining: String
    var treatment: String
    var locationName: String
    var weeklyUsage: Int
    var createdAt: Date
}

struct MaintenanceEntryDTO: Identifiable {
    var id: UUID
    var poolId: UUID
    var date: Date
    var task: String
    var notes: String?
    var cost: Double?
    var productUsed: String?       // NEW
    var unitsConsumed: Double?     // NEW
    var gramsConsumed: Double?     // NEW
}

extension Pool {
    func toDTO() -> PoolDTO {
        return PoolDTO(
            id: self.id ?? UUID(),
            name: self.name ?? "Piscina",
            volumeLiters: self.volumeLiters,
            lining: self.lining ?? "",
            treatment: self.treatment ?? "",
            locationName: self.locationName ?? "",
            weeklyUsage: Int(self.weeklyUsage),
            createdAt: self.createdAt ?? Date()
        )
    }
}

extension MaintenanceEntry {
    func toDTO() -> MaintenanceEntryDTO {
        // Try KVC for optional attributes added later; fallback gracefully
        let productUsedVal = (self.value(forKey: "productUsed") as? String)
        let unitsConsumedVal = (self.value(forKey: "unitsConsumed") as? Double)
        let gramsConsumedVal = (self.value(forKey: "gramsConsumed") as? Double)

        // cost might be 0 if not set; treat 0 as nil if you prefer
        let costVal = self.cost == 0 ? nil : self.cost

        return MaintenanceEntryDTO(
            id: self.id ?? UUID(),
            poolId: self.poolId ?? UUID(),
            date: self.date ?? Date(),
            task: self.task ?? "",
            notes: self.notes,
            cost: costVal,
            productUsed: productUsedVal,
            unitsConsumed: unitsConsumedVal,
            gramsConsumed: gramsConsumedVal
        )
    }
}
