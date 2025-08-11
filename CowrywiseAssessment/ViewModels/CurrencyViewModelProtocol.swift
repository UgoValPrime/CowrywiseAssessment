//CurrencyObject.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

protocol CurrencyViewModelProtocol {
    var currencies: [CurrencyFlagData] { get }
    func loadCurrencies()
    func fetchConversionRate(base: String, symbol: String, completion: @escaping (Double?) -> Void)
}
