//  CurrencyConverterViewController.swift
//  CowrywiseAssessment
//
//  Created by Senior iOS Developer on 04/08/2025.
//

/**
 CurrencyConverterViewController.swift provides the currency converter screen and manages the conversion workflow,
 including currency selection, amount input, conversion execution, and displaying results.
 */

import UIKit
import Foundation
import PromiseKit
import SwiftyJSON

/**
 The main currency converter UI controller responsible for displaying and managing currency conversion.
 Handles user interactions for currency selection, amount input, conversion triggering, swapping currencies,
 and presenting conversion results. Interacts with the CurrencyConverterViewModel for performing conversions.
 */
class CurrencyConverterViewController: UIViewController {
    /**
     Enumeration representing the type of currency being picked:
     - from: The base currency for conversion.
     - to: The target currency for conversion.
     */
    enum CurrencyPickType { case from, to }
    /// Tracks which currency type is currently being picked (from or to).
    private var pickingType: CurrencyPickType?
    
    /// Activity indicator shown during conversion or loading states.
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - UI Elements (to be linked from storyboard)
    /// Button to open the app menu.
    @IBOutlet weak var menuButton: UIButton!
    /// Button for user sign up action.
    @IBOutlet weak var signUpButton: UIButton!
    /// Label displaying the screen title.
    @IBOutlet weak var titleLabel: UILabel!
    /// Text field for user to input the amount to convert.
    @IBOutlet weak var amountTextField: UITextField!
    /// Text field displaying the conversion result amount.
    @IBOutlet weak var resultTextField: UITextField!
    /// Button to select the base currency.
    @IBOutlet weak var fromCurrencyButton: UIButton!
    /// Button to select the target currency.
    @IBOutlet weak var toCurrencyButton: UIButton!
    /// Button to swap base and target currencies.
    @IBOutlet weak var swapButton: UIButton!
    /// Button to trigger the currency conversion.
    @IBOutlet weak var convertButton: UIButton!
    /// Label showing rate information text.
    @IBOutlet weak var rateInfoLabel: UILabel!
    /// Separator view below the rateInfoLabel for visual grouping.
    private let rateInfoSeparator: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(cgColor: CGColor(red: 0, green: 100/255, blue: 255/255, alpha: 1))
        return view
    }()
    /// Button to show additional rate info details.
    @IBOutlet weak var infoButton: UIButton!
    
    // MARK: - ViewModel
    /// ViewModel responsible for performing currency conversion and related business logic.
    var viewModel: CurrencyConverterViewModel = CurrencyConverterViewModel()

    /**
     Called after the controller's view is loaded into memory.
     Sets up UI elements and configures keyboard type and dismissal gesture.
     */
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        amountTextField.keyboardType = .decimalPad
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    /// Dismisses the keyboard when called, typically by a tap gesture outside text fields.
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    /**
     Sets up the initial UI configurations including styling, default currency values,
     flags on buttons, padding for text fields, and layout constraints.
     */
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
    
    /**
     Styles the last character of the title label with a specific color to highlight it.
     Called during initial UI setup.
     */
    private func styleTitleLabelLastCharacter() {
        guard let text = titleLabel.text, !text.isEmpty else { return }
        let attributed = NSMutableAttributedString(string: text)
        let color = UIColor(cgColor: CGColor(red: 1/255, green: 200/255, blue: 254/255, alpha: 1))
        attributed.addAttribute(.foregroundColor, value: color, range: NSRange(location: text.count - 1, length: 1))
        titleLabel.attributedText = attributed
    }
    
    // MARK: - TextField Styling
    
    /**
     Adds left and right padding views to a UITextField to provide spacing inside the text field.
     - Parameters:
       - textField: The UITextField to add padding to.
       - left: The width of the left padding.
       - right: The width of the right padding.
     */
    private func addPadding(to textField: UITextField, left: CGFloat, right: CGFloat) {
        let leftPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: left, height: textField.frame.height))
        textField.leftView = leftPaddingView
        textField.leftViewMode = .always
        let rightPaddingView = UIView(frame: CGRect(x: 0, y: 0, width: right, height: textField.frame.height))
        textField.rightView = rightPaddingView
        textField.rightViewMode = .always
    }
    
    /**
     Updates the amount input text field by adding a currency code label on its right side.
     This label is non-interactive and purely for display.
     - Parameter code: The currency code to display (e.g., "EUR").
     */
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
    
    /**
     Updates the result text field by setting its text and adding an attributed currency code label on the right.
     - Parameters:
       - value: The conversion result value as string.
       - code: The currency code to display alongside the value.
     */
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
    
    /**
     Helper function to set a flag image as a subview on a currency UIButton.
     It removes any existing flag image before adding the new one,
     and adjusts the button's title inset to avoid overlap with the flag.
     - Parameters:
       - button: The UIButton on which to display the flag.
       - flagImage: The UIImage representing the flag to display.
     */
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
    
    /// Action handler for menu button tap. Intended to open the menu (implementation pending).
    @IBAction func menuTapped(_ sender: UIButton) {
        // TODO: Open menu
    }
    
    /// Action handler for sign up button tap. Intended to handle user sign up (implementation pending).
    @IBAction func signUpTapped(_ sender: UIButton) {
        // TODO: Handle sign up
    }
    
    /**
     Action handler for swapping the from and to currencies.
     Swaps button images, titles, flags, and text field contents, then updates UI accordingly.
     */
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
    
    /**
     Action handler to perform currency conversion when convert button is tapped.
     Validates input, disables UI interaction, and calls ViewModel to perform conversion asynchronously.
     On completion, updates the UI with the converted result.
     */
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
    
    /// Action handler when the from currency button is tapped. Presents the currency selector for "from" currency.
    @IBAction func fromCurrencyTapped(_ sender: UIButton) {
        pickingType = .from
        let selectorVC = CurrencySelectorViewController()
        selectorVC.delegate = self
        present(selectorVC, animated: true)
    }
    
    /// Action handler when the to currency button is tapped. Presents the currency selector for "to" currency.
    @IBAction func toCurrencyTapped(_ sender: UIButton) {
        pickingType = .to
        let selectorVC = CurrencySelectorViewController()
        selectorVC.delegate = self
        present(selectorVC, animated: true)
    }
    
    /// Action handler for the info button tap, intended to show rate info details (implementation pending).
    @IBAction func infoTapped(_ sender: UIButton) {
        // TODO: Show rate info details
    }
    
    /**
     Presents an alert with the given message.
     Also re-enables the convert button and stops the activity indicator when dismissed.
     - Parameter message: The message to display in the alert.
     */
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
    /**
     Delegate method called when a currency is selected in the CurrencySelectorViewController.
     Updates the relevant currency button's flag and title according to the current picking type (.from or .to),
     and updates the input/result fields accordingly.
     */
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
    
    /**
     Helper to set the title of a currency button with proper formatting and styling.
     Prefixes the code with spaces to align title text properly with the flag image.
     Also sets font, tintColor, alignment, and semantic attributes.
     - Parameters:
       - button: The UIButton whose title should be set.
       - code: The currency code string to display.
     */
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
    /// Base64 encoded image string representing the Euro flag. Used for displaying the Euro flag icon.
    static let euroFlagBase64 = "<BASE64_EURO_FLAG>" // Replace with actual base64
    /// Base64 encoded image string representing the Poland flag. Used for displaying the Poland flag icon.
    static let polandFlagBase64 = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAACXBIWXMAAAsTAAALEwEAmpwYAAAAIGNIUk0AAHolAACAgwAA+f8AAIDpAAB1MAAA6mAAADqYAAAXb5JfxUYAAAECSURBVHja7Jc9agQxDEafZmbZZn8gEHKIkCb3v0WOkDKQQJYEFlv6UsyAJ1MsbGM3VmNkF36WLOuzSaKlDTS2DmDACOyXsaY5cJ2Ak6TPJqc3exiAc8MMnIcl/K1s36ugA3SADjABvD+/4j+/kFKdXXc7xtOxAETO4A4RldqQEykXAOWMKVAlAFOgnAqA58wk1YuARKQVQKSM0P0RMEAbn2Vuu7YB8HUKwjOME9wrUHXD121y938AMeuhigo5PMo74BFgVlMKEbECCAmrCGArgLkMNUdgOBzqpUAFwAP4unxXfYKX2+YGPAEvwGPlNvABvNkiSo8NxOkVuFj/nLYG+BsA7IN3I+J4MQQAAAAASUVORK5CYII="
}
