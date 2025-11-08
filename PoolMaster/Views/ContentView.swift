//
//  ContentView.swift
//  PoolMaster
//

import SwiftUI
import CoreData
import Charts
import CoreLocation
import UIKit
import Intents
import Foundation

// MARK: - WeatherCardView (card de clima no topo) — usa propriedades pm_... da extensão
private struct WeatherCardView: View {
    var snapshot: WeatherSnapshot?
    var placeholderLocation: String
    var onRefresh: () -> Void

    var body: some View {
        Button(action: onRefresh) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [Color.blue.opacity(0.3), Color.cyan.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)

                HStack {
                    VStack {
                        Image(systemName: weatherSymbolName(from: snapshot))
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.white)
                            .padding(.bottom, 6)
                        Spacer()
                    }
                    .frame(width: 120)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(snapshot?.pm_avgTempString ?? "--ºC")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundColor(.white)

                        Text(snapshot?.pm_conditionText.capitalized ?? "Carregando clima...")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))

                        Text("Água ~ \(snapshot?.pm_waterTempString ?? "--ºC")")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()
                }
                .padding()
            }
            .frame(maxWidth: .infinity, minHeight: 160)
        }
        .buttonStyle(.plain)
        .padding(.horizontal)
    }

    private func weatherSymbolName(from snapshot: WeatherSnapshot?) -> String {
        guard let s = snapshot else { return "cloud.fill" }

        if let icon = s.pm_iconString?.lowercased() {
            if icon.hasPrefix("01") { return "sun.max.fill" }
            if icon.hasPrefix("02") { return "cloud.sun.fill" }
            if icon.hasPrefix("03") || icon.hasPrefix("04") { return "cloud.fill" }
            if icon.hasPrefix("09") || icon.hasPrefix("10") { return "cloud.rain.fill" }
            if icon.hasPrefix("11") { return "cloud.bolt.rain.fill" }
            if icon.hasPrefix("13") { return "snow" }
            if icon.hasPrefix("50") { return "cloud.fog.fill" }
        }

        let cond = s.pm_conditionText.lowercased()
        if cond.contains("chuva") || cond.contains("rain") { return "cloud.rain.fill" }
        if cond.contains("trovo") || cond.contains("storm") { return "cloud.bolt.rain.fill" }
        if cond.contains("nublado") || cond.contains("cloud") { return "cloud.fill" }
        if cond.contains("claro") || cond.contains("sol") || cond.contains("clear") { return "sun.max.fill" }

        return "cloud.fill"
    }
}

// MARK: - Status Card
struct StatusCardView: View {
    var statusText: String
    var subtitle: String
    var icon: String
    var color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 56, height: 56)
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 22, weight: .semibold))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(statusText)
                        .font(.title3.weight(.semibold))
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding()
        }
        .frame(height: 84)
        .padding(.horizontal)
    }
}

