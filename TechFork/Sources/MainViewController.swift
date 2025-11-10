import UIKit

// MARK: - Models

struct BlogPost {
    let id: String
    let blogName: String
    let blogIconColor: UIColor
    let title: String
    let summary: String
    let author: String
    let date: String
    let tags: [String]
}

// MARK: - Main View Controller

class MainViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "검색"
        searchBar.searchBarStyle = .minimal
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.isUserInteractionEnabled = true
        return searchBar
    }()
    
    private let notificationButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "bell"), for: .normal)
        button.tintColor = .label
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    

    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    // MARK: - Properties
    
    private var blogPosts: [BlogPost] = []
    private var filteredPosts: [BlogPost] = []
    private var recommendedPosts: [BlogPost] = []
    private var recentPosts: [BlogPost] = []
    private let filters = ["카카오", "쿠팡", "네이버", "배달의민족", "토스"]
    private var selectedFilter: String?
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupFilters()
        loadMockData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 네비게이션 바 숨기기 (메인 화면에서는 커스텀 헤더 사용)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Add subviews
        view.addSubview(searchBar)
        view.addSubview(notificationButton)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            // Notification Button
            notificationButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            notificationButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            notificationButton.widthAnchor.constraint(equalToConstant: 44),
            notificationButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Search Bar
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: notificationButton.leadingAnchor, constant: -8),
            
            // TableView
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // 검색바 델리게이트 설정
        searchBar.delegate = self
        
        notificationButton.addTarget(self, action: #selector(notificationTapped), for: .touchUpInside)
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BlogPostCell.self, forCellReuseIdentifier: BlogPostCell.identifier)
        tableView.register(SectionHeaderView.self, forHeaderFooterViewReuseIdentifier: SectionHeaderView.identifier)
        tableView.register(FilterHeaderView.self, forHeaderFooterViewReuseIdentifier: FilterHeaderView.identifier)
    }
    
    private func setupFilters() {
        // 필터는 이제 테이블뷰 헤더에서 생성됩니다
    }
    
    @objc private func filterButtonTapped(_ button: UIButton) {
        guard let title = button.title(for: .normal) else { return }
        
        // 모든 버튼 초기화
        if let filterHeader = tableView.headerView(forSection: 0) as? FilterHeaderView {
            filterHeader.resetAllButtons()
        }
        
        // 선택된 필터 토글
        if selectedFilter == title {
            selectedFilter = nil
            filteredPosts = blogPosts
        } else {
            selectedFilter = title
            // 선택된 버튼 스타일 업데이트
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
            filteredPosts = blogPosts.filter { post in
                post.blogName == title
            }
        }
        
        tableView.reloadData()
    }
    
    // MARK: - Data
    
    private func loadMockData() {
        blogPosts = [
            BlogPost(
                id: "1",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "오픈 채팅방 모집 글이 바이럴광고가 되고있다는 감시된 오픈 모으 🔥",
                summary: "모집광고가 바이럴광고로 오용되는 것을 감지하기 위해 우리 팀은 선정적인 표현이 담긴 광고성 모집글이 올라오는 것을 막기 위한...",
                author: "카카오",
                date: "3일 전",
                tags: ["추천", "Swift"]
            ),
            BlogPost(
                id: "2",
                blogName: "쿠팡",
                blogIconColor: .systemBlue,
                title: "쿠팡의 새로운 배송 시스템 개발기",
                summary: "더 빠르고 효율적인 배송을 위한 쿠팡의 기술적 도전과 혁신을 소개합니다...",
                author: "쿠팡",
                date: "1주 전",
                tags: ["Swift", "iOS"]
            ),
            BlogPost(
                id: "3",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "네이버 웹툰 뷰어 최적화 과정",
                summary: "수백만 사용자에게 더 나은 경험을 제공하기 위한 네이버 웹툰 팀의 최적화 여정...",
                author: "네이버",
                date: "5일 전",
                tags: ["디자인"]
            ),
            BlogPost(
                id: "4",
                blogName: "배달의민족",
                blogIconColor: .systemTeal,
                title: "배민 앱의 새로운 UI/UX 개선",
                summary: "사용자 중심의 디자인으로 더 나은 주문 경험을 만들기 위한 배민 디자인팀의 이야기...",
                author: "배달의민족",
                date: "2일 전",
                tags: ["Android"]
            ),
            BlogPost(
                id: "5",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "토스의 금융 서비스 혁신과 기술",
                summary: "간편하고 안전한 금융 서비스를 만들기 위한 토스의 기술적 접근...",
                author: "토스",
                date: "4일 전",
                tags: ["Swift", "iOS"]
            )
        ]
        
        filteredPosts = blogPosts
        
        // 나와 맞는 게시글 (AI 기반 추천)
        recommendedPosts = [
            BlogPost(
                id: "6",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "AI 기반 추천 시스템 구축하기",
                summary: "머신러닝을 활용한 개인화 추천 시스템 개발기...",
                author: "네이버",
                date: "1일 전",
                tags: ["AI", "Swift"]
            ),
            BlogPost(
                id: "7",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "SwiftUI로 만드는 반응형 UI",
                summary: "SwiftUI의 강력한 기능을 활용한 UI 개발 팁...",
                author: "카카오",
                date: "2일 전",
                tags: ["SwiftUI", "iOS"]
            ),
            BlogPost(
                id: "10",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "Combine 프레임워크 완벽 가이드",
                summary: "Combine을 활용한 반응형 프로그래밍 패턴...",
                author: "토스",
                date: "3일 전",
                tags: ["Combine", "iOS"]
            ),
            BlogPost(
                id: "11",
                blogName: "배달의민족",
                blogIconColor: .systemTeal,
                title: "Core Data 실전 활용법",
                summary: "대용량 데이터를 효율적으로 관리하는 방법...",
                author: "배달의민족",
                date: "4일 전",
                tags: ["Core Data", "iOS"]
            ),
            BlogPost(
                id: "12",
                blogName: "쿠팡",
                blogIconColor: .systemBlue,
                title: "Unit Test 작성 가이드",
                summary: "안정적인 앱을 위한 테스트 작성 방법...",
                author: "쿠팡",
                date: "5일 전",
                tags: ["Testing", "iOS"]
            )
        ]
        
        // 최근 생성된 게시글 (최신순)
        recentPosts = [
            BlogPost(
                id: "8",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "iOS 18의 새로운 기능 살펴보기",
                summary: "최신 iOS 업데이트에서 주목할 만한 기능들...",
                author: "토스",
                date: "방금 전",
                tags: ["iOS", "News"]
            ),
            BlogPost(
                id: "9",
                blogName: "쿠팡",
                blogIconColor: .systemBlue,
                title: "대규모 트래픽 처리 아키텍처",
                summary: "수백만 사용자를 위한 확장 가능한 시스템 설계...",
                author: "쿠팡",
                date: "1시간 전",
                tags: ["Architecture", "Backend"]
            ),
            BlogPost(
                id: "13",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "Xcode 16 새로운 기능",
                summary: "개발 생산성을 높이는 Xcode 16의 신기능들...",
                author: "카카오",
                date: "2시간 전",
                tags: ["Xcode", "Tools"]
            ),
            BlogPost(
                id: "14",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "Swift 6.0 업데이트 정리",
                summary: "Swift 6.0의 주요 변경사항과 새로운 기능...",
                author: "네이버",
                date: "3시간 전",
                tags: ["Swift", "Language"]
            ),
            BlogPost(
                id: "15",
                blogName: "배달의민족",
                blogIconColor: .systemTeal,
                title: "visionOS 앱 개발 시작하기",
                summary: "공간 컴퓨팅 시대를 위한 visionOS 개발...",
                author: "배달의민족",
                date: "4시간 전",
                tags: ["visionOS", "Spatial"]
            )
        ]
        
        tableView.reloadData()
    }
    
    // MARK: - Actions
    
    @objc private func notificationTapped() {
        let notificationVC = NotificationViewController()
        navigationController?.pushViewController(notificationVC, animated: true)
    }
    
    @objc private func showMorePosts(_ sender: UIButton) {
        let section = sender.tag
        
        let viewController: UIViewController
        
        switch section {
        case 0:
            // 기업별 게시글 화면
            viewController = CompanyPostsViewController(posts: blogPosts)
        case 1:
            // 나와 맞는 게시글 화면
            viewController = RecommendedPostsViewController(posts: recommendedPosts)
        case 2:
            // 최근 생성된 게시글 화면
            viewController = RecentPostsViewController(posts: recentPosts)
        default:
            return
        }
        
        // NavigationController로 감싸서 modal 표시
        let navController = UINavigationController(rootViewController: viewController)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
}

