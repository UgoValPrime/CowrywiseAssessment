//  CurrencyConverterViewController.swift
//  CowrywiseAssessment
//
//  Created by Senior iOS Developer on 04/08/2025.
//

import UIKit
import Foundation
import PromiseKit
import SwiftyJSON

class CurrencyConverterViewController: UIViewController {
    enum CurrencyPickType { case from, to }
    private var pickingType: CurrencyPickType?
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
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
    private let rateInfoSeparator: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(cgColor: CGColor(red: 0, green: 100/255, blue: 255/255, alpha: 1))
        return view
    }()
    @IBOutlet weak var infoButton: UIButton!
    
    // MARK: - ViewModel
    var viewModel: CurrencyConverterViewModel = CurrencyConverterViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        amountTextField.keyboardType = .decimalPad
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    private func setupUI() {
        titleLabel.numberOfLines = 2
        styleTitleLabelLastCharacter()
        
        // Add padding to both text fields
        addPadding(to: amountTextField, left: 8, right: 8)
        addPadding(to: resultTextField, left: 8, right: 8)
        
        // Default currency labels for both
        updateAmountField(code: "EUR")
        updateResultField(value: "0", code: "PLN")
        
        let euroFlagImage = FlagDecoder.imageFromBase64Flag(CurrencyFlagData.euroFlagBase64)
        let polandFlagImage = FlagDecoder.imageFromBase64Flag(CurrencyFlagData.polandFlagBase64)
        setFlagOnButton(fromCurrencyButton, flagImage: euroFlagImage)
        setFlagOnButton(toCurrencyButton, flagImage: polandFlagImage)
        
        setCurrencyButtonTitle(fromCurrencyButton, code: "EUR")
        setCurrencyButtonTitle(toCurrencyButton, code: "PLN")
        
        resultTextField.isUserInteractionEnabled = false
        
        view.addSubview(rateInfoSeparator)
        NSLayoutConstraint.activate([
            rateInfoSeparator.topAnchor.constraint(equalTo: rateInfoLabel.bottomAnchor, constant: -1),
            rateInfoSeparator.leadingAnchor.constraint(equalTo: rateInfoLabel.leadingAnchor),
            rateInfoSeparator.trailingAnchor.constraint(equalTo: rateInfoLabel.trailingAnchor),
            rateInfoSeparator.heightAnchor.constraint(equalToConstant: 1)
        ])

        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func styleTitleLabelLastCharacter() {
        guard let text = titleLabel.text, !text.isEmpty else { return }
        let attributed = NSMutableAttributedString(string: text)
        let color = UIColor(cgColor: CGColor(red: 1/255, green: 200/255, blue: 254/255, alpha: 1))
        attributed.addAttribute(.foregroundColor, value: color, range: NSRange(location: text.count - 1, length: 1))
        titleLabel.attributedText = attributed
    }
    
    // MARK: - TextField Styling
    
    /// Adds left and right padding to a text field
    private func addPadding(to textField: UITextField, left: CGFloat, right: CGFloat) {
        let leftPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: left, height: textField.frame.height))
        textField.leftView = leftPaddingView
        textField.leftViewMode = .always
        let rightPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: right, height: textField.frame.height))
        textField.rightView = rightPaddingView
        textField.rightViewMode = .always
    }
    
    /// Adds currency label to amount input (no attributed value)
    func updateAmountField(code: String) {
        let currencyLabel = UILabel()
        currencyLabel.text = code
        currencyLabel.font = UIFont.systemFont(ofSize: amountTextField.font?.pointSize ?? 17)
        currencyLabel.textColor = .gray
        currencyLabel.sizeToFit()
        
        let containerWidth = currencyLabel.frame.width + 8
        let containerHeight = currencyLabel.frame.height
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: containerWidth, height: containerHeight))
        currencyLabel.frame.origin = CGPoint(x: 0, y: 0)
        containerView.addSubview(currencyLabel)
        
        amountTextField.rightView = containerView
        amountTextField.rightViewMode = .always
    }
    
    /// Updates result text field with attributed value and currency code
    func updateResultField(value: String, code: String) {
        resultTextField.text = value
        resultTextField.borderStyle = .none
        
        let currencyLabel = UILabel()
        currencyLabel.text = code
        currencyLabel.font = UIFont.systemFont(ofSize: resultTextField.font?.pointSize ?? 17)
        currencyLabel.textColor = .gray
        currencyLabel.sizeToFit()
        
        let containerWidth = currencyLabel.frame.width + 8
        let containerHeight = currencyLabel.frame.height
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: containerWidth, height: containerHeight))
        currencyLabel.frame.origin = CGPoint(x: 0, y: 0)
        containerView.addSubview(currencyLabel)
        
        resultTextField.rightView = containerView
        resultTextField.rightViewMode = .always
    }
    
    // Helper function to set flag as a subview on a currency button
    private func setFlagOnButton(_ button: UIButton, flagImage: UIImage?) {
        // Remove old flag imageView if any (tag = 999)
        button.subviews.filter { $0.tag == 999 }.forEach { $0.removeFromSuperview() }
        
        if let flagImage = flagImage {
            let imageView = UIImageView(image: flagImage)
            imageView.contentMode = .scaleAspectFit
            imageView.frame = CGRect(x: 8, y: (button.bounds.height - 24) / 2, width: 24, height: 24)
            imageView.tag = 999
            imageView.isUserInteractionEnabled = false
            imageView.autoresizingMask = [.flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
            button.addSubview(imageView)
            
            // Add left title inset so the button's title doesn't overlap the flag image
            // 24 (flag width) + 8 (left spacing) + some extra spacing = 36
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 36, bottom: 0, right: 0)
        } else {
            // Reset titleEdgeInsets to zero if no flag image is present
            // Ensures title is aligned properly when there's no flag
            button.titleEdgeInsets = .zero
        }
    }
    
    // MARK: - Actions
    @IBAction func menuTapped(_ sender: UIButton) {
        // TODO: Open menu
    }
    
    @IBAction func signUpTapped(_ sender: UIButton) {
        // TODO: Handle sign up
    }
    
    @IBAction func swapCurrencies(_ sender: UIButton) {
        // Swap button image and title
        let fromButtonImage = fromCurrencyButton.image(for: .normal)
        let toButtonImage = toCurrencyButton.image(for: .normal)
        let fromButtonTitle = fromCurrencyButton.title(for: .normal)
        let toButtonTitle = toCurrencyButton.title(for: .normal)
        fromCurrencyButton.setImage(toButtonImage, for: .normal)
        fromCurrencyButton.setTitle(toButtonTitle, for: .normal)
        toCurrencyButton.setImage(fromButtonImage, for: .normal)
        toCurrencyButton.setTitle(fromButtonTitle, for: .normal)
        
        // Swap flag images between fromCurrencyButton and toCurrencyButton
        let fromFlagImageView = fromCurrencyButton.subviews.first(where: { $0.tag == 999 }) as? UIImageView
        let toFlagImageView = toCurrencyButton.subviews.first(where: { $0.tag == 999 }) as? UIImageView
        let fromFlagImage = fromFlagImageView?.image
        let toFlagImage = toFlagImageView?.image
        
        setFlagOnButton(fromCurrencyButton, flagImage: toFlagImage)
        setFlagOnButton(toCurrencyButton, flagImage: fromFlagImage)

        // Swap text field contents
        let tempAmount = amountTextField.text
        amountTextField.text = resultTextField.text
        resultTextField.text = tempAmount

        // Extract codes from button titles (if possible)
        let newFromCode = toButtonTitle?.trimmingCharacters(in: .whitespaces)
        let newToCode = fromButtonTitle?.trimmingCharacters(in: .whitespaces)
        updateAmountField(code: newFromCode ?? "")
        updateResultField(value: resultTextField.text ?? "", code: newToCode ?? "")
    }
    
    @IBAction func convertTapped(_ sender: UIButton) {
        guard let amountText = amountTextField.text, !amountText.trimmingCharacters(in: .whitespaces).isEmpty,
              let resultText = resultTextField.text, !resultText.trimmingCharacters(in: .whitespaces).isEmpty else {
            showAlert(message: "Please fill in amount field.")
            return
        }
        guard let amount = Double(amountText) else { return }
        guard let fromCode = fromCurrencyButton.title(for: .normal)?.trimmingCharacters(in: .whitespaces),
              let toCode = toCurrencyButton.title(for: .normal)?.trimmingCharacters(in: .whitespaces) else { return }

        convertButton.isEnabled = false
        activityIndicator.startAnimating()

        print("[convertTapped] amountText: \(amountText), fromCode: \(fromCode), toCode: \(toCode)")

        viewModel.convertAmount(amount: amount, base: fromCode, symbol: toCode) { [weak self] formattedResult, code in
            guard let self = self else { return }
            let roundedValue: String
            if let doubleValue = Double(formattedResult) {
                roundedValue = String(format: "%.2f", doubleValue)
            } else {
                roundedValue = formattedResult
            }
            self.updateResultField(value: roundedValue, code: code)
            self.convertButton.isEnabled = true
            self.activityIndicator.stopAnimating()
        }
    }
    
    @IBAction func fromCurrencyTapped(_ sender: UIButton) {
        pickingType = .from
        let selectorVC = CurrencySelectorViewController()
        selectorVC.delegate = self
        present(selectorVC, animated: true)
    }
    

    @IBAction func toCurrencyTapped(_ sender: UIButton) {
        pickingType = .to
        let selectorVC = CurrencySelectorViewController()
        selectorVC.delegate = self
        present(selectorVC, animated: true)
    }
    
    @IBAction func infoTapped(_ sender: UIButton) {
        // TODO: Show rate info details
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Input Required", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true) {
            self.convertButton.isEnabled = true
            self.activityIndicator.stopAnimating()
        }
    }
}


