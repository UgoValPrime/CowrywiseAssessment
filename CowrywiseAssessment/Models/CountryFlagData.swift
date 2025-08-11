//
//  CountryFlagData.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

/// This struct models currency and country information used throughout the app,
/// encapsulating details such as currency codes, names, associated countries,
/// country codes, and flag representations for display and selection purposes.

import Foundation

/// Represents the data structure for currency and country details,
/// including currency codes, names, country names, country codes,
/// and associated flag emojis or images.
/// Used primarily for displaying and selecting currencies and their corresponding flags.
struct CurrencyFlagData: Codable {
    /// The ISO currency code (e.g., "USD") representing the currency.
    let code: String?
    /// The full name of the currency (e.g., "United States Dollar").
    let name: String?
    /// The name of the country associated with the currency.
    let country: String?
    /// The ISO country code (e.g., "US") corresponding to the country.
    let countryCode: String?
    /// A string representing the country's flag, typically an emoji or image asset name.
    let flag: String?
}
