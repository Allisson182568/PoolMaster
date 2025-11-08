//
//  PoolHelpers.swift
//  PoolMaster
//
//  Created by Allisson dantas on 07/11/25.
//

import Foundation
import Foundation
import CoreData

func createPool(context: NSManagedObjectContext,
                name: String,
                volumeLiters: Double,
                lining: String,
                treatment: String,
                locationName: String,
                weeklyUsage: Int) {
    let pool = Pool(context: context)
    pool.id = UUID()
    pool.name = name
    pool.volumeLiters = volumeLiters
    pool.lining = lining
    pool.treatment = treatment
    pool.locationName = locationName
    pool.weeklyUsage = Int16(weeklyUsage)
    pool.createdAt = Date()
    do {
        try context.save()
    } catch {
        print("Erro ao salvar pool: \(error)")
    }
}

func fetchPools(context: NSManagedObjectContext) -> [Pool] {
    let req: NSFetchRequest<Pool> = Pool.fetchRequest()
    req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
    do {
        return try context.fetch(req)
    } catch {
        print("Erro fetch pools: \(error)")
        return []
    }
}
