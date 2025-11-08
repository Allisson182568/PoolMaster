//
//  MeasurementsView.swift
//  PoolMaster
//
//  Popup moderno para registrar medições da água (pH, cloro, alcalinidade, temperatura, aspecto).
//

import SwiftUI
import CoreData

struct MeasurementsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let poolId: UUID
    /// Temperatura sugerida pelo serviço de clima (opcional). Se fornecida, usuário pode optar por usar.
    var suggestedWaterTemp: Double? = nil
    /// Chamado depois de salvar (para recarregar UI)
    var onSaved: (() -> Void)? = nil

    @State private var phText: String = ""
    @State private var chlorineText: String = ""
    @State private var alkalinityText: String = ""
    @State private var tempText: String = ""
    @State private var aspectSelection: WaterAspect = .cristalina
    @State private var useSuggestedTemp: Bool = true
    @State private var notes: String = ""

    @State private var showError: Bool = false
    @State private var errorMessage: String = ""

    enum WaterAspect: String, CaseIterable, Identifiable {
        case cristalina = "Cristalina"
        case turva = "Turva"
        case verde = "Verde"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Fundo translucido "liquid glass"
                LinearGradient(colors: [Color(.sRGB, red: 0.06, green: 0.20, blue: 0.27, opacity: 0.6),
                                        Color(.sRGB, red: 0.08, green: 0.24, blue: 0.33, opacity: 0.6)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                VStack(spacing: 18) {
                    Capsule()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 60, height: 6)
                        .padding(.top, 8)

                    Text("Registrar medições da água")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.top, 2)

                    Text("Preencha os valores medidos. Você pode usar a temperatura sugerida pelo app ou informar a medida do termômetro.")
                        .font(.footnote)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Card com inputs (glass)
                    VStack(spacing: 12) {
                        HStack {
                            Label("pH", systemImage: "aqi.medium")
                                .foregroundColor(.white)
                            Spacer()
                        }

                        HStack(spacing: 12) {
                            TextField("pH (ex: 7.2)", text: $phText)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Label("Cloro livre (ppm)", systemImage: "drop")
                                .foregroundColor(.white)
                            Spacer()
                        }
                        TextField("Cloro livre (ex: 1.8)", text: $chlorineText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)

                        HStack {
                            Label("Alcalinidade (ppm)", systemImage: "leaf")
                                .foregroundColor(.white)
                            Spacer()
                        }
                        TextField("Alcalinidade (ex: 100)", text: $alkalinityText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)

                        VStack(spacing: 8) {
                            HStack {
                                Label("Temperatura água (°C)", systemImage: "thermometer")
                                    .foregroundColor(.white)
                                Spacer()
                                if let s = suggestedWaterTemp {
                                    Text("Sug.: \(Int(round(s)))°C")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                            }

                            HStack(spacing: 12) {
                                Toggle(isOn: $useSuggestedTemp) {
                                    Text(useSuggestedTemp ? "Usar sugerida" : "Inserir manual")
                                        .foregroundColor(.white)
                                }
                                .toggleStyle(.switch)
                                .onChange(of: useSuggestedTemp) { new in
                                    if new, let s = suggestedWaterTemp {
                                        tempText = String(format: "%.0f", s)
                                    } else {
                                        tempText = ""
                                    }
                                }

                                if !useSuggestedTemp {
                                    TextField("Temperatura (ex: 24)", text: $tempText)
                                        .keyboardType(.decimalPad)
                                        .textFieldStyle(.roundedBorder)
                                } else {
                                    // show small hint
                                    Spacer()
                                }
                            }
                        }

                        // Aspecto
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Aspecto da água")
                                .foregroundColor(.white)
                            Picker("Aspecto", selection: $aspectSelection) {
                                ForEach(WaterAspect.allCases) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        // Observações
                        TextField("Notas (opcional)", text: $notes)
                            .textFieldStyle(.roundedBorder)

                    }
                    .padding()
                    .background(
                        // Liquid glass card
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.06), lineWidth: 0.5)
                            )
                    )
                    .padding(.horizontal)

                    Spacer()

                    // Buttons
                    HStack(spacing: 18) {
                        Button(action: { dismiss() }) {
                            Text("Cancelar")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.12)))
                                .foregroundColor(.white)
                        }

                        Button(action: saveMeasurements) {
                            Text("Salvar")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 12).fill(LinearGradient(colors: [Color.blue, Color.cyan], startPoint: .leading, endPoint: .trailing)))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                }
                .padding(.vertical)
            }
            .navigationBarHidden(true)
            .alert("Erro", isPresented: $showError, actions: {
                Button("OK", role: .cancel) {}
            }, message: {
                Text(errorMessage)
            })
            .onAppear {
                // prefill suggested temp if asked
                if useSuggestedTemp, let s = suggestedWaterTemp {
                    tempText = String(format: "%.0f", s)
                }
            }
        }
    }

    // MARK: - Save
    private func saveMeasurements() {
        // normaliza entradas (aceita vírgula)
        let phClean = phText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        let clClean = chlorineText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        let alkClean = alkalinityText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)
        let tmpClean = tempText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespacesAndNewlines)

        // valida pH (requerido)
        guard let phValue = Double(phClean), phValue > 0, phValue <= 14 else {
            showValidation("Informe um pH válido (ex: 7.2).")
            return
        }

        // cloro (opcional)
        var clValue: Double? = nil
        if !clClean.isEmpty {
            if let v = Double(clClean) { clValue = v }
            else { showValidation("Cloro inválido (use número, ex: 1.8)"); return }
        }

        // alcalinidade (opcional)
        var alkValue: Double? = nil
        if !alkClean.isEmpty {
            if let v = Double(alkClean) { alkValue = v }
            else { showValidation("Alcalinidade inválida (use número, ex: 100)"); return }
        }

        // temp (opcional)
        var tempValue: Double? = nil
        if !tmpClean.isEmpty {
            if let v = Double(tmpClean) { tempValue = v }
            else { showValidation("Temperatura inválida (use número, ex: 24)"); return }
        }

        // Persistir com compatibilidade (setValue) para seu modelo CoreData
        viewContext.perform {
            let entry = MaintenanceEntry(context: viewContext)
            entry.setValue(self.poolId, forKey: "poolId")
            entry.setValue(Date(), forKey: "date")
            entry.setValue(phValue, forKey: "ph")

            if let c = clValue { entry.setValue(c, forKey: "freeChlorine") }
            if let a = alkValue { entry.setValue(a, forKey: "alkalinity") }
            if let t = tempValue { entry.setValue(t, forKey: "waterTemp") }

            entry.setValue(self.aspectSelection.rawValue, forKey: "waterAspect")
            if !self.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                entry.setValue(self.notes.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "notes")
            }

            do {
                try viewContext.save()
                DispatchQueue.main.async {
                    self.dismiss()
                    self.onSaved?()
                }
            } catch {
                DispatchQueue.main.async {
                    self.showValidation("Erro ao salvar: \(error.localizedDescription)")
                }
            }
        }
    }

    private func showValidation(_ msg: String) {
        errorMessage = msg
        showError = true
    }
}

// MARK: - Preview
#if DEBUG
struct MeasurementsView_Previews: PreviewProvider {
    static var previews: some View {
        MeasurementsView(poolId: UUID(), suggestedWaterTemp: 24) {
            print("Saved callback")
        }
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
        .preferredColorScheme(.dark)
    }
}
#endif