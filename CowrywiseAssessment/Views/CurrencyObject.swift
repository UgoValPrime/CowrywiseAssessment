//
//CurrencyObject.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import RealmSwift

/// A Realm model object representing currency and associated flag information.
/// This class is used to persist currency data including the currency code, 
/// name, country, country code, and flag in the Realm database.
class CurrencyObject: Object {
    /// The ISO currency code serving as the primary key.
    @Persisted(primaryKey: true) var code: String
    
    /// The name of the currency.
    @Persisted var name: String?
    
    /// The name of the country to which the currency belongs.
    @Persisted var country: String?
    
    /// The country code associated with the currency.
    @Persisted var countryCode: String?
    
    /// The flag emoji or symbol representing the country of the currency.
    @Persisted var flag: String?
    
    /// Convenience initializer for mapping data from a CurrencyFlagData instance to a CurrencyObject.
    /// - Parameter data: The CurrencyFlagData instance containing currency and flag information.
    convenience init(from data: CurrencyFlagData) {
        self.init()
        self.code = data.code ?? ""
        self.name = data.name
        self.country = data.country
        self.countryCode = data.countryCode
        self.flag = data.flag
    }
    
    /// Converts the CurrencyObject instance back into a CurrencyFlagData struct.
    /// - Returns: A CurrencyFlagData instance with the current stored currency and flag information.
    func toCurrencyFlagData() -> CurrencyFlagData {
        .init(code: code, name: name, country: country, countryCode: countryCode, flag: flag)
    }
}

