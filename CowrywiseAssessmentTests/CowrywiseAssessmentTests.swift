// CowrywiseAssessmentTests.swift

import XCTest
import Foundation
import SwiftyJSON
import PromiseKit
@testable import CowrywiseAssessment

// Mock service for completeness
final class MockCurrencyRateService {
    let mockRate: Double
    init(rate: Double) { self.mockRate = rate }
    func fetchRates(base: String, symbols: [String]) -> Promise<JSON> {
        let json = JSON(["rates": [symbols.first ?? "": mockRate]])
        return Promise.value(json)
    }
}

// Subclass that forces a fixed rate
final class TestableCurrencyConverterViewModel: CurrencyConverterViewModel {
    private let mockRateService = MockCurrencyRateService(rate: 2.5)
    private(set) var didUseMock = false

    override init() {
        super.init()
    }

    override func fetchConversionRate(base: String,
                                      symbol: String,
                                      completion: @escaping (Double?) -> Void) {
        didUseMock = true
        completion(mockRateService.mockRate)
    }
}

final class CowrywiseAssessmentTests: XCTestCase {

    @MainActor
    func testConvertAmountWithMock() {
        let viewModel = TestableCurrencyConverterViewModel()
        let amount = 100.0
        let base = "USD"
        let symbol = "EUR"

        let exp = expectation(description: "convertAmount completion")

        viewModel.convertAmount(amount: amount, base: base, symbol: symbol) { formattedResult, resultSymbol in
            // Verify we actually used the override
            XCTAssertTrue(viewModel.didUseMock, "fetchConversionRate override was not used")

            // Locale safe numeric assertion
            let normalized = formattedResult.replacingOccurrences(of: ",", with: ".")
            guard let numeric = Double(normalized) else {
                XCTFail("Could not parse formattedResult \(formattedResult) into a number")
                exp.fulfill()
                return
            }

            XCTAssertEqual(numeric, 250.0, accuracy: 0.000001, "Computed value should use mock rate 2.5 on amount 100")
            XCTAssertEqual(resultSymbol, symbol, "Returned currency code should match symbol")

            exp.fulfill()
        }

        wait(for: [exp], timeout: 3.0)
    }
}

