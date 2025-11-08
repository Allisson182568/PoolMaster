//
//  InventoryFormView.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI
import CoreData

struct InventoryFormView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) var dismiss

    @Binding var itemToEdit: InventoryItem? // if nil -> create new

    @State private var name: String = ""
    @State private var unitQuantity: String = "" // string to allow decimal keyboard
    @State private var unitPrice: String = ""
    @State private var stockQuantity: String = ""

    @State private var isInitialized = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Informações") {
                    TextField("Nome do produto", text: $name)
                    TextField("Quantidade por unidade (ex: 1000 para 1kg em g)", text: $unitQuantity)
                        .keyboardType(.decimalPad)
                    TextField("Preço por unidade (R$)", text: $unitPrice)
                        .keyboardType(.decimalPad)
                    TextField("Quantidade em estoque (unidades)", text: $stockQuantity)
                        .keyboardType(.decimalPad)
                }
                Section {
                    Button(action: save) {
                        Text(itemToEdit == nil ? "Adicionar" : "Salvar alterações")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!isValid)
                }
            }
            .navigationTitle(itemToEdit == nil ? "Novo insumo" : "Editar insumo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
            }
            .onAppear {
                if !isInitialized {
                    initialize()
                    isInitialized = true
                }
            }
        }
    }

    private var isValid: Bool {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              Double(unitQuantity) != nil,
              Double(unitPrice) != nil,
              Double(stockQuantity) != nil else { return false }
        return true
    }

    private func initialize() {
        if let item = itemToEdit {
            name = item.name ?? ""
            unitQuantity = String(format: "%g", item.unitQuantity)
            unitPrice = String(format: "%g", item.unitPrice)
            stockQuantity = String(format: "%g", item.stockQuantity)
        }
    }

    private func save() {
        let uq = Double(unitQuantity) ?? 0
        let up = Double(unitPrice) ?? 0
        let sq = Double(stockQuantity) ?? 0

        if let editing = itemToEdit {
            editing.name = name.trimmingCharacters(in: .whitespaces)
            editing.unitQuantity = uq
            editing.unitPrice = up
            editing.stockQuantity = sq
        } else {
            let newItem = InventoryItem(context: viewContext)
            newItem.id = UUID()
            newItem.name = name.trimmingCharacters(in: .whitespaces)
            newItem.unitQuantity = uq
            newItem.unitPrice = up
            newItem.stockQuantity = sq
        }

        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Erro ao salvar insumo: \(error)")
        }
    }
}