// MARK: - ContentView principal
struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "createdAt", ascending: true)], animation: .default)
    private var pools: FetchedResults<Pool>

    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \InventoryItem.name, ascending: true)], animation: .default)
    private var inventoryItems: FetchedResults<InventoryItem>

    @State private var showingAddPool = false
    @State private var monthlyCost: Double = 0.0
    @State private var weatherSnapshot: WeatherSnapshot?
    @State private var isRefreshing = false
    @State private var showAddSiri = false
    @State private var siriActivity: NSUserActivity?
    @State private var nextTaskSummary: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.cyan.opacity(0.3), Color.blue.opacity(0.4)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        header

                        // 🌤️ Card de clima
                        WeatherCardView(
                            snapshot: weatherSnapshot,
                            placeholderLocation: pools.first?.locationName ?? "—"
                        ) {
                            Task { await loadWeatherForDashboard() }
                        }

                        if let firstPool = pools.first {
                            StatusCardView(
                                statusText: computeStatusText(for: firstPool),
                                subtitle: computeStatusSubtitle(for: firstPool),
                                icon: computeStatusIcon(for: firstPool),
                                color: computeStatusColor(for: firstPool)
                            )
                        } else {
                            StatusCardView(statusText: "Nenhuma piscina", subtitle: "Cadastre uma piscina para começar", icon: "drop.triangle", color: .gray)
                        }

                        HStack(spacing: 12) {
                            statusCard
                            nextTaskCardPlaceholder
                        }
                        .padding(.horizontal)

                        HStack(spacing: 12) {
                            temperatureCard
                            costsCard
                        }
                        .padding(.horizontal)

                        CostsHistorySection(monthlyCost: monthlyCost)
                            .padding(.horizontal)

                        poolsSection
                            .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("PoolMaster")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        NavigationLink(destination: InventoryView().environment(\.managedObjectContext, viewContext)) {
                            Image(systemName: "cube.box")
                        }
                        Button(action: { showingAddPool = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddPool) {
                PoolFormView()
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(isPresented: $showAddSiri) {
                if let activity = siriActivity {
                    AddSiriView(activity: activity)
                } else {
                    Text("Erro preparando Siri Shortcut")
                }
            }
            .task {
                await refreshDashboard()
                await loadWeatherForDashboard()
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Bem-vindo ao PoolMaster")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                Text("Gerencie limpeza, custos e tarefas automaticamente")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            Button { Task { await refreshDashboard() } } label: {
                VStack {
                    Text(weatherSnapshot?.pm_avgTempString ?? "--°")
                        .font(.headline)
                    Text(weatherSnapshot?.pm_conditionText ?? "—")
                        .font(.caption)
                }
                .foregroundColor(.white)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }

    // MARK: - Cards

    private var statusCard: some View {
        Group {
            if let firstPool = pools.first {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Status geral")
                        .font(.headline)
                    Text("Acesse suas tarefas ou gere o relatório PDF.")
                        .font(.body)
                        .foregroundColor(.secondary)

                    VStack(spacing: 10) {
                        NavigationLink(destination: TasksView(poolDTO: firstPool.toDTO()).environment(\.managedObjectContext, viewContext)) {
                            HStack {
                                Image(systemName: "list.bullet")
                                Text("Tarefas").font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.7))
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.blue.opacity(0.9)))
                            .foregroundColor(.white)
                        }

                        Button(action: { exportPDF() }) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Exportar PDF").font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.7))
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.teal.opacity(0.9)))
                            .foregroundColor(.white)
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 180)
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var nextTaskCardPlaceholder: some View {
        Group {
            if let firstPool = pools.first {
                NavigationLink(destination: TasksView(poolDTO: firstPool.toDTO()).environment(\.managedObjectContext, viewContext)) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Próxima tarefa")
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                if !nextTaskSummary.isEmpty {
                                    Text(nextTaskSummary)
                                        .font(.body)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                        .fixedSize(horizontal: false, vertical: true)
                                } else {
                                    Text("Abra a lista de tarefas para ver detalhes")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            Image(systemName: "clock")
                                .font(.title2)
                                .foregroundColor(.primary.opacity(0.85))
                        }

                        Spacer()
                    }
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 180)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                    )
                }
                .buttonStyle(.plain)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Próxima tarefa")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("Cadastre uma piscina para criar tarefas automaticamente.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity, minHeight: 180)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                )
            }
        }
    }

    private var temperatureCard: some View {
        Button {
            Task { await refreshDashboard() }
        } label: {
            VStack(spacing: 8) {
                Text("Temperatura da água")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.95))

                if let snap = weatherSnapshot {
                    Text("\(Int(round(snap.pm_estimatedWaterTemp)))ºC")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Ar: \(Int(round(snap.pm_temperatureValue)))º")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                } else {
                    Text("--ºC")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                    Text("Toque para atualizar")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.75))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 100)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.16))
                    .background(.thinMaterial)
            )
        }
        .buttonStyle(.plain)
    }

    private var costsCard: some View {
        VStack {
            Text("Custo mensal")
            Text("R$ \(String(format: "%.2f", monthlyCost))").font(.title2)
        }
        .frame(maxWidth: .infinity, minHeight: 100)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var poolsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Piscinas").font(.headline).padding(.leading, 4)
            ForEach(pools) { pool in
                HStack {
                    NavigationLink(destination: PoolDetailView(pool: pool).environment(\.managedObjectContext, viewContext)) {
                        VStack(alignment: .leading) {
                            Text(pool.name ?? "Piscina").font(.headline)
                            Text("\(Int(pool.volumeLiters)) L • \(pool.lining ?? "")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                }
                .padding(12)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Funções auxiliares
    private func refreshDashboard() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        if let first = pools.first {
            let dto = first.toDTO()
            let locationName = dto.locationName.trimmingCharacters(in: .whitespacesAndNewlines)
            print("refreshDashboard: tentando resolver localização '\(locationName)'")

            var coord: CLLocationCoordinate2D? = nil
            if !locationName.isEmpty {
                coord = await LocationResolver.shared.resolve(city: locationName)
                print("refreshDashboard: resolved coord -> \(String(describing: coord))")
            }

            // fallback temporário (descomente para testes)
            // coord = coord ?? CLLocationCoordinate2D(latitude: -23.55052, longitude: -46.633308)

            if let coord = coord {
                do {
                    let snap = try await OpenWeatherService().fetch(lat: coord.latitude, lon: coord.longitude)
                    print("🌐 Dados recebidos (refreshDashboard):", snap)
                    await MainActor.run { weatherSnapshot = snap }
                } catch {
                    print("Erro Weather: \(error)")
                    await MainActor.run { weatherSnapshot = nil }
                }
            } else {
                print("refreshDashboard: coord nil — não foi possível resolver localização")
                await MainActor.run { weatherSnapshot = nil }
            }
        }

        monthlyCost = InventoryHelpers.estimatedMonthlyCost(items: inventoryItems)

        // Atualiza próxima tarefa com base no ScheduledService (assíncrono)
        if let first = pools.first {
            let dto = first.toDTO()
            Task {
                let generated = await ScheduledService.shared.generateSchedule(for: dto, weather: weatherSnapshot)
                await MainActor.run {
                    if let next = generated.sorted(by: { $0.date < $1.date }).first {
                        let dateStr = DateFormatter.localizedString(from: next.date, dateStyle: .short, timeStyle: .short)
                        self.nextTaskSummary = "\(next.title) — \(dateStr)"
                    } else {
                        self.nextTaskSummary = ""
                    }
                }
            }
        }
    }

    private func exportPDF() {
        guard let first = pools.first else { return }
        let dto = first.toDTO()
        let entries = fetchEntries(for: dto)
        let data = PDFExportService.shared.exportMaintenanceReport(pool: dto, entries: entries)
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("Relatorio-\(dto.name).pdf")
        do {
            try data.write(to: tmp)
            presentShareSheet(url: tmp)
        } catch {
            print("Erro escrever PDF: \(error)")
        }
    }

    private func fetchEntries(for pool: PoolDTO) -> [MaintenanceEntryDTO] {
        let req: NSFetchRequest<MaintenanceEntry> = MaintenanceEntry.fetchRequest()
        req.predicate = NSPredicate(format: "poolId == %@", pool.id as CVarArg)
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        do {
            return try viewContext.fetch(req).map { $0.toDTO() }
        } catch {
            print("Erro fetch entries: \(error)")
            return []
        }
    }

    private func presentShareSheet(url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let root = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?.rootViewController {
            root.present(activityVC, animated: true)
        } else {
            print("Não encontrou view controller para apresentar share sheet.")
        }
    }

    private func loadWeatherForDashboard() async {
        guard let first = pools.first else {
            await MainActor.run { weatherSnapshot = nil }
            return
        }

        let locationName = first.locationName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        print("ContentView.loadWeatherForDashboard: tentando resolver '\(locationName)'")
        var coord: CLLocationCoordinate2D? = nil
        if !locationName.isEmpty {
            coord = await LocationResolver.shared.resolve(city: locationName)
            print("ContentView.loadWeatherForDashboard: coord -> \(String(describing: coord))")
        }

        // fallback para testes (opcional)
        // coord = coord ?? CLLocationCoordinate2D(latitude: -23.55052, longitude: -46.633308)

        guard let coord = coord else {
            await MainActor.run { weatherSnapshot = nil }
            return
        }

        do {
            let snap = try await OpenWeatherService().fetch(lat: coord.latitude, lon: coord.longitude)
            print("🌐 Dados recebidos (ContentView):", snap)
            await MainActor.run { weatherSnapshot = snap }
        } catch {
            print("Erro Weather (ContentView): \(error)")
            await MainActor.run { weatherSnapshot = nil }
        }
    }

    private func computeStatusText(for pool: Pool) -> String {
        let req: NSFetchRequest<MaintenanceEntry> = MaintenanceEntry.fetchRequest()
        req.predicate = NSPredicate(format: "poolId == %@", (pool.id ?? UUID()) as CVarArg)
        req.fetchLimit = 1
        if let last = try? viewContext.fetch(req).first, let date = last.date {
            let days = Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
            if days > 14 { return "Precisa de manutenção" }
            if days > 7 { return "Verificar pH" }
            return "Tudo limpo!"
        } else {
            return "Sem histórico"
        }
    }

    private func computeStatusSubtitle(for pool: Pool) -> String {
        let req: NSFetchRequest<MaintenanceEntry> = MaintenanceEntry.fetchRequest()
        req.predicate = NSPredicate(format: "poolId == %@", (pool.id ?? UUID()) as CVarArg)
        req.fetchLimit = 1
        if let last = try? viewContext.fetch(req).first, let date = last.date {
            return "Última manutenção: \(DateFormatter.localizedString(from: date, dateStyle: .short, timeStyle: .none))"
        } else {
            return "Nenhuma manutenção registrada"
        }
    }

    private func computeStatusIcon(for pool: Pool) -> String {
        let text = computeStatusText(for: pool)
        if text.contains("Precisa") { return "exclamationmark.triangle.fill" }
        if text.contains("pH") { return "thermometer.medium" }
        return "sparkles"
    }

    private func computeStatusColor(for pool: Pool) -> Color {
        let text = computeStatusText(for: pool)
        if text.contains("Precisa") { return .red }
        if text.contains("pH") { return .orange }
        return .green
    }
}

// MARK: - Extensão segura para WeatherSnapshot (usa prefixo pm_ para evitar conflitos)
extension WeatherSnapshot {
    // tenta obter numeric temperature a partir de vários possíveis nomes
    var pm_temperatureValue: Double {
        if let v = mirrorDouble(named: "temperature") { return v }
        if let v = mirrorDouble(named: "temp") { return v }
        if let v = mirrorDouble(named: "temp_c") { return v }
        return 0
    }

    // string formatada para exibição do ar (ex: "24ºC")
    var pm_avgTempString: String {
        "\(Int(round(pm_temperatureValue)))ºC"
    }

    // estimated water temp numeric
    var pm_estimatedWaterTemp: Double {
        if let v = mirrorDouble(named: "estimatedWaterTemp") { return v }
        if let v = mirrorDouble(named: "waterTemp") { return v }
        if let v = mirrorDouble(named: "water_temperature") { return v }
        // fallback heurístico
        return pm_temperatureValue * 0.9
    }

    var pm_waterTempString: String {
        "\(Int(round(pm_estimatedWaterTemp)))ºC"
    }

    // condição textual
    var pm_conditionText: String {
        if let s = mirrorString(named: "conditionText") { return s }
        if let s = mirrorString(named: "condition") { return s }
        if let s = mirrorString(named: "description") { return s }
        if let s = mirrorStringFromWeatherArray(keys: ["description","main"]) { return s }
        return ""
    }

    // ícone do tipo OpenWeather (ex: "01d"), se presente
    var pm_iconString: String? {
        if let s = mirrorString(named: "icon") { return s }
        if let s = mirrorString(named: "iconName") { return s }
        if let s = mirrorStringFromWeatherArray(keys: ["icon"]) { return s }
        return nil
    }

    // MARK: - Mirror helpers
    private func mirrorString(named key: String) -> String? {
        let m = Mirror(reflecting: self)
        return m.children.first(where: { $0.label?.lowercased() == key.lowercased() })?.value as? String
    }

    private func mirrorDouble(named key: String) -> Double? {
        let m = Mirror(reflecting: self)
        if let v = m.children.first(where: { $0.label?.lowercased() == key.lowercased() })?.value as? Double { return v }
        if let v = m.children.first(where: { $0.label?.lowercased() == key.lowercased() })?.value as? Float { return Double(v) }
        return nil
    }

    private func mirrorStringFromWeatherArray(keys: [String]) -> String? {
        let m = Mirror(reflecting: self)

        // Encontrar qualquer propriedade cujo nome contenha "weather"
        if let weatherAny = m.children.first(where: { ($0.label ?? "").lowercased().contains("weather") })?.value {
            let weatherMirror = Mirror(reflecting: weatherAny)

            for child in weatherMirror.children {
                let c = Mirror(reflecting: child.value)

                for k in keys {
                    // ✅ evita Bool? no predicate usando == true
                    if let v = c.children.first(where: { ($0.label?.lowercased().contains(k.lowercased())) == true })?.value as? String {
                        return v
                    }
                }
            }
        }
        return nil
    }
}
