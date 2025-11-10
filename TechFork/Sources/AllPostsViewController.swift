import UIKit

// MARK: - All Posts View Controller

class AllPostsViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    // MARK: - Properties
    
    private let sectionTitle: String
    private var posts: [BlogPost]
    
    // MARK: - Initialization
    
    init(sectionTitle: String, posts: [BlogPost]) {
        self.sectionTitle = sectionTitle
        self.posts = posts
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
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = sectionTitle
        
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
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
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
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDelegate & DataSource

extension AllPostsViewController: UITableViewDelegate, UITableViewDataSource {
    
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
        print("선택된 글: \(post.title)")
        // TODO: 상세 화면으로 이동
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct AllPostsViewController_Previews: PreviewProvider {
    static var previews: some View {
        let mockPosts = [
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
            )
        ]
        
        Group {
            AllPostsViewControllerRepresentable(posts: mockPosts)
                .previewDisplayName("전체 게시글")
            
            AllPostsViewControllerRepresentable(posts: mockPosts)
                .preferredColorScheme(.dark)
                .previewDisplayName("전체 게시글 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct AllPostsViewControllerRepresentable: UIViewControllerRepresentable {
    let posts: [BlogPost]
    
    func makeUIViewController(context: Context) -> UINavigationController {
        let vc = AllPostsViewController(sectionTitle: "전체 게시글", posts: posts)
        return UINavigationController(rootViewController: vc)
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
        // No updates needed
    }
}
#endif
