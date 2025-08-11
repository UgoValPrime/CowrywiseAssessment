//
//  CurrencySelectorDelegate.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

/// Protocol for receiving callbacks when a currency is selected in the currency selector UI.

/// A protocol that defines the delegate methods for currency selection.
/// Implementers of this protocol are notified when a user selects a currency from the currency selector UI.
protocol CurrencySelectorDelegate: AnyObject {
    /// Called when a currency is selected by the user.
    /// - Parameter currency: The selected currency data containing relevant information such as flag and currency code.
    func didSelectCurrency(_ currency: CurrencyFlagData)
}

