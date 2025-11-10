import UIKit

// MARK: - Main Tab Bar Controller

class MainTabBarController: UITabBarController {
    
    private let customTabBarView = UIView()
    private var tabBarButtons: [UIButton] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllers()
        setupCustomTabBar()
    }
    
    private func setupCustomTabBar() {
        // 기본 탭바 숨기기
        tabBar.isHidden = true
        
        // 커스텀 탭바 배경 설정
        customTabBarView.backgroundColor = .systemBackground
        customTabBarView.layer.cornerRadius = 24
        customTabBarView.layer.shadowColor = UIColor.black.cgColor
        customTabBarView.layer.shadowOpacity = 0.1
        customTabBarView.layer.shadowOffset = CGSize(width: 0, height: -4)
        customTabBarView.layer.shadowRadius = 12
        customTabBarView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(customTabBarView)
        
        // 탭바 레이아웃
        NSLayoutConstraint.activate([
            customTabBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            customTabBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            customTabBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            customTabBarView.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        // 탭 버튼들 생성
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        customTabBarView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: customTabBarView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: customTabBarView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: customTabBarView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: customTabBarView.bottomAnchor)
        ])
        
        // 각 탭 버튼 추가
        let tabs: [(image: String, title: String)] = [
            ("house.fill", "홈"),
            ("square.grid.2x2.fill", "추천"),
            ("bookmark.fill", "북마크")
        ]
        
        for (index, tab) in tabs.enumerated() {
            let button = createTabButton(imageName: tab.image, title: tab.title, tag: index)
            stackView.addArrangedSubview(button)
            tabBarButtons.append(button)
        }
        
        // 첫 번째 탭 선택
        updateTabSelection(selectedIndex: 0)
    }
    
    private func createTabButton(imageName: String, title: String, tag: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.tag = tag
        button.tintColor = .secondaryLabel
        
        // 아이콘과 텍스트를 세로로 배치
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: imageName)
        config.imagePlacement = .top
        config.imagePadding = 4
        config.title = title
        config.baseForegroundColor = .secondaryLabel
        
        // 폰트 설정
        var titleAttr = AttributedString(title)
        titleAttr.font = .systemFont(ofSize: 11, weight: .medium)
        config.attributedTitle = titleAttr
        
        button.configuration = config
        button.addTarget(self, action: #selector(tabButtonTapped(_:)), for: .touchUpInside)
        
        return button
    }
    
    @objc private func tabButtonTapped(_ sender: UIButton) {
        let index = sender.tag
        selectedIndex = index
        updateTabSelection(selectedIndex: index)
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    private func updateTabSelection(selectedIndex: Int) {
        for (index, button) in tabBarButtons.enumerated() {
            let isSelected = index == selectedIndex
            
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
                button.transform = isSelected ? CGAffineTransform(scaleX: 1.1, y: 1.1) : .identity
                
                if var config = button.configuration {
                    config.baseForegroundColor = isSelected ? .systemBlue : .secondaryLabel
                    
                    if let title = config.title {
                        var titleAttr = AttributedString(title)
                        titleAttr.font = .systemFont(ofSize: 11, weight: isSelected ? .semibold : .medium)
                        config.attributedTitle = titleAttr
                    }
                    
                    button.configuration = config
                }
            }
        }
    }
    
    private func setupViewControllers() {
        // 홈 탭
        let homeVC = MainViewController()
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.navigationBar.isHidden = true
        
        // 추천 탭
        let recommendationVC = RecommendationViewController()
        let recommendationNav = UINavigationController(rootViewController: recommendationVC)
        recommendationNav.navigationBar.isHidden = true
        
        // 북마크 탭
        let bookmarkVC = BookmarkViewController()
        let bookmarkNav = UINavigationController(rootViewController: bookmarkVC)
        bookmarkNav.navigationBar.isHidden = true
        
        viewControllers = [homeNav, recommendationNav, bookmarkNav]
    }
}

// MARK: - Bookmark View Controller (임시)

class BookmarkViewController: UIViewController {
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "북마크한 게시글이 없습니다"
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct MainTabBarController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MainTabBarControllerRepresentable()
                .previewDisplayName("메인 탭바")
            
            MainTabBarControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("메인 탭바 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct MainTabBarControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MainTabBarController {
        return MainTabBarController()
    }
    
    func updateUIViewController(_ uiViewController: MainTabBarController, context: Context) {
        // No updates needed
    }
}
#endif
