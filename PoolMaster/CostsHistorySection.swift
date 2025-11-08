//
//  CostsHistorySection.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI

struct CostsHistorySection: View {
    var monthlyCost: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Custo mensal (últimos meses)").font(.headline)
            // gerar dados de exemplo a partir de monthlyCost
            CostsChartView(data: sampleCostPoints())
                .frame(height: 160)
                .padding(8)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func sampleCostPoints() -> [MonthlyCostPoint] {
        let cal = Calendar.current
        var points: [MonthlyCostPoint] = []
        // últimos 6 meses (inclui mês atual)
        for i in (0..<6).reversed() {
            if let d = cal.date(byAdding: .month, value: -i, to: Date()) {
                // simula pequenas variações
                let factor = 0.8 + Double(i) * 0.05
                points.append(MonthlyCostPoint(month: d, cost: max(0.0, monthlyCost * factor)))
            }
        }
        return points
    }
}