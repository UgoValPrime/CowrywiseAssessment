//
//  RealmCurrencyDataSource.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import Foundation
import RealmSwift

class RealmCurrencyDataSource: CurrencyDataSourceProtocol {
    private let realm = try! Realm()
    
    func fetchCurrencies() -> [CurrencyFlagData] {
        let objects = realm.objects(CurrencyObject.self)
        return objects.map { $0.toCurrencyFlagData() }
    }
    
    // Optionally: method to populate Realm if it's empty
    func seedIfNeeded(with currencies: [CurrencyFlagData]) {
        let objects = realm.objects(CurrencyObject.self)
        guard objects.isEmpty else { return }
        let realmObjects = currencies.map(CurrencyObject.init(from:))
        try! realm.write {
            realm.add(realmObjects, update: .modified)
        }
    }
}