// MARK: - UITableViewDelegate & DataSource

extension MainViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3 // 기획팀 제시 🔥, 다다 랭킹 재시작 🔥, 최근 성실킨 개시글 ->
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: // 기업별 게시글
            return min(filteredPosts.count, 2)
        case 1: // 나와 맞는 게시글
            return min(recommendedPosts.count, 2)
        case 2: // 최근 생성된 게시글
            return min(recentPosts.count, 2)
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BlogPostCell.identifier, for: indexPath) as? BlogPostCell else {
            return UITableViewCell()
        }
        
        // 섹션에 따라 다른 데이터 표시
        let post: BlogPost
        switch indexPath.section {
        case 0: // 기업별 게시글
            post = filteredPosts[indexPath.row]
        case 1: // 나와 맞는 게시글
            post = recommendedPosts[indexPath.row]
        case 2: // 최근 생성된 게시글
            post = recentPosts[indexPath.row]
        default:
            return cell
        }
        
        cell.configure(with: post)
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let titles = ["기업별 게시글 🔥", "나와 맞는 게시글 🔥", "최근 생성된 게시글 🔥"]
        
        // 첫 번째 섹션에는 필터 헤더 사용
        if section == 0 {
            guard let filterHeader = tableView.dequeueReusableHeaderFooterView(withIdentifier: FilterHeaderView.identifier) as? FilterHeaderView else {
                return nil
            }
            filterHeader.tag = section // tag를 먼저 설정!
            filterHeader.configure(with: titles[section], filters: filters, target: self, action: #selector(filterButtonTapped(_:)), moreAction: #selector(showMorePosts(_:)))
            return filterHeader
        } else {
            guard let headerView = tableView.dequeueReusableHeaderFooterView(withIdentifier: SectionHeaderView.identifier) as? SectionHeaderView else {
                return nil
            }
            headerView.tag = section // tag를 먼저 설정!
            headerView.configure(with: titles[section], target: self, action: #selector(showMorePosts(_:)))
            return headerView
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return section == 0 ? 92 : 44 // 첫 번째 섹션은 필터 포함이므로 더 높게
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = filteredPosts[indexPath.row]
        print("선택된 글: \(post.title)")
        // TODO: 상세 화면으로 이동
    }
}

// MARK: - Section Header View

class FilterHeaderView: UITableViewHeaderFooterView {
    static let identifier = "FilterHeaderView"
    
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
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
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
    
    func configure(with title: String, filters: [String], target: Any?, action: Selector, moreAction: Selector) {
        titleLabel.text = title
        
        // 더보기 버튼 설정
        moreButton.removeTarget(nil, action: nil, for: .allEvents)
        if let target = target {
            moreButton.addTarget(target, action: moreAction, for: .touchUpInside)
            moreButton.tag = tag
        }
        
        // 기존 버튼 제거
        filterStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // 새 버튼 추가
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

class SectionHeaderView: UITableViewHeaderFooterView {
    static let identifier = "SectionHeaderView"
    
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
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .systemBackground
        contentView.addSubview(titleLabel)
        contentView.addSubview(moreButton)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            moreButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            moreButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            moreButton.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 8)
        ])
    }
    
    func configure(with title: String, target: Any?, action: Selector) {
        titleLabel.text = title
        
        // 더보기 버튼 설정
        moreButton.removeTarget(nil, action: nil, for: .allEvents)
        if let target = target {
            moreButton.addTarget(target, action: action, for: .touchUpInside)
            moreButton.tag = tag
        }
    }
}

