import SwiftUI
import CoreData
import Intents

struct PoolDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) var dismiss

    var pool: Pool

    @State private var entries: [MaintenanceEntryDTO] = []
    @State private var showAddSiri = false
    @State private var siriActivity: NSUserActivity?

    var body: some View {
        NavigationStack {
            VStack {
                VStack(alignment: .leading) {
                    Text(pool.name ?? "Piscina").font(.largeTitle.bold())
                    HStack {
                        Text("\(Int(pool.volumeLiters)) L")
                        Text("•")
                        Text(pool.lining ?? "")
                        Text("•")
                        Text(pool.treatment ?? "")
                    }.font(.subheadline).foregroundColor(.secondary)
                }
                .padding()

                List {
                    Section("Histórico") {
                        ForEach(entries) { e in
                            VStack(alignment: .leading) {
                                Text(e.task).bold()
                                Text(e.notes ?? "").font(.caption)
                                HStack {
                                    Text(DateFormatter.localizedString(from: e.date, dateStyle: .short, timeStyle: .none))
                                    Spacer()
                                    if let c = e.cost { Text("R$ \(String(format: "%.2f", c))") }
                                }
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            }.padding(.vertical, 6)
                        }
                    }
                }

                Spacer()
            }
            .navigationTitle("Detalhes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Button("Fechar") { dismiss() }
                        Button(action: donateStatusShortcut) {
                            Image(systemName: "suit.heart")
                        }
                        Button(action: { prepareAndShowSiri() }) {
                            Image(systemName: "mic.circle")
                        }
                    }
                }
            }
            .onAppear {
                entries = fetchEntries()
            }
            .sheet(isPresented: $showAddSiri) {
                if let activity = siriActivity {
                    AddSiriView(activity: activity)
                } else {
                    Text("Erro preparando Siri Shortcut")
                }
            }
        }
    }

    private func fetchEntries() -> [MaintenanceEntryDTO] {
        let req: NSFetchRequest<MaintenanceEntry> = MaintenanceEntry.fetchRequest()
        req.predicate = NSPredicate(format: "poolId == %@", pool.id as CVarArg? ?? UUID() as CVarArg)
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        do {
            let result = try viewContext.fetch(req)
            return result.map { $0.toDTO() }
        } catch {
            print("Erro fetch entries: \(error)")
            return []
        }
    }

    // donate a lightweight NSUserActivity (for suggestions & prediction)
    private func donateStatusShortcut() {
        let activity = NSUserActivity(activityType: "com.poolmaster.checkStatus")
        activity.title = "Verificar status da piscina \(pool.name ?? "")"
        activity.userInfo = ["poolId": (pool.id ?? UUID()).uuidString]
        activity.isEligibleForSearch = true
        activity.isEligibleForPrediction = true
        activity.persistentIdentifier = NSUserActivityPersistentIdentifier(pool.id?.uuidString ?? UUID().uuidString)
        activity.suggestedInvocationPhrase = "Verificar status da piscina"
        activity.becomeCurrent()
    }

    // Prepares an NSUserActivity and shows the Add to Siri UI
    private func prepareAndShowSiri() {
        let activity = NSUserActivity(activityType: "com.poolmaster.checkStatus.voice")
        activity.title = "Verificar status da piscina \(pool.name ?? "")"
        activity.userInfo = ["poolId": (pool.id ?? UUID()).uuidString]
        activity.isEligibleForSearch = true
        activity.isEligibleForPrediction = true
        activity.persistentIdentifier = NSUserActivityPersistentIdentifier(pool.id?.uuidString ?? UUID().uuidString)
        activity.suggestedInvocationPhrase = "Verificar status da piscina \(pool.name ?? "")"
        siriActivity = activity
        showAddSiri = true
    }
}
