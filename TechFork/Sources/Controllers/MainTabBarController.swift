import UIKit
import RxSwift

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
        homeNav.setNavigationBarHidden(true, animated: false)
        
        // 추천 탭
        let recommendationVC = RecommendationViewController()
        let recommendationNav = UINavigationController(rootViewController: recommendationVC)
        recommendationNav.setNavigationBarHidden(true, animated: false)
        
        // 북마크 탭
        let bookmarkVC = BookmarkViewController()
        let bookmarkNav = UINavigationController(rootViewController: bookmarkVC)
        bookmarkNav.setNavigationBarHidden(true, animated: false)
        
        // 마이페이지 탭
        let myPageVC = MyPageViewController()
        let myPageNav = UINavigationController(rootViewController: myPageVC)
        myPageNav.setNavigationBarHidden(true, animated: false)
        
        viewControllers = [homeNav, recommendationNav, bookmarkNav, myPageNav]
    }
}

// MARK: - Bookmark View Controller

class BookmarkViewController: UIViewController {
    
    // MARK: - Services
    
    private let activityService = ActivityService<NetworkProvider<ActivityAPI>>()
    private let disposeBag = DisposeBag()
    
    // MARK: - Properties
    
    private var bookmarkedPosts: [BlogPost] = []
    private var bookmarkIds: [String: Int] = [:] // postId -> bookmarkId
    private var lastBookmarkId: Int?
    private var hasNext = true
    private var isLoading = false
    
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadBookmarks()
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
    
    private func loadBookmarks() {
        guard !isLoading else { return }
        
        isLoading = true
        
        activityService.getBookmarks(lastBookmarkId: nil as Int?, size: 20)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] (response: BookmarksResponse) in
                    guard let self = self else { return }
                    
                    self.bookmarkedPosts = response.bookmarks.map { bookmark in
                        self.bookmarkIds[String(bookmark.postId)] = bookmark.bookmarkId
                        return BlogPost(
                            id: String(bookmark.postId),
                            blogName: bookmark.companyName,
                            blogIconColor: .systemBlue,
                            title: bookmark.title,
                            summary: "",
                            author: bookmark.companyName,
                            date: bookmark.publishedAt,
                            tags: [],
                            url: bookmark.url,
                            isBookmarked: true
                        )
                    }
                    self.lastBookmarkId = response.lastBookmarkId
                    self.hasNext = response.hasNext
                    self.isLoading = false
                    self.updateUI()
                },
                onFailure: { [weak self] (error: Error) in
                    self?.isLoading = false
                    self?.showError(error)
                }
            )
            .disposed(by: disposeBag)
    }
    
    private func loadMoreBookmarks() {
        guard !isLoading, hasNext else { return }
        
        isLoading = true
        
        activityService.getBookmarks(lastBookmarkId: lastBookmarkId, size: 20)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] (response: BookmarksResponse) in
                    guard let self = self else { return }
                    
                    let newPosts = response.bookmarks.map { bookmark -> BlogPost in
                        self.bookmarkIds[String(bookmark.postId)] = bookmark.bookmarkId
                        return BlogPost(
                            id: String(bookmark.postId),
                            blogName: bookmark.companyName,
                            blogIconColor: .systemBlue,
                            title: bookmark.title,
                            summary: "",
                            author: bookmark.companyName,
                            date: bookmark.publishedAt,
                            tags: [],
                            url: bookmark.url,
                            isBookmarked: true
                        )
                    }
                    self.bookmarkedPosts.append(contentsOf: newPosts)
                    self.lastBookmarkId = response.lastBookmarkId
                    self.hasNext = response.hasNext
                    self.isLoading = false
                    self.tableView.reloadData()
                },
                onFailure: { [weak self] (error: Error) in
                    self?.isLoading = false
                    self?.showError(error)
                }
            )
            .disposed(by: disposeBag)
    }
    
    private func showError(_ error: Error) {
        let message = (error as? NetworkError)?.localizedDescription ?? error.localizedDescription
        let alert = UIAlertController(title: "오류", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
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
        let post = bookmarkedPosts[index]
        guard let postId = Int(post.id) else {
            bookmarkedPosts.remove(at: index)
            updateUI()
            return
        }
        
        activityService.deleteBookmark(postId: postId)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] _ in
                    self?.bookmarkedPosts.remove(at: index)
                    self?.bookmarkIds.removeValue(forKey: post.id)
                    self?.updateUI()
                },
                onFailure: { [weak self] error in
                    self?.showError(error)
                }
            )
            .disposed(by: disposeBag)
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
        
        let detailVC = PostDetailViewController(post: post)
        navigationController?.pushViewController(detailVC, animated: true)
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