// MARK: - Blog Post Cell

class BlogPostCell: UITableViewCell {
    static let identifier = "BlogPostCell"
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let blogIconView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let blogIconLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let metadataLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .regular)
        label.textColor = .tertiaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(blogIconView)
        blogIconView.addSubview(blogIconLabel)
        containerView.addSubview(titleLabel)
        containerView.addSubview(summaryLabel)
        containerView.addSubview(metadataLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            blogIconView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            blogIconView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            blogIconView.widthAnchor.constraint(equalToConstant: 32),
            blogIconView.heightAnchor.constraint(equalToConstant: 32),
            
            blogIconLabel.centerXAnchor.constraint(equalTo: blogIconView.centerXAnchor),
            blogIconLabel.centerYAnchor.constraint(equalTo: blogIconView.centerYAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: blogIconView.trailingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            
            summaryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 3),
            summaryLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            summaryLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            metadataLabel.topAnchor.constraint(equalTo: summaryLabel.bottomAnchor, constant: 6),
            metadataLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            metadataLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            metadataLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -10)
        ])
    }
    
    func configure(with post: BlogPost) {
        blogIconView.backgroundColor = post.blogIconColor
        blogIconLabel.text = String(post.blogName.prefix(1))
        titleLabel.text = post.title
        summaryLabel.text = post.summary
        metadataLabel.text = "\(post.author) · \(post.date) · \(post.tags.joined(separator: " · "))"
    }
}

// MARK: - UISearchBarDelegate

extension MainViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // 검색어가 없으면 원래대로
            filteredPosts = blogPosts
            tableView.reloadData()
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let query = searchBar.text, !query.isEmpty else { return }
        
        // 검색 결과 화면으로 이동
        let searchResultVC = SearchViewController()
        searchResultVC.setSearchQuery(query)
        let navController = UINavigationController(rootViewController: searchResultVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
        
        // 검색바 포커스 해제
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        filteredPosts = blogPosts
        tableView.reloadData()
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct MainViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            MainViewControllerRepresentable()
                .previewDisplayName("메인 화면")
            
            MainViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("메인 화면 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct MainViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MainViewController {
        return MainViewController()
    }
    
    func updateUIViewController(_ uiViewController: MainViewController, context: Context) {
        // No updates needed
    }
}
#endif
