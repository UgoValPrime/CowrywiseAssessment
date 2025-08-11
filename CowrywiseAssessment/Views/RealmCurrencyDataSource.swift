///
///  RealmCurrencyDataSource.swift
///  CowrywiseAssessment
///
///  Created by GIGL-IT on 05/08/2025.
///
///  This file implements the `RealmCurrencyDataSource` class, which conforms to
///  `CurrencyDataSourceProtocol` and provides persistent storage and retrieval of
///  currency data using the Realm database. This data source is used for caching
///  currencies locally to improve app performance and enable offline access.
///
///  The class includes methods to fetch currencies and seed the database from a
///  list of currencies, typically sourced from a local JSON file or remote service.
///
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

