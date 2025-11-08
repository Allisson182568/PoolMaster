//
//  PDFExportService.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//


import Foundation
import UIKit

final class PDFExportService {
    static let shared = PDFExportService()

    func exportMaintenanceReport(pool: PoolDTO, entries: [MaintenanceEntryDTO]) -> Data {
        let pdfMeta: [String: Any] = [
            kCGPDFContextTitle as String: "Relatório - \(pool.name)",
            kCGPDFContextAuthor as String: "PoolMaster"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMeta

        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let title = "Relatório de Manutenção — \(pool.name)"
            let titleAttrs = [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 20, weight: .bold)]
            title.draw(at: CGPoint(x: 20, y: 20), withAttributes: titleAttrs)

            var y: CGFloat = 60
            let normal = [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 12)]
            for entry in entries {
                let costText = entry.cost != nil ? "R$ \(String(format: "%.2f", entry.cost!))" : ""
                let line = "\(DateFormatter.localizedString(from: entry.date, dateStyle: .short, timeStyle: .none)) — \(entry.task) \(costText)\n\(entry.notes ?? "")"
                let attr = NSAttributedString(string: line, attributes: normal)
                attr.draw(at: CGPoint(x: 20, y: y))
                y += 44
                if y > pageRect.height - 60 {
                    ctx.beginPage()
                    y = 20
                }
            }
        }
        return data
    }
}