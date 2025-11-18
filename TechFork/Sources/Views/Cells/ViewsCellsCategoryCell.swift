import UIKit

// MARK: - Category Cell

class CategoryCell: UICollectionViewCell {
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let categoryBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .semibold)
        label.textAlignment = .center
        label.textColor = .systemPurple
        label.backgroundColor = .systemPurple.withAlphaComponent(0.1)
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.addSubview(stackView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(categoryBadgeLabel)
        
        contentView.layer.cornerRadius = 20
        contentView.layer.borderWidth = 1.5
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            
            categoryBadgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 32),
            categoryBadgeLabel.heightAnchor.constraint(equalToConstant: 16)
        ])
    }
    
    // MARK: - Configuration
    
    func configure(with title: String, isSelected: Bool, showCategory: Bool = false, categoryName: String? = nil) {
        titleLabel.text = title
        
        if showCategory, let categoryName = categoryName {
            categoryBadgeLabel.isHidden = false
            categoryBadgeLabel.text = categoryName
        } else {
            categoryBadgeLabel.isHidden = true
        }
        
        if isSelected {
            contentView.backgroundColor = .systemPurple.withAlphaComponent(0.15)
            contentView.layer.borderColor = UIColor.systemPurple.cgColor
            titleLabel.textColor = .systemPurple
        } else {
            contentView.backgroundColor = .systemBackground
            contentView.layer.borderColor = UIColor.systemGray4.cgColor
            titleLabel.textColor = .label
        }
    }
}
