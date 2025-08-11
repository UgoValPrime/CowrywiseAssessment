//
//  LocalCurrencyDataSource.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//


import Foundation

class LocalCurrencyDataSource: CurrencyDataSourceProtocol {
    func fetchCurrencies() -> [CurrencyFlagData] {
        guard let url = Bundle.main.url(forResource: "currencies-with-flags", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("Error: Could not find or load currencies-with-flags.json")
            return []
        }
        do {
            let decoded = try JSONDecoder().decode([CurrencyFlagData].self, from: data)
            return decoded
        } catch {
            print("Error decoding JSON: \(error)")
            return []
        }
    }
}
