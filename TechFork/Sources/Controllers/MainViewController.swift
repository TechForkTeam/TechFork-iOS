import UIKit
import RxSwift

// MARK: - Main View Controller

class MainViewController: UIViewController {
    
    // MARK: - Services
    
    private let postService = PostService<NetworkProvider<PostAPI>>()
    private let disposeBag = DisposeBag()
    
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
    private var companies: [String] = []
    private var selectedFilter: String?
    private var isLoading = false
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadData()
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
            
            // 선택된 회사의 게시글 로드
            loadPostsByCompany(title)
        }
        
        tableView.reloadData()
    }
    
    // MARK: - Data Loading
    
    private func loadData() {
        isLoading = true
        
        // 회사 목록 로드
        postService.getCompanies()
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] companies in
                    self?.companies = companies
                    self?.tableView.reloadData()
                },
                onFailure: { error in
                    print("Failed to load companies: \(error)")
                }
            )
            .disposed(by: disposeBag)
        
        // 최근 게시글 로드
        postService.getRecentPosts(sortBy: PostSortType.latest, lastPostId: nil as Int?, size: 10)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] (response: PostsResponse) in
                    self?.recentPosts = response.posts.map { $0.toBlogPost() }
                    self?.blogPosts = response.posts.map { $0.toBlogPost() }
                    self?.filteredPosts = self?.blogPosts ?? []
                    self?.isLoading = false
                    self?.tableView.reloadData()
                },
                onFailure: { [weak self] (error: Error) in
                    self?.isLoading = false
                    self?.showError(error)
                }
            )
            .disposed(by: disposeBag)
        
        // 인기 게시글 (추천)
        postService.getRecentPosts(sortBy: PostSortType.popular, lastPostId: nil as Int?, size: 10)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] (response: PostsResponse) in
                    self?.recommendedPosts = response.posts.map { $0.toBlogPost() }
                    self?.tableView.reloadData()
                },
                onFailure: { (error: Error) in
                    print("Failed to load recommended posts: \(error)")
                }
            )
            .disposed(by: disposeBag)
    }
    
    private func loadPostsByCompany(_ company: String) {
        postService.getPostsByCompany(company: company, lastPostId: nil as Int?, size: 20)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] (response: PostsResponse) in
                    self?.filteredPosts = response.posts.map { $0.toBlogPost() }
                    self?.tableView.reloadData()
                },
                onFailure: { [weak self] (error: Error) in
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
    
    // MARK: - Data
    
    // Mock data removed - now using API
    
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
            viewController = CompanyPostsViewController()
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
        navController.overrideUserInterfaceStyle = traitCollection.userInterfaceStyle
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
            let filters = companies.isEmpty ? ["카카오", "쿠팡", "네이버", "배달의민족", "토스"] : companies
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
        
        // 섹션에 따라 다른 데이터에서 가져오기
        let post: BlogPost
        switch indexPath.section {
        case 0:
            post = filteredPosts[indexPath.row]
        case 1:
            post = recommendedPosts[indexPath.row]
        case 2:
            post = recentPosts[indexPath.row]
        default:
            return
        }
        
        let detailVC = PostDetailViewController(post: post)
        navigationController?.pushViewController(detailVC, animated: true)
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
