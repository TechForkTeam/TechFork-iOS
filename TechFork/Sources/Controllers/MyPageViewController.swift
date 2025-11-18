import UIKit

// MARK: - My Page View Controller

class MyPageViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = "마이페이지"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // 프로필 섹션
    private let profileContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .systemBlue
        imageView.layer.cornerRadius = 40
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 기본 아이콘
        let config = UIImage.SymbolConfiguration(pointSize: 40, weight: .regular)
        imageView.image = UIImage(systemName: "person.fill", withConfiguration: config)
        imageView.tintColor = .white
        return imageView
    }()
    
    private let userNameLabel: UILabel = {
        let label = UILabel()
        label.text = "테크 블로그 유저"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let userEmailLabel: UILabel = {
        let label = UILabel()
        label.text = "user@example.com"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let editProfileButton: UIButton = {
        let button = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = "프로필 편집"
        config.baseBackgroundColor = .systemBlue
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        button.configuration = config
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // 통계 섹션
    private let statsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let statsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // 설정 섹션
    private let settingsSectionLabel: UILabel = {
        let label = UILabel()
        label.text = "설정"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let settingsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.backgroundColor = .secondarySystemBackground
        stackView.layer.cornerRadius = 16
        stackView.clipsToBounds = true
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // 앱 정보 섹션
    private let appInfoSectionLabel: UILabel = {
        let label = UILabel()
        label.text = "앱 정보"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let appInfoStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.backgroundColor = .secondarySystemBackground
        stackView.layer.cornerRadius = 16
        stackView.clipsToBounds = true
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupStats()
        setupSettings()
        setupAppInfo()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(headerLabel)
        contentView.addSubview(profileContainerView)
        profileContainerView.addSubview(profileImageView)
        profileContainerView.addSubview(userNameLabel)
        profileContainerView.addSubview(userEmailLabel)
        profileContainerView.addSubview(editProfileButton)
        
        contentView.addSubview(statsContainerView)
        statsContainerView.addSubview(statsStackView)
        
        contentView.addSubview(settingsSectionLabel)
        contentView.addSubview(settingsStackView)
        
        contentView.addSubview(appInfoSectionLabel)
        contentView.addSubview(appInfoStackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            profileContainerView.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 20),
            profileContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            profileContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            profileImageView.topAnchor.constraint(equalTo: profileContainerView.topAnchor, constant: 20),
            profileImageView.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor, constant: 20),
            profileImageView.widthAnchor.constraint(equalToConstant: 80),
            profileImageView.heightAnchor.constraint(equalToConstant: 80),
            
            userNameLabel.topAnchor.constraint(equalTo: profileContainerView.topAnchor, constant: 30),
            userNameLabel.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 16),
            userNameLabel.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor, constant: -20),
            
            userEmailLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 4),
            userEmailLabel.leadingAnchor.constraint(equalTo: userNameLabel.leadingAnchor),
            userEmailLabel.trailingAnchor.constraint(equalTo: userNameLabel.trailingAnchor),
            
            editProfileButton.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            editProfileButton.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor, constant: 20),
            editProfileButton.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor, constant: -20),
            editProfileButton.bottomAnchor.constraint(equalTo: profileContainerView.bottomAnchor, constant: -20),
            editProfileButton.heightAnchor.constraint(equalToConstant: 44),
            
            statsContainerView.topAnchor.constraint(equalTo: profileContainerView.bottomAnchor, constant: 16),
            statsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            statsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            statsContainerView.heightAnchor.constraint(equalToConstant: 100),
            
            statsStackView.topAnchor.constraint(equalTo: statsContainerView.topAnchor, constant: 16),
            statsStackView.leadingAnchor.constraint(equalTo: statsContainerView.leadingAnchor, constant: 16),
            statsStackView.trailingAnchor.constraint(equalTo: statsContainerView.trailingAnchor, constant: -16),
            statsStackView.bottomAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: -16),
            
            settingsSectionLabel.topAnchor.constraint(equalTo: statsContainerView.bottomAnchor, constant: 32),
            settingsSectionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            settingsSectionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            settingsStackView.topAnchor.constraint(equalTo: settingsSectionLabel.bottomAnchor, constant: 12),
            settingsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            settingsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            appInfoSectionLabel.topAnchor.constraint(equalTo: settingsStackView.bottomAnchor, constant: 32),
            appInfoSectionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            appInfoSectionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            appInfoStackView.topAnchor.constraint(equalTo: appInfoSectionLabel.bottomAnchor, constant: 12),
            appInfoStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            appInfoStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            appInfoStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
        
        editProfileButton.addTarget(self, action: #selector(editProfileTapped), for: .touchUpInside)
    }
    
    private func setupStats() {
        let stats = [
            ("북마크", "42"),
            ("읽은 글", "128"),
            ("관심 태그", "8")
        ]
        
        stats.forEach { (title, value) in
            let statView = createStatView(title: title, value: value)
            statsStackView.addArrangedSubview(statView)
        }
    }
    
    private func createStatView(title: String, value: String) -> UIView {
        let container = UIView()
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 24, weight: .bold)
        valueLabel.textColor = .systemBlue
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12, weight: .regular)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(valueLabel)
        container.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            valueLabel.topAnchor.constraint(equalTo: container.topAnchor),
            valueLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 4),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        return container
    }
    
    private func setupSettings() {
        let settings = [
            ("tag", "관심 태그 관리"),
            ("moon", "다크 모드")
        ]
        
        for (index, (icon, title)) in settings.enumerated() {
            let cell = createSettingCell(icon: icon, title: title, showSwitch: title == "다크 모드")
            settingsStackView.addArrangedSubview(cell)
            
            // 구분선 추가 (마지막 항목 제외)
            if index < settings.count - 1 {
                let separator = createSeparator()
                settingsStackView.addArrangedSubview(separator)
            }
        }
    }
    
    private func setupAppInfo() {
        let infoItems = [
            ("info.circle", "앱 버전", "1.0.0"),
            ("doc.text", "이용약관", nil),
            ("hand.raised", "개인정보 처리방침", nil),
            ("envelope", "문의하기", nil)
        ]
        
        for (index, (icon, title, detail)) in infoItems.enumerated() {
            let cell = createSettingCell(icon: icon, title: title, detail: detail)
            appInfoStackView.addArrangedSubview(cell)
            
            // 구분선 추가 (마지막 항목 제외)
            if index < infoItems.count - 1 {
                let separator = createSeparator()
                appInfoStackView.addArrangedSubview(separator)
            }
        }
    }
    
    private func createSettingCell(icon: String, title: String, detail: String? = nil, showSwitch: Bool = false) -> UIView {
        let cell = UIView()
        cell.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImageView = UIImageView()
        iconImageView.image = UIImage(systemName: icon)
        iconImageView.tintColor = .systemBlue
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .regular)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        cell.addSubview(iconImageView)
        cell.addSubview(titleLabel)
        
        var rightView: UIView
        
        if showSwitch {
            let toggle = UISwitch()
            toggle.isOn = traitCollection.userInterfaceStyle == .dark
            toggle.addTarget(self, action: #selector(darkModeToggled(_:)), for: .valueChanged)
            toggle.translatesAutoresizingMaskIntoConstraints = false
            rightView = toggle
        } else if let detail = detail {
            let detailLabel = UILabel()
            detailLabel.text = detail
            detailLabel.font = .systemFont(ofSize: 14, weight: .regular)
            detailLabel.textColor = .secondaryLabel
            detailLabel.translatesAutoresizingMaskIntoConstraints = false
            rightView = detailLabel
        } else {
            let chevron = UIImageView()
            chevron.image = UIImage(systemName: "chevron.right")
            chevron.tintColor = .tertiaryLabel
            chevron.contentMode = .scaleAspectFit
            chevron.translatesAutoresizingMaskIntoConstraints = false
            rightView = chevron
        }
        
        cell.addSubview(rightView)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
            
            rightView.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -16),
            rightView.centerYAnchor.constraint(equalTo: cell.centerYAnchor),
            rightView.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8),
            
            cell.heightAnchor.constraint(equalToConstant: 56)
        ])
        
        // 탭 제스처 추가 (스위치가 아닌 경우)
        if !showSwitch {
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(settingCellTapped(_:)))
            cell.addGestureRecognizer(tapGesture)
            cell.isUserInteractionEnabled = true
        }
        
        return cell
    }
    
    private func createSeparator() -> UIView {
        let separator = UIView()
        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])
        
        return separator
    }
    
    // MARK: - Actions
    
    @objc private func editProfileTapped() {
        let alert = UIAlertController(title: "프로필 편집", message: "프로필 편집 기능은 준비 중입니다.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    @objc private func darkModeToggled(_ sender: UISwitch) {
        // 다크 모드 토글
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.first?.overrideUserInterfaceStyle = sender.isOn ? .dark : .light
        }
    }
    
    @objc private func settingCellTapped(_ sender: UITapGestureRecognizer) {
        guard let cell = sender.view else { return }
        
        // 셀 탭 애니메이션
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseInOut) {
            cell.alpha = 0.5
        } completion: { _ in
            UIView.animate(withDuration: 0.1) {
                cell.alpha = 1.0
            }
        }
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // 어떤 셀이 탭되었는지 확인
        if let titleLabel = cell.subviews.compactMap({ $0 as? UILabel }).first(where: { $0.font == .systemFont(ofSize: 16, weight: .regular) }),
           let title = titleLabel.text {
            
            switch title {
            case "관심 태그 관리":
                // 관심 태그 관리 화면으로 이동
                let interestTagsVC = InterestTagsManagementViewController()
                let navController = UINavigationController(rootViewController: interestTagsVC)
                navController.navigationBar.isHidden = true
                navController.modalPresentationStyle = .fullScreen
                present(navController, animated: true)
                
            case "이용약관":
                showAlert(title: "이용약관", message: "이용약관 화면으로 이동합니다.")
                
            case "개인정보 처리방침":
                showAlert(title: "개인정보 처리방침", message: "개인정보 처리방침 화면으로 이동합니다.")
                
            case "문의하기":
                showContactOptions()
                
            default:
                showAlert(title: "준비 중", message: "이 기능은 준비 중입니다.")
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    private func showContactOptions() {
        let alert = UIAlertController(title: "문의하기", message: "문의 방법을 선택해주세요", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "이메일로 문의", style: .default) { _ in
            // 이메일 앱 열기
            if let url = URL(string: "mailto:support@techfork.com") {
                UIApplication.shared.open(url)
            }
        })
        
        alert.addAction(UIAlertAction(title: "취소", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct MyPageViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MyPageViewControllerRepresentable()
                .previewDisplayName("마이페이지")
            
            MyPageViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("마이페이지 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct MyPageViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MyPageViewController {
        return MyPageViewController()
    }
    
    func updateUIViewController(_ uiViewController: MyPageViewController, context: Context) {
        // No updates needed
    }
}
#endif
