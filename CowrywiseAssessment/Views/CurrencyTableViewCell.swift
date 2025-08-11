//
//  CurrencyTableViewCell.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

/// A reusable table view cell that displays currency information including the flag image, currency code, and currency name.
/// This cell is intended for use in lists showing multiple currencies with their respective flags.
///
/// The cell layout consists of a flag image on the left, with the currency code and name stacked vertically beside it.
import UIKit

/// A UITableViewCell subclass for displaying currency data with flag, code, and name.
class CurrencyTableViewCell: UITableViewCell {
    /// Reuse identifier for cell reuse in table views.
    static let reuseIdentifier = "CurrencyTableViewCell"
    
    /// Image view displaying the currency's flag.
    private let flagImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        iv.layer.cornerRadius = 4
        iv.clipsToBounds = true
        return iv
    }()
    
    /// Label displaying the currency code (e.g., USD, EUR).
    private let codeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Label displaying the full name of the currency.
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Vertical stack view containing the code and name labels.
    private lazy var stack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [codeLabel, nameLabel])
        stack.axis = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    /// Initializes the cell with a style and reuse identifier, and sets up the UI.
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    /// Initializes the cell from an Interface Builder archive, and sets up the UI.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    /// Sets up the cell's user interface by adding subviews and applying layout constraints.
    private func setupUI() {
        contentView.addSubview(flagImageView)
        contentView.addSubview(stack)
        
        NSLayoutConstraint.activate([
            flagImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            flagImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            flagImageView.widthAnchor.constraint(equalToConstant: 32),
            flagImageView.heightAnchor.constraint(equalToConstant: 24),
            
            stack.leadingAnchor.constraint(equalTo: flagImageView.trailingAnchor, constant: 12),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }
    
    /// Configures the cell's views with the provided currency data.
    /// - Parameter currency: A `CurrencyFlagData` object containing the currency code, name, and optional flag data.
    /// 
    /// Uses `FlagDecoder` to convert the Base64-encoded flag string into a `UIImage` for display.
    func configure(with currency: CurrencyFlagData) {
        codeLabel.text = currency.code
        nameLabel.text = currency.name
        flagImageView.image = FlagDecoder.imageFromBase64Flag(currency.flag ?? String())
    }
}

