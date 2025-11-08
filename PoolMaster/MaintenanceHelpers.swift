// MaintenanceHelpers.swift
import Foundation
import CoreData

/// Salva uma MaintenanceEntry com campos adicionais (produto usado e consumo)
/// - note: assume que a entidade MaintenanceEntry tem os atributos:
///   - productUsed: String?
///   - unitsConsumed: Double?
///   - gramsConsumed: Double?
func saveDetailedMaintenanceEntry(context: NSManagedObjectContext,
                                  poolId: UUID,
                                  task: String,
                                  notes: String?,
                                  cost: Double?,
                                  productUsed: String?,
                                  unitsConsumed: Double?,
                                  gramsConsumed: Double?) throws {
    let entry = MaintenanceEntry(context: context)
    entry.id = UUID()
    entry.poolId = poolId
    entry.date = Date()
    entry.task = task
    entry.notes = notes
    entry.cost = cost ?? 0.0

    // Campos adicionais (após adicionar no data model)
    // Use optional binding — se os atributos existirem no modelo, esses valores serão salvos.
    entry.setValue(productUsed, forKey: "productUsed")
    if let u = unitsConsumed { entry.setValue(u, forKey: "unitsConsumed") }
    if let g = gramsConsumed { entry.setValue(g, forKey: "gramsConsumed") }

    try context.save()
}
