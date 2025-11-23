import UIKit
import RxSwift

// MARK: - Company Posts View Controller (기업별 게시글)

class CompanyPostsViewController: UIViewController {
    
    // MARK: - Services
    
    private let postService = PostService<NetworkProvider<PostAPI>>()
    private let disposeBag = DisposeBag()
    
    // MARK: - UI Components (View)
    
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
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Properties (Model)
    
    private var posts: [BlogPost] = []
    private var companies: [String] = ["전체"]
    private var selectedCompany: String = "전체"
    private var lastPostId: Int?
    private var hasNext = true
    private var isLoading = false
    
    // MARK: - Initialization
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle (Controller)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadCompanies()
    }
    
    // MARK: - Setup (Controller)
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "기업별 게시글"
        
        navigationItem.largeTitleDisplayMode = .never
        
        let closeButton = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(closeTapped)
        )
        navigationItem.rightBarButtonItem = closeButton
        
        view.addSubview(filterScrollView)
        filterScrollView.addSubview(filterStackView)
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            filterScrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            filterScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            filterScrollView.heightAnchor.constraint(equalToConstant: 40),
            
            filterStackView.topAnchor.constraint(equalTo: filterScrollView.topAnchor),
            filterStackView.leadingAnchor.constraint(equalTo: filterScrollView.leadingAnchor, constant: 16),
            filterStackView.trailingAnchor.constraint(equalTo: filterScrollView.trailingAnchor, constant: -16),
            filterStackView.bottomAnchor.constraint(equalTo: filterScrollView.bottomAnchor),
            filterStackView.heightAnchor.constraint(equalTo: filterScrollView.heightAnchor),
            
            tableView.topAnchor.constraint(equalTo: filterScrollView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BlogPostCell.self, forCellReuseIdentifier: BlogPostCell.identifier)
    }
    
    private func setupFilters() {
        // 기존 버튼 제거
        filterStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        companies.forEach { company in
            let button = createFilterButton(title: company)
            filterStackView.addArrangedSubview(button)
        }
        
        // 첫 번째 버튼(전체) 선택 상태로 설정
        if let firstButton = filterStackView.arrangedSubviews.first as? UIButton {
            updateButtonStyle(firstButton, isSelected: true)
        }
    }
    
    // MARK: - API Calls
    
    private func loadCompanies() {
        loadingIndicator.startAnimating()
        
        postService.getCompanies()
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] response in
                    guard let self = self else { return }
                    self.companies = ["전체"] + response
                    self.setupFilters()
                    self.loadPosts()
                },
                onFailure: { [weak self] error in
                    self?.loadingIndicator.stopAnimating()
                    self?.showError(error)
                }
            )
            .disposed(by: disposeBag)
    }
    
    private func loadPosts() {
        guard !isLoading else { return }
        
        isLoading = true
        loadingIndicator.startAnimating()
        
        if selectedCompany == "전체" {
            postService.getRecentPosts(sortBy: .latest, lastPostId: nil, size: 20)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] response in
                        guard let self = self else { return }
                        self.posts = response.posts.map { $0.toBlogPost() }
                        self.lastPostId = response.lastPostId
                        self.hasNext = response.hasNext
                        self.isLoading = false
                        self.loadingIndicator.stopAnimating()
                        self.tableView.reloadData()
                    },
                    onFailure: { [weak self] error in
                        self?.isLoading = false
                        self?.loadingIndicator.stopAnimating()
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        } else {
            postService.getPostsByCompany(company: selectedCompany, lastPostId: nil, size: 20)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] response in
                        guard let self = self else { return }
                        self.posts = response.posts.map { $0.toBlogPost() }
                        self.lastPostId = response.lastPostId
                        self.hasNext = response.hasNext
                        self.isLoading = false
                        self.loadingIndicator.stopAnimating()
                        self.tableView.reloadData()
                    },
                    onFailure: { [weak self] error in
                        self?.isLoading = false
                        self?.loadingIndicator.stopAnimating()
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        }
    }
    
    private func loadMorePosts() {
        guard !isLoading, hasNext else { return }
        
        isLoading = true
        
        if selectedCompany == "전체" {
            postService.getRecentPosts(sortBy: .latest, lastPostId: lastPostId, size: 20)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] response in
                        guard let self = self else { return }
                        let newPosts = response.posts.map { $0.toBlogPost() }
                        self.posts.append(contentsOf: newPosts)
                        self.lastPostId = response.lastPostId
                        self.hasNext = response.hasNext
                        self.isLoading = false
                        self.tableView.reloadData()
                    },
                    onFailure: { [weak self] error in
                        self?.isLoading = false
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        } else {
            postService.getPostsByCompany(company: selectedCompany, lastPostId: lastPostId, size: 20)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] response in
                        guard let self = self else { return }
                        let newPosts = response.posts.map { $0.toBlogPost() }
                        self.posts.append(contentsOf: newPosts)
                        self.lastPostId = response.lastPostId
                        self.hasNext = response.hasNext
                        self.isLoading = false
                        self.tableView.reloadData()
                    },
                    onFailure: { [weak self] error in
                        self?.isLoading = false
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        }
    }
    
    private func showError(_ error: Error) {
        let message = (error as? NetworkError)?.localizedDescription ?? error.localizedDescription
        let alert = UIAlertController(title: "오류", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    private func createFilterButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.layer.cornerRadius = 16
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        button.addTarget(self, action: #selector(filterButtonTapped(_:)), for: .touchUpInside)
        updateButtonStyle(button, isSelected: false)
        return button
    }
    
    private func updateButtonStyle(_ button: UIButton, isSelected: Bool) {
        if isSelected {
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = .secondarySystemBackground
            button.setTitleColor(.label, for: .normal)
        }
    }
    
    // MARK: - Actions (Controller)
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func filterButtonTapped(_ sender: UIButton) {
        guard let company = sender.title(for: .normal) else { return }
        
        selectedCompany = company
        
        // View 업데이트
        filterStackView.arrangedSubviews.forEach { view in
            if let button = view as? UIButton {
                updateButtonStyle(button, isSelected: false)
            }
        }
        updateButtonStyle(sender, isSelected: true)
        
        // 새로운 회사로 게시글 로드
        lastPostId = nil
        hasNext = true
        loadPosts()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension CompanyPostsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return posts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BlogPostCell.identifier, for: indexPath) as? BlogPostCell else {
            return UITableViewCell()
        }
        
        let post = posts[indexPath.row]
        cell.configure(with: post)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = posts[indexPath.row]
        
        let detailVC = PostDetailViewController(post: post)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        if offsetY > contentHeight - height - 100 {
            loadMorePosts()
        }
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct CompanyPostsViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            CompanyPostsViewControllerRepresentable()
                .previewDisplayName("기업별 게시글")
            
            CompanyPostsViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("기업별 게시글 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct CompanyPostsViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let vc = CompanyPostsViewController()
        return UINavigationController(rootViewController: vc)
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}
#endif
