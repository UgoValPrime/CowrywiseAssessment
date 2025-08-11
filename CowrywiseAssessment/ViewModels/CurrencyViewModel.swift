//
//  CurrencyConverterViewModel.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

/// ViewModel responsible for loading, storing, and converting currencies.
///
/// Handles fetching conversion rates, seeding initial currency data, and converting amounts between currencies.

import Foundation
import SwiftyJSON
import PromiseKit
import RealmSwift

/// ViewModel responsible for loading, storing, and converting currencies.
///
/// Handles fetching conversion rates, seeding initial currency data, and converting amounts between currencies.
class CurrencyConverterViewModel: CurrencyViewModelProtocol {
    /// List of currencies with flag data for display.
    var currencies: [CurrencyFlagData] = []
    /// Service responsible for fetching currency exchange rates.
    private let rateService = CurrencyRateService() // assumes you have this from earlier steps
    /// Data source for currency information using Realm.
    private let dataSource = RealmCurrencyDataSource()
    /// Local data source providing static or bundled currency data.
    private let localDataSource = LocalCurrencyDataSource()

    /// Loads currencies into the data source if needed and updates the local currencies array.
    func loadCurrencies() {
        dataSource.seedIfNeeded(with: localDataSource.fetchCurrencies())
        currencies = dataSource.fetchCurrencies()
    }

    /// Fetches the conversion rate between a base and symbol currency.
    /// - Parameters:
    ///   - base: The base currency code (e.g., "USD").
    ///   - symbol: The target currency code (e.g., "NGN").
    ///   - completion: Closure called with the conversion rate, or nil if unavailable.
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

    /// Converts an amount from one currency to another, providing the formatted result and currency code.
    /// - Parameters:
    ///   - amount: The amount to convert.
    ///   - base: The base currency code.
    ///   - symbol: The target currency code.
    ///   - completion: Closure called with the formatted result and currency code string.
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
