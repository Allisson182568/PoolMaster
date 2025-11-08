// CostEntryView.swift
import SwiftUI

/// View simples para inserir o custo da tarefa antes de confirmar.
/// Uso esperado:
/// CostEntryView(taskTitle: "Adicionar cloro", onConfirm: { cost in ... }, onCancel: { ... })
struct CostEntryView: View {
    let taskTitle: String
    let onConfirm: (Double?) -> Void
    let onCancel: () -> Void

    @State private var costText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Custo da tarefa")) {
                    TextField("R$ 0,00", text: $costText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.leading)
                }

                Section {
                    HStack {
                        Spacer()
                        Button("Confirmar") {
                            let cleaned = costText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
                            let cost = Double(cleaned)
                            onConfirm(cost)
                        }
                        .keyboardShortcut(.defaultAction)
                        Spacer()
                    }
                }
            }
            .navigationTitle(taskTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar", role: .cancel) { onCancel() }
                }
            }
        }
    }
}

// Preview
#if DEBUG
struct CostEntryView_Previews: PreviewProvider {
    static var previews: some View {
        CostEntryView(taskTitle: "Adicionar cloro") { cost in
            print("Confirm cost:", cost ?? 0)
        } onCancel: {
            print("Cancel")
        }
    }
}
#endif
