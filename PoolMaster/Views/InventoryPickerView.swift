//
//  InventoryPickerView.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


// InventoryPickerView.swift
import SwiftUI
import CoreData

/// InventoryPickerView: lista candidatos do inventário e permite escolher quantas unidades usar.
/// Assinatura esperada pelo TasksView:
/// InventoryPickerView(candidates: [InventoryItem], dosageGrams: Int, onSelect: (InventoryItem, Double, Double) -> Void, onCancel: () -> Void)
struct InventoryPickerView: View {
    let candidates: [InventoryItem]
    let dosageGrams: Int
    let onSelect: (InventoryItem, Double, Double) -> Void
    let onCancel: () -> Void

    @State private var selectionIndex: Int = 0
    @State private var unitsToUse: Int = 1

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Produtos encontrados")) {
                    if candidates.isEmpty {
                        Text("Nenhum produto disponível no inventário.")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("Produto", selection: $selectionIndex) {
                            ForEach(Array(candidates.enumerated()), id: \.offset) { idx, item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name ?? "—").bold()
                                        Text("\(displayUnitQuantity(item)) • R$ \(String(format: "%.2f", item.unitPrice)) • Em estoque: \(displayStock(item))")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .tag(idx)
                            }
                        }
                        .pickerStyle(.inline)
                    }
                }

                if !candidates.isEmpty {
                    Section(header: Text("Quantidade a usar (unidades)")) {
                        Stepper(value: $unitsToUse, in: 1...maxUnitsForSelected()) {
                            Text("\(unitsToUse) unidade(s)")
                        }
                        Text("Dosagem estimada: \(Int(estimatedGramsForSelection())) g")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if !candidates.isEmpty {
                    Section {
                        HStack {
                            Spacer()
                            Button("Confirmar") {
                                let item = candidates[selectionIndex]
                                let gramsConsumed = Double(unitsToUse) * item.unitQuantity
                                onSelect(item, Double(unitsToUse), gramsConsumed)
                            }
                            .buttonStyle(.borderedProminent)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Escolher insumo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar", role: .cancel) { onCancel() }
                }
            }
            .onAppear {
                // initialize stepper default and selection bounds
                selectionIndex = 0
                unitsToUse = 1
            }
        }
    }

    // MARK: - Helpers

    private func displayUnitQuantity(_ item: InventoryItem) -> String {
        if item.unitQuantity.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(item.unitQuantity)) g"
        } else {
            return String(format: "%.2f g", item.unitQuantity)
        }
    }

    private func displayStock(_ item: InventoryItem) -> String {
        if item.stockQuantity.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(item.stockQuantity))"
        } else {
            return String(format: "%.2f", item.stockQuantity)
        }
    }

    private func gramsPerUnit(for item: InventoryItem) -> Double {
        return item.unitQuantity > 0 ? item.unitQuantity : 0.0
    }

    private func estimatedGramsForSelection() -> Double {
        guard !candidates.isEmpty else { return 0 }
        let item = candidates[selectionIndex]
        return Double(unitsToUse) * gramsPerUnit(for: item)
    }

    private func maxUnitsForSelected() -> Int {
        guard !candidates.isEmpty else { return 1 }
        let item = candidates[selectionIndex]
        // If unitQuantity valid, compute minimal units needed to cover dosage, and allow up to stockQuantity
        let gramsPerUnit = gramsPerUnit(for: item)
        let neededUnits = gramsPerUnit > 0 ? Int(ceil(Double(dosageGrams) / gramsPerUnit)) : 1
        let maxStockUnits = Int(max(1, floor(item.stockQuantity)))
        // allow user to choose between 1 and max(maxStockUnits, neededUnits)
        return max( max(neededUnits, 1), maxStockUnits)
    }
}

// MARK: - Preview
#if DEBUG
import SwiftUI
struct InventoryPickerView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        let item = InventoryItem(context: context)
        item.id = UUID()
        item.name = "Cloro 1kg"
        item.unitPrice = 30.0
        item.unitQuantity = 1000.0
        item.stockQuantity = 5.0

        return InventoryPickerView(candidates: [item], dosageGrams: 150) { item, units, grams in
            print("selected", item.name ?? "", units, grams)
        } onCancel: {
            print("cancel")
        }
        .environment(\.managedObjectContext, context)
    }
}
#endif
