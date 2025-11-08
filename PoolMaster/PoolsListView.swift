//
//  PoolsList.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import SwiftUI

struct PoolsList: View {
    var pools: [PoolDTO]
    var onSelect: (PoolDTO) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Piscinas").font(.headline).padding(.bottom, 6)
            ForEach(pools) { p in
                Button(action: { onSelect(p) }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.name).bold()
                            Text("\(Int(p.volumeLiters)) L • \(p.lining.capitalized)").font(.caption)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
                }
            }

            if pools.isEmpty {
                Text("Nenhuma piscina cadastrada. Toque em + para criar.")
                    .foregroundColor(.secondary)
                    .padding(.top, 6)
            }
        }
    }
}