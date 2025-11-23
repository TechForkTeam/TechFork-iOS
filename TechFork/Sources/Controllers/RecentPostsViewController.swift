import UIKit

// MARK: - Recent Posts View Controller (최근 생성된 게시글)

class RecentPostsViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let sortControlContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let sortControl: UISegmentedControl = {
        let items = ["최신순", "인기순"]
        let control = UISegmentedControl(items: items)
        control.selectedSegmentIndex = 0
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    // MARK: - Properties
    
    private var posts: [BlogPost]
    private var sortedPosts: [BlogPost]
    
    // MARK: - Initialization
    
    init(posts: [BlogPost]) {
        self.posts = posts
        self.sortedPosts = posts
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
        sortPosts()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "최근 생성된 게시글"
        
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
        
        // 정렬 컨트롤 설정
        sortControl.addTarget(self, action: #selector(sortChanged), for: .valueChanged)
        
        view.addSubview(sortControlContainer)
        sortControlContainer.addSubview(sortControl)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            sortControlContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            sortControlContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sortControlContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sortControlContainer.heightAnchor.constraint(equalToConstant: 60),
            
            sortControl.centerYAnchor.constraint(equalTo: sortControlContainer.centerYAnchor),
            sortControl.leadingAnchor.constraint(equalTo: sortControlContainer.leadingAnchor, constant: 16),
            sortControl.trailingAnchor.constraint(equalTo: sortControlContainer.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: sortControlContainer.bottomAnchor),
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
    
    private func sortPosts() {
        switch sortControl.selectedSegmentIndex {
        case 0: // 최신순
            sortedPosts = posts.sorted { post1, post2 in
                // 실제로는 날짜로 정렬해야 하지만, 여기서는 ID로 정렬
                return post1.id > post2.id
            }
        case 1: // 인기순
            sortedPosts = posts.shuffled() // 임시로 섞기
        default:
            sortedPosts = posts
        }
        
        tableView.reloadData()
    }
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func sortChanged() {
        sortPosts()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension RecentPostsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sortedPosts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BlogPostCell.identifier, for: indexPath) as? BlogPostCell else {
            return UITableViewCell()
        }
        
        let post = sortedPosts[indexPath.row]
        cell.configure(with: post)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let post = sortedPosts[indexPath.row]
        
        let detailVC = PostDetailViewController(post: post)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct RecentPostsViewController_Previews: PreviewProvider {
    static var previews: some View {
        let mockPosts = [
            BlogPost(
                id: "1",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "최근 글",
                summary: "최근에 올라온 글입니다...",
                author: "카카오",
                date: "3일 전",
                tags: ["Swift"]
            )
        ]
        
        Group {
            RecentPostsViewControllerRepresentable(posts: mockPosts)
                .previewDisplayName("최근 생성된 게시글")
            
            RecentPostsViewControllerRepresentable(posts: mockPosts)
                .preferredColorScheme(.dark)
                .previewDisplayName("최근 생성된 게시글 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct RecentPostsViewControllerRepresentable: UIViewControllerRepresentable {
    let posts: [BlogPost]
    
    func makeUIViewController(context: Context) -> UINavigationController {
        let vc = RecentPostsViewController(posts: posts)
        return UINavigationController(rootViewController: vc)
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}
#endif
