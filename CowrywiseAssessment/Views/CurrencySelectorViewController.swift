//
//CurrencySelectorViewController
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

/// This file defines the CurrencySelectorViewController, responsible for displaying
/// a searchable list of currencies to the user. It allows filtering through
/// a search bar and notifies a delegate when a currency is selected.
/// It handles loading currency data through a view model and error presentation.

import UIKit
import Foundation

/// Typealias for currency selector's view model, reused from CurrencyConverterViewModel.
typealias CurrencySelectorViewModel = CurrencyConverterViewModel

/// Typealias for currency model data (including flag information).
typealias Currency = CurrencyFlagData

/// Errors that may occur during currency selection, such as data loading or decoding failures.
enum CurrencySelectorError: Error {
    /// Indicates failure to load currency data from the app bundle.
    case dataLoadFailed
    /// Indicates failure to decode currency data from the file.
    case decodingFailed
}

/// View controller that presents a searchable list of currencies and lets the user select one.
/// Notifies the delegate of the selection.
class CurrencySelectorViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    
    private let currencyCellIdentifier = "CurrencyTableViewCell"
    
    /// Delegate to receive callbacks when a currency is selected.
    weak var delegate: CurrencySelectorDelegate?

    /// View model managing the currency data.
    private let viewModel = CurrencySelectorViewModel()
    /// Array holding the currently filtered currencies to display.
    private var filteredCurrencies: [CurrencyFlagData] = []

    /// Table view displaying all available or filtered currencies.
    private let tableView = UITableView()
    /// Search bar for filtering currencies based on user input.
    private let searchBar = UISearchBar()

    /// Called after the controller's view is loaded into memory.
    /// Sets up the UI components and loads currency data.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        loadData()
    }

    /// Sets up and configures the search bar and table view,
    /// adding them to the view hierarchy and setting their frames and delegates.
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

    /// Loads currency data from the view model.
    /// If data loading fails, presents an error alert.
    /// Otherwise, initializes the filtered list and reloads the table view.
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

    /// Returns the number of rows in the table view equal to the count of filtered currencies.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCurrencies.count
    }

    /// Dequeues and configures a CurrencyTableViewCell for the given index path
    /// using the corresponding filtered currency data.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: currencyCellIdentifier, for: indexPath) as? CurrencyTableViewCell else {
            return UITableViewCell()
        }
        let currency = filteredCurrencies[indexPath.row]
        cell.configure(with: currency)
        return cell
    }

    /// Handles selection of a currency in the table view.
    /// Notifies the delegate of the selected currency and dismisses the view controller.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedCurrency = filteredCurrencies[indexPath.row]
        delegate?.didSelectCurrency(selectedCurrency)
        dismiss(animated: true, completion: nil)
    }

    // MARK: - UISearchBarDelegate

    /// Called when the search bar text changes.
    /// Filters the currency list based on the search text (matching name or code),
    /// or resets to full list if search text is empty, then reloads the table view.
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

    /// Presents an alert with a user-friendly message corresponding to the given error.
    /// - Parameter error: The CurrencySelectorError to display.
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

