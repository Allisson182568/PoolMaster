//
//  InventoryView.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI
import CoreData

struct InventoryView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \InventoryItem.name, ascending: true)],
        animation: .default)
    private var items: FetchedResults<InventoryItem>

    @State private var showingForm = false
    @State private var editingItem: InventoryItem? = nil
    @State private var showDeleteAlert = false
    @State private var itemToDelete: InventoryItem? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                summaryCard
                    .padding(.horizontal)

                List {
                    ForEach(items) { item in
                        InventoryRow(item: item, onEdit: {
                            editingItem = item
                            showingForm = true
                        }, onDelete: {
                            itemToDelete = item
                            showDeleteAlert = true
                        })
                    }
                    .onDelete(perform: deleteItems)
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Insumos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        editingItem = nil
                        showingForm = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingForm) {
                InventoryFormView(itemToEdit: $editingItem)
                    .environment(\.managedObjectContext, viewContext)
            }
            .alert("Excluir insumo?", isPresented: $showDeleteAlert, presenting: itemToDelete) { item in
                Button("Excluir", role: .destructive) {
                    if let it = itemToDelete { delete(item: it) }
                }
                Button("Cancelar", role: .cancel) {}
            } message: { item in
                Text("Deseja excluir '\(item.name ?? "—")'? Isso removerá o registro.")
            }
        }
    }

    // Summary card with totals
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Resumo dos insumos").font(.headline)
            HStack {
                VStack(alignment: .leading) {
                    Text("Valor total em estoque")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("R$ \(String(format: "%.2f", InventoryHelpers.totalStockValue(items: items)))")
                        .font(.title3.bold())
                }
                Spacer()
                VStack(alignment: .leading) {
                    Text("Custo mensal estimado")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("R$ \(String(format: "%.2f", InventoryHelpers.estimatedMonthlyCost(items: items)))")
                        .font(.title3.bold())
                }
            }
            Text("Estimativa usa taxa padrão (25% do conteúdo por mês). Ajuste no futuro conforme consumo real.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.top, 4)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func delete(item: InventoryItem) {
        withAnimation {
            viewContext.delete(item)
            do {
                try viewContext.save()
            } catch {
                print("Erro ao deletar item: \(error)")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        offsets.map { items[$0] }.forEach { viewContext.delete($0) }
        do {
            try viewContext.save()
        } catch {
            print("Erro ao deletar: \(error)")
        }
    }
}

struct InventoryRow: View {
    var item: InventoryItem
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.name ?? "—").bold()
                HStack {
                    Text("\(formattedQuantity(item.unitQuantity)) por unidade")
                    Text("•")
                    Text("Preço unitário R$ \(String(format: "%.2f", item.unitPrice))")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                Text("Estoque: \(String(format: "%.2f", item.stockQuantity)) unidades")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Menu {
                Button("Editar", action: onEdit)
                Button("Excluir", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title2)
            }
        }
        .padding(.vertical, 8)
    }

    func formattedQuantity(_ q: Double) -> String {
        if q.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", q)
        } else {
            return String(format: "%.2f", q)
        }
    }
}