// TasksView.swift
import SwiftUI
import CoreData

/// TasksView resiliente — gera tarefas, faz logs e usa fallback de mock se necessário.
struct TasksView: View {
    @Environment(\.managedObjectContext) private var viewContext
    var poolDTO: PoolDTO

    @State private var tasks: [ScheduledTask] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showDebug = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color.cyan.opacity(0.25), Color.blue.opacity(0.35)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

                VStack {
                    // Header simples com infos do pool
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Piscina: \(poolDTO.name)")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("Local: \(poolDTO.locationName ?? "—") • Uso/semana: \(poolDTO.weeklyUsage)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    Divider().background(Color.white.opacity(0.06)).padding(.vertical, 8)

                    if isLoading {
                        Spacer()
                        ProgressView("Carregando tarefas...")
                            .foregroundColor(.white)
                        Spacer()
                    } else if let err = errorMessage {
                        Spacer()
                        Text("Erro: \(err)")
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding()
                        Button("Tentar novamente") { Task { await loadTasks(forceRegenerate: true) } }
                            .buttonStyle(.borderedProminent)
                        Spacer()
                    } else if tasks.isEmpty {
                        Spacer()
                        Text("Nenhuma tarefa encontrada.")
                            .foregroundColor(.white)
                            .font(.headline)
                        Button("Gerar tarefas (forçar)") { Task { await loadTasks(forceRegenerate: true) } }
                            .buttonStyle(.borderedProminent)
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(tasks) { t in
                                    TaskRow(task: t, onToggleDone: { toggleDone(t) })
                                        .padding(.horizontal)
                                }
                            }
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .navigationTitle("Tarefas")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showDebug.toggle()
                    } label: {
                        Image(systemName: "ladybug")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Button {
                            Task { await loadTasks(forceRegenerate: true) }
                        } label: { Image(systemName: "arrow.clockwise") }

                        Button {
                            // imprime detalhes do poolDTO para debug rápido
                            print("DEBUG poolDTO:", dumpPoolDTO(poolDTO))
                        } label: { Image(systemName: "info.circle") }
                    }
                }
            }
            .task { await loadTasks() }
            .sheet(isPresented: $showDebug) {
                DebugView(poolDTO: poolDTO, tasks: tasks)
            }
        }
    }

    // MARK: - Load / generate tasks (com fallback e logs)
    private func loadTasks(forceRegenerate: Bool = false) async {
        await MainActor.run { isLoading = true; errorMessage = nil }
        defer { Task { @MainActor in isLoading = false } }

        print("TasksView.loadTasks() called — forceRegenerate=\(forceRegenerate)")
        print("PoolDTO (incoming):", dumpPoolDTO(poolDTO))

        do {
            let generated = await ScheduledService.shared.generateSchedule(for: poolDTO, weather: nil)
            print("ScheduledService returned \(generated.count) tasks")

            if generated.isEmpty {
                if forceRegenerate {
                    print("Gerando fallback porque não houve tarefas do serviço...")
                    let fallback = makeFallbackTasks(for: poolDTO)
                    await MainActor.run { self.tasks = fallback }
                } else {
                    await MainActor.run { self.tasks = [] }
                }
            } else {
                await MainActor.run { self.tasks = generated }
            }
        } catch {
            print("Erro ao gerar cronograma:", error)
            await MainActor.run { self.errorMessage = error.localizedDescription; self.tasks = [] }
        }
    }

    // MARK: - Helpers

    private func toggleDone(_ task: ScheduledTask) {
        guard let i = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[i].isDone.toggle()
        print("Tarefa toggled:", tasks[i].title, "isDone=", tasks[i].isDone)
    }

    private func makeFallbackTasks(for pool: PoolDTO) -> [ScheduledTask] {
        let now = Date()
        return [
            ScheduledTask(
                id: UUID(),
                poolId: pool.id,
                date: Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now,
                title: "Escovação",
                details: "Escovar paredes e bordas",
                recommendedAction: "Escovar 10 min",
                priority: 2,
                isDone: false
            ),
            ScheduledTask(
                id: UUID(),
                poolId: pool.id,
                date: Calendar.current.date(byAdding: .day, value: 2, to: now) ?? now,
                title: "Limpeza do filtro",
                details: "Retirar cartucho e lavar",
                recommendedAction: "Lavar com mangueira",
                priority: 2,
                isDone: false
            ),
            ScheduledTask(
                id: UUID(),
                poolId: pool.id,
                date: Calendar.current.date(byAdding: .day, value: 3, to: now) ?? now,
                title: "Medir pH",
                details: "Medição com kit",
                recommendedAction: "Ajustar se fora do intervalo",
                priority: 1,
                isDone: false
            )
        ]
    }

    private func dumpPoolDTO(_ p: PoolDTO) -> String {
        """
        id: \(p.id)
        name: \(p.name)
        volume: \(p.volumeLiters)
        lining: \(p.lining ?? "-")
        treatment: \(p.treatment ?? "-")
        location: \(p.locationName ?? "-")
        weeklyUsage: \(p.weeklyUsage)
        createdAt: \(p.createdAt)
        """
    }
}

// MARK: - TaskRow
private struct TaskRow: View {
    var task: ScheduledTask
    var onToggleDone: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggleDone) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isDone ? .green : .white)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.headline)
                    .foregroundColor(.white)

                if let details = task.details, !details.isEmpty {
                    Text(details)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                }

                // data com fallback seguro
                let safeDate = task.date
                Text(DateFormatter.localizedString(from: safeDate, dateStyle: .medium, timeStyle: .short))
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Debug sheet view
private struct DebugView: View {
    var poolDTO: PoolDTO
    var tasks: [ScheduledTask]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("PoolDTO").font(.headline)
                    Text(poolDump()).font(.system(.body, design: .monospaced)).padding(.bottom)

                    Text("Tasks (\(tasks.count))").font(.headline)
                    ForEach(tasks) { t in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(t.title).bold()
                            Text("Date: \(t.date.description)")
                            Text("Done: \(t.isDone)")
                        }
                        .padding(.vertical, 6)
                        Divider()
                    }
                }
                .padding()
            }
            .navigationTitle("Debug")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }

    private func poolDump() -> String {
        """
        id: \(poolDTO.id)
        name: \(poolDTO.name)
        location: \(poolDTO.locationName ?? "-")
        volume: \(poolDTO.volumeLiters)
        weeklyUsage: \(poolDTO.weeklyUsage)
        """
    }
}
