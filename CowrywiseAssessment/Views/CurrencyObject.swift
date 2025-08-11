//
//CurrencyObject.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import RealmSwift

class CurrencyObject: Object {
    @Persisted(primaryKey: true) var code: String
    @Persisted var name: String?
    @Persisted var country: String?
    @Persisted var countryCode: String?
    @Persisted var flag: String?
    
    // Convenience initializer for mapping
    convenience init(from data: CurrencyFlagData) {
        self.init()
        self.code = data.code ?? ""
        self.name = data.name
        self.country = data.country
        self.countryCode = data.countryCode
        self.flag = data.flag
    }
    
    func toCurrencyFlagData() -> CurrencyFlagData {
        .init(code: code, name: name, country: country, countryCode: countryCode, flag: flag)
    }
}
