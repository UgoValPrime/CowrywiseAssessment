protocol CurrencyViewModelProtocol {
    var currencies: [CurrencyFlagData] { get }
    func loadCurrencies()
    func fetchConversionRate(base: String, symbol: String, completion: @escaping (Double?) -> Void)
}
