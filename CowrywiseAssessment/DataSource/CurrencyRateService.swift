//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import Foundation
import Alamofire
import PromiseKit
import SwiftyJSON

class CurrencyRateService {
    // Example API endpoint: https://api.exchangerate.host/latest?base=USD&symbols=EUR
    private let baseURL = "https://data.fixer.io/api/latest"
    private let apiKey = "e463e0abc35cc29343ced79d208443f4"

    func fetchRates(base: String, symbols: [String]) -> Promise<JSON> {
        return Promise { seal in
            let params: [String: Any] = [
                "access_key": apiKey,
                "base": base,
                "symbols": symbols.joined(separator: ",")
            ]
            AF.request(baseURL, parameters: params).responseData { response in
                switch response.result {
                case .success(let data):
                    let json = JSON(data)
                    seal.fulfill(json)
                case .failure(let error):
                    seal.reject(error)
                }
            }
        }
    }
}
