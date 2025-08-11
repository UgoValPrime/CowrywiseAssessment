/// A protocol defining the requirements for a currency view model, including fetching currencies and conversion rates.
protocol CurrencyViewModelProtocol {
    /// The list of available currencies along with associated flag data.
    var currencies: [CurrencyFlagData] { get }
    
    /// Loads or fetches the list of supported currencies.
    func loadCurrencies()
    
    /// Fetches the conversion rate between the specified base and symbol currencies.
    /// - Parameters:
    ///   - base: The base currency code (e.g., "USD").
    ///   - symbol: The target currency code to convert to (e.g., "EUR").
    ///   - completion: A closure called with the resulting conversion rate as a `Double?`, or `nil` if unavailable.
    func fetchConversionRate(base: String, symbol: String, completion: @escaping (Double?) -> Void)
}
