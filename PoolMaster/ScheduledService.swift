//
//  ScheduledService.swift
//  PoolMaster
//
//  Serviço responsável por gerar o cronograma inteligente de limpeza e manutenção
//

import Foundation
import CoreData

// ScheduledTask.swift (ou no topo de ScheduledService.swift — substitua a definição antiga)
import Foundation

struct ScheduledTask: Identifiable, Hashable, Equatable {
    var id: UUID = UUID()
    var poolId: UUID
    var date: Date
    var title: String
    var details: String?
    /// Campo novo: texto com ação/recomendação (ex.: "Adicionar 50 g de cloro")
    var recommendedAction: String?
    var priority: Int // 1 high .. 5 low
    var isDone: Bool = false

    // Igualdade/hash baseada no id (suficiente para listas e animações)
    static func == (lhs: ScheduledTask, rhs: ScheduledTask) -> Bool {
        return lhs.id == rhs.id
    }
}

/// Serviço responsável por gerar cronogramas inteligentes com base em:
/// - Tipo de tratamento da piscina
/// - Temperatura e clima atual
/// - Frequência de uso
/// - Histórico de manutenções
actor ScheduledService {
    static let shared = ScheduledService()
    
    private let calendar = Calendar.current
    
    // Gera cronograma dinâmico com base em clima e uso
    func generateSchedule(for pool: PoolDTO,
                          weather: WeatherSnapshot?,
                          existingTasks: [ScheduledTask] = []) -> [ScheduledTask] {
        var tasks: [ScheduledTask] = []
        let today = Date()
        let poolId = pool.id
        let frequency = pool.weeklyUsage // Ex: número de dias por semana de uso
        
        // 🔹 Base de periodicidade (dias entre tarefas)
        let brushInterval = max(1, 7 / max(1, frequency))
        let vacuumInterval = max(2, 14 / max(1, frequency))
        let filterInterval = 7
        let phCheckInterval = 3
        
        // 🔹 Ajuste por clima (Weather Snapshot)
        var tempMultiplier = 1.0
        var skipDueRain = false
        
        if let weather = weather {
            let temp = weather.temperature
            if temp > 30 {
                tempMultiplier = 0.7 // calor → aumenta frequência (tarefas mais próximas)
            } else if temp < 22 {
                tempMultiplier = 1.3 // frio → reduz frequência
            }
            
            if weather.precipProbability > 0.5 {
                skipDueRain = true // chuva → pula aspiração
            }
        }
        
        // 🔹 Gerar tarefas da semana
        for dayOffset in 0..<14 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            
            // Escovação
            if dayOffset % Int(Double(brushInterval) * tempMultiplier) == 0 {
                tasks.append(ScheduledTask(
                    poolId: poolId,
                    date: date,
                    title: "Escovação das bordas",
                    details: "Use escova macia no revestimento da piscina.",
                    priority: 2
                ))
            }
            
            // Aspiração
            if !skipDueRain && dayOffset % Int(Double(vacuumInterval) * tempMultiplier) == 0 {
                tasks.append(ScheduledTask(
                    poolId: poolId,
                    date: date,
                    title: "Aspiração",
                    details: "Aspire o fundo para remover impurezas.",
                    priority: 1
                ))
            }
            
            // Limpeza do filtro
            if dayOffset % filterInterval == 0 {
                tasks.append(ScheduledTask(
                    poolId: poolId,
                    date: date,
                    title: "Limpeza do filtro",
                    details: "Retire e lave o filtro de areia ou cartucho.",
                    priority: 3
                ))
            }
            
            // Verificação do pH
            if dayOffset % Int(Double(phCheckInterval) * tempMultiplier) == 0 {
                tasks.append(ScheduledTask(
                    poolId: poolId,
                    date: date,
                    title: "Verificar pH e cloro",
                    details: "Verifique o pH (7.2–7.6) e adicione produtos se necessário.",
                    priority: 1
                ))
            }
            
            let cloroGrams = weather?.temperature ?? 26 > 30 ? "70 g" : "50 g"
            tasks.append(ScheduledTask(
                poolId: poolId,
                date: date,
                title: "Adição de cloro",
                details: "Adicionar cloro conforme necessidade.",
                recommendedAction: "Adicionar \(cloroGrams) de cloro granular.",
                priority: 1
            ))
        }
        
        
        
        // 🔹 Remover duplicatas por título + data (com chave hashável)
        struct TaskKey: Hashable {
            let date: Date
            let title: String
        }

        let uniqueTasks = Dictionary(grouping: tasks, by: { TaskKey(date: $0.date, title: $0.title) })
            .compactMap { $0.value.first }
            .sorted(by: { $0.date < $1.date })

        return uniqueTasks
    }
    
    // Marca uma tarefa como concluída
    func markTaskDone(_ task: ScheduledTask, in context: NSManagedObjectContext) {
        // Aqui você pode persistir no CoreData se desejar
        print("✅ Tarefa marcada como feita: \(task.title) em \(task.date.formatted())")
    }
    
    // Gera sugestão automática de economia
    func generateSmartTip(for weather: WeatherSnapshot?, usage: Int) -> String {
        guard let weather = weather else {
            return "Dica: mantenha a piscina coberta quando não estiver em uso para reduzir evaporação."
        }
        
        if weather.precipProbability > 0.5 {
            return "Chuva prevista — adie a aspiração para evitar desperdício de água."
        } else if weather.temperature > 30 {
            return "Temperaturas altas — aumente ligeiramente a dosagem de cloro."
        } else if usage < 2 {
            return "Baixo uso — reduza a frequência de filtragem para economizar energia."
        } else {
            return "Condições ideais! Mantenha o cronograma normal de manutenção."
        }
    }
}
