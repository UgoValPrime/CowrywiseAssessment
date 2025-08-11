//  CurrencyConverterViewController.swift
//  CowrywiseAssessment
//
//  Created by Senior iOS Developer on 04/08/2025.
//

import UIKit

class CurrencyConverterViewController: UIViewController {
    // MARK: - UI Elements (to be linked from storyboard)
    @IBOutlet weak var menuButton: UIButton!
    @IBOutlet weak var signUpButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var amountTextField: UITextField!
    @IBOutlet weak var resultTextField: UITextField!
    @IBOutlet weak var fromCurrencyButton: UIButton!
    @IBOutlet weak var toCurrencyButton: UIButton!
    @IBOutlet weak var swapButton: UIButton!
    @IBOutlet weak var convertButton: UIButton!
    @IBOutlet weak var rateInfoLabel: UILabel!
    @IBOutlet weak var infoButton: UIButton!
    
    // MARK: - ViewModel
    var viewModel: CurrencyConverterViewModelProtocol!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        titleLabel.text = "Currency\nCalculator."
        titleLabel.numberOfLines = 2
        
        // Add padding to both text fields
        addLeftPadding(to: amountTextField, padding: 8)
        addLeftPadding(to: resultTextField, padding: 8)
        
        // Default currency labels for both
        updateAmountField(code: "USD")
        updateResultField(value: "4.264820", code: "PLN")
    }
    
    // MARK: - TextField Styling
    
    /// Adds left padding to a text field
    private func addLeftPadding(to textField: UITextField, padding: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: padding, height: textField.frame.height))
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }
    
    /// Adds currency label to amount input (no attributed value)
    func updateAmountField(code: String) {
        let currencyLabel = UILabel()
        currencyLabel.text = code
        currencyLabel.font = UIFont.systemFont(ofSize: amountTextField.font?.pointSize ?? 17)
        currencyLabel.textColor = .gray
        currencyLabel.sizeToFit()
        
        amountTextField.rightView = currencyLabel
        amountTextField.rightViewMode = .always
    }
    
    /// Updates result text field with attributed value and currency code
    func updateResultField(value: String, code: String) {
        let attributedString = NSMutableAttributedString(string: value)
        if value.count > 3 {
            attributedString.addAttribute(.foregroundColor,
                                          value: UIColor.gray,
                                          range: NSRange(location: value.count - 3, length: 3))
        }
        resultTextField.attributedText = attributedString
        resultTextField.borderStyle = .none
        
        let currencyLabel = UILabel()
        currencyLabel.text = code
        currencyLabel.font = UIFont.systemFont(ofSize: resultTextField.font?.pointSize ?? 17)
        currencyLabel.textColor = .gray
        currencyLabel.sizeToFit()
        
        resultTextField.rightView = currencyLabel
        resultTextField.rightViewMode = .always
    }
    
    // MARK: - Actions
    @IBAction func menuTapped(_ sender: UIButton) {
        // TODO: Open menu
    }
    
    @IBAction func signUpTapped(_ sender: UIButton) {
        // TODO: Handle sign up
    }
    
    @IBAction func swapCurrencies(_ sender: UIButton) {
        viewModel.swapCurrencies()
    }
    
    @IBAction func convertTapped(_ sender: UIButton) {
        guard let amountText = amountTextField.text,
              let amount = Double(amountText) else { return }
        
        viewModel.convert(amount: amount)
        
        // Example: dynamically update result field after conversion
        updateResultField(value: "5.789321", code: "USD")
    }
    
    @IBAction func fromCurrencyTapped(_ sender: UIButton) {
        // TODO: Show currency picker
    }
    
    @IBAction func toCurrencyTapped(_ sender: UIButton) {
        // TODO: Show currency picker
    }
    
    @IBAction func infoTapped(_ sender: UIButton) {
        // TODO: Show rate info details
    }
}