extension CurrencyConverterViewController: CurrencySelectorDelegate {
    func didSelectCurrency(_ currency: CurrencyFlagData) {
        dismiss(animated: true, completion: nil)
        switch pickingType {
        case .from:
            // Set flag on fromCurrencyButton
            let flagImage = FlagDecoder.imageFromBase64Flag(currency.flag ?? "")
            setFlagOnButton(fromCurrencyButton, flagImage: flagImage)
            // Set title and styling on fromCurrencyButton (leave image as default icon)
            setCurrencyButtonTitle(fromCurrencyButton, code: currency.code)
            updateAmountField(code: currency.code ?? "")
        case .to:
            // Set flag on toCurrencyButton
            let flagImage = FlagDecoder.imageFromBase64Flag(currency.flag ?? "")
            setFlagOnButton(toCurrencyButton, flagImage: flagImage)
            // Set title and styling on toCurrencyButton (leave image as default icon)
            setCurrencyButtonTitle(toCurrencyButton, code: currency.code)
            let value = resultTextField.text ?? "0.00"
            updateResultField(value: value, code: currency.code ?? "")
        case .none:
            break
        }
        pickingType = nil
    }
    
    private func setCurrencyButtonTitle(_ button: UIButton, code: String?) {
        button.setTitle("      " + (code ?? ""), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        // Keep the existing image as a default icon (do not change image here)
        button.tintColor = .label
        button.contentHorizontalAlignment = .leading
        button.semanticContentAttribute = .forceLeftToRight
    }
}


extension CurrencyFlagData {
    static let euroFlagBase64 = "<BASE64_EURO_FLAG>" // Replace with actual base64
    static let polandFlagBase64 = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAACXBIWXMAAAsTAAALEwEAmpwYAAAAIGNIUk0AAHolAACAgwAA+f8AAIDpAAB1MAAA6mAAADqYAAAXb5JfxUYAAAECSURBVHja7Jc9agQxDEafZmbZZn8gEHKIkCb3v0WOkDKQQJYEFlv6UsyAJ1MsbGM3VmNkF36WLOuzSaKlDTS2DmDACOyXsaY5cJ2Ak6TPJqc3exiAc8MMnIcl/K1s36ugA3SADjABvD+/4j+/kFKdXXc7xtOxAETO4A4RldqQEykXAOWMKVAlAFOgnAqA58wk1YuARKQVQKSM0P0RMEAbn2Vuu7YB8HUKwjOME9wrUHXD121y938AMeuhigo5PMo74BFgVlMKEbECCAmrCGArgLkMNUdgOBzqpUAFwAP4unxXfYKX2+YGPAEvwGPlNvABvNkiSo8NxOkVuFj/nLYG+BsA7IN3I+J4MQQAAAAASUVORK5CYII="
}

