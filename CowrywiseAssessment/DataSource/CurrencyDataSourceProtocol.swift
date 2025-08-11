///
///  CurrencyDataSourceProtocol.swift
///  CowrywiseAssessment
///
///  Created by GIGL-IT on 05/08/2025.
///
///  This file declares the `CurrencyDataSourceProtocol`, which defines the interface
///  for retrieving currency and flag data. Implementations of this protocol provide
///  mechanisms for loading currency information from various sources, such as local
///  JSON files or persistent databases. This abstraction enables the app to switch
///  between different data backends seamlessly.
///
protocol CurrencyDataSourceProtocol {
    func fetchCurrencies() -> [CurrencyFlagData]
}
