//
//CurrencySelectorViewController
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

import UIKit
import Foundation

let currencyCellIdentifier = CurrencyTableViewCell.reuseIdentifier

typealias CurrencySelectorViewModel = CurrencyConverterViewModel
typealias Currency = CurrencyFlagData

enum CurrencySelectorError: Error {
    case dataLoadFailed
    case decodingFailed
}

class CurrencySelectorViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    weak var delegate: CurrencySelectorDelegate?

    private let viewModel = CurrencySelectorViewModel()
    private var filteredCurrencies: [CurrencyFlagData] = []

    private let tableView = UITableView()
    private let searchBar = UISearchBar()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        loadData()
    }

    private func setupViews() {
        searchBar.delegate = self
        view.addSubview(searchBar)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CurrencyTableViewCell.self, forCellReuseIdentifier: currencyCellIdentifier)

        let searchBarHeight: CGFloat = 44
        searchBar.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: searchBarHeight)
        tableView.frame = CGRect(x: 0, y: searchBarHeight, width: view.bounds.width, height: view.bounds.height - searchBarHeight)
        view.addSubview(tableView)
    }

    private func loadData() {
        viewModel.loadCurrencies()
        if viewModel.currencies.isEmpty {
            showError(.dataLoadFailed)
        } else {
            filteredCurrencies = viewModel.currencies
            tableView.reloadData()
        }
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCurrencies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: currencyCellIdentifier, for: indexPath) as? CurrencyTableViewCell else {
            return UITableViewCell()
        }
        let currency = filteredCurrencies[indexPath.row]
        cell.configure(with: currency)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedCurrency = filteredCurrencies[indexPath.row]
        delegate?.didSelectCurrency(selectedCurrency)
        dismiss(animated: true, completion: nil)
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            filteredCurrencies = viewModel.currencies
        } else {
            filteredCurrencies = viewModel.currencies.filter {
                ($0.name?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                ($0.code?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        tableView.reloadData()
    }

    private func showError(_ error: CurrencySelectorError) {
        let message: String
        switch error {
        case .dataLoadFailed:
            message = "Could not load currency data. Please check your app bundle."
        case .decodingFailed:
            message = "Could not decode currency data. Please check the file format."
        }
        print("CurrencySelectorError: \(message)")
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
