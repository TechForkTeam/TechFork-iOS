import UIKit

// MARK: - Company Posts View Controller (기업별 게시글)

class CompanyPostsViewController: UIViewController {
    
    // MARK: - UI Components
    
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
    
    // MARK: - Properties
    
    private var allPosts: [BlogPost]
    private var filteredPosts: [BlogPost]
    private let companies = ["전체", "카카오", "쿠팡", "네이버", "배달의민족", "토스"]
    private var selectedCompany: String = "전체"
    
    // MARK: - Initialization
    
    init(posts: [BlogPost]) {
        self.allPosts = posts
        self.filteredPosts = posts
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupFilters()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "기업별 게시글"
        
        // 네비게이션 바 설정
        navigationItem.largeTitleDisplayMode = .never
        
        // 닫기 버튼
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
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BlogPostCell.self, forCellReuseIdentifier: BlogPostCell.identifier)
    }
    
    private func setupFilters() {
        companies.forEach { company in
            let button = createFilterButton(title: company)
            filterStackView.addArrangedSubview(button)
        }
        
        // 첫 번째 버튼(전체) 선택 상태로 설정
        if let firstButton = filterStackView.arrangedSubviews.first as? UIButton {
            updateButtonStyle(firstButton, isSelected: true)
        }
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
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func filterButtonTapped(_ sender: UIButton) {
        guard let company = sender.title(for: .normal) else { return }
        
        selectedCompany = company
        
        // 모든 버튼 스타일 초기화
        filterStackView.arrangedSubviews.forEach { view in
            if let button = view as? UIButton {
                updateButtonStyle(button, isSelected: false)
            }
        }
        
        // 선택된 버튼 강조
        updateButtonStyle(sender, isSelected: true)
        
        // 필터링
        if company == "전체" {
            filteredPosts = allPosts
        } else {
            filteredPosts = allPosts.filter { $0.blogName == company }
        }
        
        tableView.reloadData()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension CompanyPostsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredPosts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BlogPostCell.identifier, for: indexPath) as? BlogPostCell else {
            return UITableViewCell()
        }
        
        let post = filteredPosts[indexPath.row]
        cell.configure(with: post)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = filteredPosts[indexPath.row]
        print("선택된 글: \(post.title)")
        // TODO: 상세 화면으로 이동
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct CompanyPostsViewController_Previews: PreviewProvider {
    static var previews: some View {
        let mockPosts = [
            BlogPost(
                id: "1",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "카카오 기술 블로그",
                summary: "카카오의 기술을 소개합니다...",
                author: "카카오",
                date: "3일 전",
                tags: ["Swift"]
            )
        ]
        
        Group {
            CompanyPostsViewControllerRepresentable(posts: mockPosts)
                .previewDisplayName("기업별 게시글")
            
            CompanyPostsViewControllerRepresentable(posts: mockPosts)
                .preferredColorScheme(.dark)
                .previewDisplayName("기업별 게시글 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct CompanyPostsViewControllerRepresentable: UIViewControllerRepresentable {
    let posts: [BlogPost]
    
    func makeUIViewController(context: Context) -> UINavigationController {
        let vc = CompanyPostsViewController(posts: posts)
        return UINavigationController(rootViewController: vc)
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}
#endif
