import UIKit

// MARK: - Filter Header View

class FilterHeaderView: UITableViewHeaderFooterView {
    
    static let identifier = "FilterHeaderView"
    
    // MARK: - UI Components
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let moreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("더보기", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let filterScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let filterStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // MARK: - Initialization
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.backgroundColor = .systemBackground
        contentView.addSubview(titleLabel)
        contentView.addSubview(moreButton)
        contentView.addSubview(filterScrollView)
        filterScrollView.addSubview(filterStackView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            moreButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            moreButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            moreButton.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
            
            filterScrollView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            filterScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            filterScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            filterScrollView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            filterScrollView.heightAnchor.constraint(equalToConstant: 36),
            
            filterStackView.topAnchor.constraint(equalTo: filterScrollView.topAnchor),
            filterStackView.leadingAnchor.constraint(equalTo: filterScrollView.leadingAnchor, constant: 16),
            filterStackView.trailingAnchor.constraint(equalTo: filterScrollView.trailingAnchor, constant: -16),
            filterStackView.bottomAnchor.constraint(equalTo: filterScrollView.bottomAnchor),
            filterStackView.heightAnchor.constraint(equalTo: filterScrollView.heightAnchor)
        ])
    }
    
    // MARK: - Configuration
    
    func configure(with title: String, filters: [String], target: Any?, action: Selector, moreAction: Selector) {
        titleLabel.text = title
        
        moreButton.removeTarget(nil, action: nil, for: .allEvents)
        if let target = target {
            moreButton.addTarget(target, action: moreAction, for: .touchUpInside)
            moreButton.tag = tag
        }
        
        filterStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        filters.forEach { filterName in
            let button = createFilterButton(title: filterName, target: target, action: action)
            filterStackView.addArrangedSubview(button)
        }
    }
    
    private func createFilterButton(title: String, target: Any?, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.layer.cornerRadius = 16
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        button.backgroundColor = .secondarySystemBackground
        button.setTitleColor(.label, for: .normal)
        
        if let target = target {
            button.addTarget(target, action: action, for: .touchUpInside)
        }
        
        return button
    }
    
    func resetAllButtons() {
        filterStackView.arrangedSubviews.forEach { view in
            if let button = view as? UIButton {
                button.backgroundColor = .secondarySystemBackground
                button.setTitleColor(.label, for: .normal)
            }
        }
    }
}
