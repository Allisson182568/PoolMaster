//
//  MonthlyCostPoint.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI
import Charts

struct MonthlyCostPoint: Identifiable {
    var id = UUID()
    var month: Date
    var cost: Double
}

struct CostsChartView: View {
    var data: [MonthlyCostPoint]

    var body: some View {
        Chart(data) { point in
            LineMark(
                x: .value("Mês", point.month),
                y: .value("Custo", point.cost)
            )
            PointMark(x: .value("Mês", point.month), y: .value("Custo", point.cost))
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 4)) { _ in AxisGridLine(); AxisTick(); AxisValueLabel(format: .dateTime.month(.abbreviated))}
        }
        .chartYScale(domain: .automatic)
        .frame(height: 140)
        .padding(.vertical, 8)
    }
}