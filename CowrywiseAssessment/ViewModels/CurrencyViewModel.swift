//
//  CurrencyConverterViewModel.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import Foundation
import SwiftyJSON
import PromiseKit
import RealmSwift

class CurrencyConverterViewModel: CurrencyViewModelProtocol {
    var currencies: [CurrencyFlagData] = []
    private let rateService = CurrencyRateService() // assumes you have this from earlier steps
    private let dataSource = RealmCurrencyDataSource()
    private let localDataSource = LocalCurrencyDataSource()

    func loadCurrencies() {
        dataSource.seedIfNeeded(with: localDataSource.fetchCurrencies())
        currencies = dataSource.fetchCurrencies()
    }

    func fetchConversionRate(base: String, symbol: String, completion: @escaping (Double?) -> Void) {
        rateService.fetchRates(base: "EUR", symbols: [base, symbol])
            .done { (json: JSON) in
                print("[fetchConversionRate] Received JSON: \(json)")
                let rateBase = base == "EUR" ? 1.0 : json["rates"][base].double
                let rateSymbol = symbol == "EUR" ? 1.0 : json["rates"][symbol].double
                var rate: Double? = nil
                if base == "EUR" {
                    rate = rateSymbol
                } else if symbol == "EUR" {
                    rate = rateBase.map { 1.0 / $0 }
                } else if let rBase = rateBase, let rSymbol = rateSymbol {
                    rate = rSymbol / rBase
                }
                print("[fetchConversionRate] Calculated rate from \(base) to \(symbol): \(String(describing: rate))")
                if rate == nil {
                    print("[fetchConversionRate] WARNING: Could not compute rate for \(base)->\(symbol)")
                }
                completion(rate)
            }
            .catch { error in
                print("[fetchConversionRate] Rate fetch error: \(error)")
                completion(nil)
            }
    }

    /// Converts an amount from one currency to another and provides formatted result and code.
    func convertAmount(amount: Double, base: String, symbol: String, completion: @escaping (String, String) -> Void) {
        fetchConversionRate(base: base, symbol: symbol) { rate in
            guard let rate = rate else {
                completion("Error", symbol)
                return
            }
            let result = rate * amount
            let formatted = String(format: "%.6f", result)
            completion(formatted, symbol)
        }
    }
    // The rest of the ViewModel remains unchanged
}
