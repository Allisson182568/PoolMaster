// InventoryHelpers.swift
import Foundation
import CoreData
import SwiftUI   // ✅ necessário para usar FetchedResults

enum InventoryHelpers {
    /// Calcula o valor total em estoque (unitPrice * stockQuantity para cada item)
    static func totalStockValue(items: FetchedResults<InventoryItem>) -> Double {
        items.reduce(0.0) { acc, item in
            acc + (item.unitPrice * item.stockQuantity)
        }
    }

    /// Estimativa de custo mensal com base em uma taxa padrão (25% do consumo por mês)
    /// Você pode ajustar essa taxa mais tarde com dados reais.
    static func estimatedMonthlyCost(items: FetchedResults<InventoryItem>, monthlyUseFraction: Double = 0.25) -> Double {
        items.reduce(0.0) { acc, item in
            // assume que 25% de uma unidade é consumida por mês
            acc + (item.unitPrice * monthlyUseFraction)
        }
    }
}
