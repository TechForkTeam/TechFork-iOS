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
            ("bookmark.fill", "북마크"),
            ("person.fill", "마이")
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
        
        // 마이페이지 탭
        let myPageVC = MyPageViewController()
        let myPageNav = UINavigationController(rootViewController: myPageVC)
        myPageNav.navigationBar.isHidden = true
        
        viewControllers = [homeNav, recommendationNav, bookmarkNav, myPageNav]
    }
}

// MARK: - Bookmark View Controller

class BookmarkViewController: UIViewController {
    
    // MARK: - Properties
    
    private var bookmarkedPosts: [BlogPost] = []
    
    // MARK: - UI Components
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = "북마크"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let emptyIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "bookmark.slash")
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "북마크한 게시글이 없습니다"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emptySubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "관심있는 게시글을 북마크해보세요"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .tertiaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadMockData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateCountLabel()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(headerView)
        headerView.addSubview(headerLabel)
        headerView.addSubview(countLabel)
        view.addSubview(tableView)
        
        view.addSubview(emptyStateView)
        emptyStateView.addSubview(emptyIconView)
        emptyStateView.addSubview(emptyStateLabel)
        emptyStateView.addSubview(emptySubtitleLabel)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            headerLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            headerLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            countLabel.leadingAnchor.constraint(equalTo: headerLabel.trailingAnchor, constant: 8),
            countLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            emptyStateView.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -40),
            
            emptyIconView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyIconView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyIconView.widthAnchor.constraint(equalToConstant: 80),
            emptyIconView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyStateLabel.topAnchor.constraint(equalTo: emptyIconView.bottomAnchor, constant: 20),
            emptyStateLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptySubtitleLabel.topAnchor.constraint(equalTo: emptyStateLabel.bottomAnchor, constant: 8),
            emptySubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptySubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptySubtitleLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BlogPostCell.self, forCellReuseIdentifier: BlogPostCell.identifier)
    }
    
    // MARK: - Data
    
    private func loadMockData() {
        // 목데이터 추가
        bookmarkedPosts = [
            BlogPost(
                id: "bookmark1",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "Kotlin 코루틴의 동작 원리 이해하기",
                summary: "Kotlin 코루틴의 내부 동작 원리와 실제 사용 사례를 자세히 알아봅니다. Dispatcher의 역할과 Job의 생명주기를 이해하면 더 효율적인 비동기 프로그래밍이 가능합니다.",
                author: "카카오 기술블로그",
                date: "1주 전",
                tags: ["Kotlin", "Android", "코루틴"]
            ),
            BlogPost(
                id: "bookmark2",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "대용량 트래픽 처리를 위한 Redis 활용 전략",
                summary: "네이버에서 실제로 사용하는 Redis 활용 방법과 캐싱 전략을 공유합니다. 메모리 최적화와 장애 대응 방법도 함께 다룹니다.",
                author: "네이버 D2",
                date: "2주 전",
                tags: ["Redis", "Backend", "인프라"]
            ),
            BlogPost(
                id: "bookmark3",
                blogName: "우아한형제들",
                blogIconColor: .systemCyan,
                title: "SwiftUI로 구현하는 복잡한 애니메이션",
                summary: "배민 앱의 복잡한 애니메이션을 SwiftUI로 구현하는 방법을 소개합니다. matchedGeometryEffect와 커스텀 트랜지션 활용법을 알아봅니다.",
                author: "우아한형제들 기술블로그",
                date: "3주 전",
                tags: ["SwiftUI", "iOS", "Animation"]
            ),
            BlogPost(
                id: "bookmark4",
                blogName: "토스",
                blogIconColor: .systemBlue,
                title: "TypeScript로 안전한 API 설계하기",
                summary: "토스의 프론트엔드 팀이 사용하는 TypeScript 타입 설계 패턴과 API 클라이언트 구현 방법을 공유합니다.",
                author: "토스 기술블로그",
                date: "4주 전",
                tags: ["TypeScript", "Frontend", "API"]
            ),
            BlogPost(
                id: "bookmark5",
                blogName: "당근마켓",
                blogIconColor: .systemOrange,
                title: "Flutter 앱 성능 최적화 실전 가이드",
                summary: "당근마켓 앱의 성능을 개선한 실제 사례를 소개합니다. 메모리 누수 해결부터 렌더링 최적화까지 다양한 팁을 공유합니다.",
                author: "당근마켓 기술블로그",
                date: "1개월 전",
                tags: ["Flutter", "성능최적화", "Mobile"]
            ),
            BlogPost(
                id: "bookmark6",
                blogName: "라인",
                blogIconColor: .systemGreen,
                title: "Kubernetes 클러스터 운영 노하우",
                summary: "LINE에서 운영하는 대규모 Kubernetes 클러스터의 관리 방법과 트러블슈팅 경험을 공유합니다.",
                author: "라인 기술블로그",
                date: "1개월 전",
                tags: ["Kubernetes", "DevOps", "인프라"]
            ),
            BlogPost(
                id: "bookmark7",
                blogName: "넷플릭스",
                blogIconColor: .systemRed,
                title: "마이크로서비스 아키텍처 전환기",
                summary: "넷플릭스의 마이크로서비스 아키텍처로의 전환 경험과 교훈을 정리했습니다. 서비스 분리 전략과 배포 자동화 방법을 소개합니다.",
                author: "Netflix Tech Blog",
                date: "2개월 전",
                tags: ["Architecture", "MSA", "Backend"]
            )
        ]
        
        updateUI()
    }
    
    private func updateUI() {
        let isEmpty = bookmarkedPosts.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        updateCountLabel()
        tableView.reloadData()
    }
    
    private func updateCountLabel() {
        countLabel.text = "총 \(bookmarkedPosts.count)개"
    }
    
    // MARK: - Actions
    
    private func removeBookmark(at index: Int) {
        bookmarkedPosts.remove(at: index)
        updateUI()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension BookmarkViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return bookmarkedPosts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BlogPostCell.identifier, for: indexPath) as? BlogPostCell else {
            return UITableViewCell()
        }
        
        let post = bookmarkedPosts[indexPath.row]
        cell.configure(with: post)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = bookmarkedPosts[indexPath.row]
        print("선택된 북마크: \(post.title)")
        // TODO: 상세 화면으로 이동
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "삭제") { [weak self] _, _, completionHandler in
            self?.removeBookmark(at: indexPath.row)
            completionHandler(true)
        }
        
        deleteAction.image = UIImage(systemName: "trash")
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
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
