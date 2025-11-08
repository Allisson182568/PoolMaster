//
//  PoolFormView 2.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI
import CoreData

struct PoolFormView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var volume = ""
    @State private var lining = "vinil"
    @State private var treatment = "cloro"
    @State private var locationName = ""
    @State private var weeklyUsage = 3

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Dados da piscina")) {
                    TextField("Nome (ex: Casa)", text: $name)
                    TextField("Volume (litros)", text: $volume)
                        .keyboardType(.decimalPad)
                    Picker("Revestimento", selection: $lining) {
                        Text("vinil").tag("vinil")
                        Text("azulejo").tag("azulejo")
                        Text("fibra").tag("fibra")
                        Text("concreto").tag("concreto")
                        Text("outro").tag("outro")
                    }
                    Picker("Tratamento", selection: $treatment) {
                        Text("cloro").tag("cloro")
                        Text("ozônio").tag("ozonio")
                        Text("sal").tag("sal")
                        Text("outro").tag("outro")
                    }
                    TextField("Localização (cidade)", text: $locationName)
                    Stepper("Uso semanal: \(weeklyUsage) vezes", value: $weeklyUsage, in: 0...14)
                }

                Section {
                    Button(action: savePool) {
                        Text("Salvar")
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || Double(volume) == nil)
                }
            }
            .navigationTitle("Cadastrar piscina")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fechar") { dismiss() } } }
        }
    }

    private func savePool() {
        let pool = Pool(context: viewContext)
        pool.id = UUID()
        pool.name = name.trimmingCharacters(in: .whitespaces)
        pool.volumeLiters = Double(volume) ?? 0
        pool.lining = lining
        pool.treatment = treatment
        pool.locationName = locationName
        pool.weeklyUsage = Int16(weeklyUsage)
        pool.createdAt = Date()
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Erro ao salvar pool: \(error.localizedDescription)")
        }
    }
}