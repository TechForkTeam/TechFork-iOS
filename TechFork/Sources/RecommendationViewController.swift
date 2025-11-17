import UIKit

// MARK: - Recommendation View Controller (추천 탭)

class RecommendationViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "sparkles")
        imageView.tintColor = .systemBlue
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let headerTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "AI 추천 게시글"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let headerSubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "관심사 기반 맞춤 추천"
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let refreshButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        button.tintColor = .systemBlue
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let keywordScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let keywordStackView: UIStackView = {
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
    
    private var allPosts: [BlogPost] = []
    private var filteredPosts: [BlogPost] = []
    private let keywords = ["전체", "Swift", "iOS", "SwiftUI", "AI", "디자인", "아키텍처"]
    private var selectedKeyword: String = "전체"
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupKeywords()
        loadRecommendedPosts()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(headerView)
        headerView.addSubview(headerIconView)
        headerView.addSubview(headerTitleLabel)
        headerView.addSubview(headerSubtitleLabel)
        headerView.addSubview(refreshButton)
        view.addSubview(keywordScrollView)
        keywordScrollView.addSubview(keywordStackView)
        view.addSubview(tableView)
        
        // 새로고침 버튼 액션 추가
        refreshButton.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            headerIconView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            headerIconView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            headerIconView.widthAnchor.constraint(equalToConstant: 40),
            headerIconView.heightAnchor.constraint(equalToConstant: 40),
            
            headerTitleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            headerTitleLabel.leadingAnchor.constraint(equalTo: headerIconView.trailingAnchor, constant: 12),
            headerTitleLabel.trailingAnchor.constraint(equalTo: refreshButton.leadingAnchor, constant: -12),
            
            refreshButton.centerYAnchor.constraint(equalTo: headerIconView.centerYAnchor),
            refreshButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            refreshButton.widthAnchor.constraint(equalToConstant: 32),
            refreshButton.heightAnchor.constraint(equalToConstant: 32),
            
            headerSubtitleLabel.topAnchor.constraint(equalTo: headerTitleLabel.bottomAnchor, constant: 4),
            headerSubtitleLabel.leadingAnchor.constraint(equalTo: headerTitleLabel.leadingAnchor),
            headerSubtitleLabel.trailingAnchor.constraint(equalTo: headerTitleLabel.trailingAnchor),
            headerSubtitleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),
            
            keywordScrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 12),
            keywordScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            keywordScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            keywordScrollView.heightAnchor.constraint(equalToConstant: 40),
            
            keywordStackView.topAnchor.constraint(equalTo: keywordScrollView.topAnchor),
            keywordStackView.leadingAnchor.constraint(equalTo: keywordScrollView.leadingAnchor, constant: 16),
            keywordStackView.trailingAnchor.constraint(equalTo: keywordScrollView.trailingAnchor, constant: -16),
            keywordStackView.bottomAnchor.constraint(equalTo: keywordScrollView.bottomAnchor),
            keywordStackView.heightAnchor.constraint(equalTo: keywordScrollView.heightAnchor),
            
            tableView.topAnchor.constraint(equalTo: keywordScrollView.bottomAnchor, constant: 8),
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
    
    private func setupKeywords() {
        keywords.forEach { keyword in
            let button = createKeywordButton(title: keyword)
            keywordStackView.addArrangedSubview(button)
        }
        
        // 첫 번째 버튼(전체) 선택 상태로 설정
        if let firstButton = keywordStackView.arrangedSubviews.first as? UIButton {
            updateButtonStyle(firstButton, isSelected: true)
        }
    }
    
    private func createKeywordButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.layer.cornerRadius = 16
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        button.addTarget(self, action: #selector(keywordButtonTapped(_:)), for: .touchUpInside)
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
    
    // MARK: - Data
    
    private func loadRecommendedPosts() {
        allPosts = [
            BlogPost(
                id: "1",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "AI 기반 추천 시스템 구축하기",
                summary: "머신러닝을 활용한 개인화 추천 시스템 개발기...",
                author: "네이버",
                date: "1일 전",
                tags: ["AI", "Swift"]
            ),
            BlogPost(
                id: "2",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "SwiftUI로 만드는 반응형 UI",
                summary: "SwiftUI의 강력한 기능을 활용한 UI 개발 팁...",
                author: "카카오",
                date: "2일 전",
                tags: ["SwiftUI", "iOS"]
            ),
            BlogPost(
                id: "3",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "Combine 프레임워크 완벽 가이드",
                summary: "Combine을 활용한 반응형 프로그래밍 패턴...",
                author: "토스",
                date: "3일 전",
                tags: ["Swift", "iOS"]
            ),
            BlogPost(
                id: "4",
                blogName: "배달의민족",
                blogIconColor: .systemTeal,
                title: "Core Data 실전 활용법",
                summary: "대용량 데이터를 효율적으로 관리하는 방법...",
                author: "배달의민족",
                date: "4일 전",
                tags: ["iOS", "아키텍처"]
            ),
            BlogPost(
                id: "5",
                blogName: "쿠팡",
                blogIconColor: .systemBlue,
                title: "Unit Test 작성 가이드",
                summary: "안정적인 앱을 위한 테스트 작성 방법...",
                author: "쿠팡",
                date: "5일 전",
                tags: ["Swift", "iOS"]
            ),
            BlogPost(
                id: "6",
                blogName: "네이버",
                blogIconColor: .systemGreen,
                title: "디자인 시스템 구축하기",
                summary: "일관된 사용자 경험을 위한 디자인 시스템...",
                author: "네이버",
                date: "6일 전",
                tags: ["디자인", "iOS"]
            ),
            BlogPost(
                id: "7",
                blogName: "카카오",
                blogIconColor: .systemYellow,
                title: "Clean Architecture 실전 적용",
                summary: "확장 가능한 앱 아키텍처 설계 방법...",
                author: "카카오",
                date: "1주 전",
                tags: ["아키텍처", "Swift"]
            ),
            BlogPost(
                id: "8",
                blogName: "토스",
                blogIconColor: .systemIndigo,
                title: "SwiftUI 애니메이션 마스터하기",
                summary: "부드럽고 자연스러운 애니메이션 구현...",
                author: "토스",
                date: "1주 전",
                tags: ["SwiftUI", "디자인"]
            )
        ]
        
        filteredPosts = allPosts
        tableView.reloadData()
    }
    
    // MARK: - Actions
    
    @objc private func refreshButtonTapped() {
        // 버튼 회전 애니메이션
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseInOut) {
            self.refreshButton.transform = CGAffineTransform(rotationAngle: .pi)
        } completion: { _ in
            UIView.animate(withDuration: 0.5) {
                self.refreshButton.transform = CGAffineTransform(rotationAngle: .pi * 2)
            } completion: { _ in
                self.refreshButton.transform = .identity
            }
        }
        
        // TODO: 서버에서 새로운 추천 게시글 가져오기
        print("🔄 서버에서 새로운 추천 게시글을 가져옵니다...")
        
        // 임시: 0.5초 후에 게시글 다시 로드 (서버 호출 시뮬레이션)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.loadRecommendedPosts()
            
            // 필터링 다시 적용
            if self?.selectedKeyword != "전체" {
                if let keyword = self?.selectedKeyword {
                    self?.filteredPosts = self?.allPosts.filter { post in
                        post.tags.contains(keyword)
                    } ?? []
                }
            }
            
            self?.tableView.reloadData()
            
            // 성공 피드백
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            print("✅ 새로운 추천 게시글을 불러왔습니다!")
        }
    }
    
    @objc private func keywordButtonTapped(_ sender: UIButton) {
        guard let keyword = sender.title(for: .normal) else { return }
        
        selectedKeyword = keyword
        
        // 모든 버튼 스타일 초기화
        keywordStackView.arrangedSubviews.forEach { view in
            if let button = view as? UIButton {
                updateButtonStyle(button, isSelected: false)
            }
        }
        
        // 선택된 버튼 강조
        updateButtonStyle(sender, isSelected: true)
        
        // 필터링
        if keyword == "전체" {
            filteredPosts = allPosts
        } else {
            filteredPosts = allPosts.filter { post in
                post.tags.contains(keyword)
            }
        }
        
        tableView.reloadData()
    }
}

// MARK: - UITableViewDelegate & DataSource

extension RecommendationViewController: UITableViewDelegate, UITableViewDataSource {
    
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
struct RecommendationViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            RecommendationViewControllerRepresentable()
                .previewDisplayName("추천 탭")
            
            RecommendationViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("추천 탭 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct RecommendationViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> RecommendationViewController {
        return RecommendationViewController()
    }
    
    func updateUIViewController(_ uiViewController: RecommendationViewController, context: Context) {
        // No updates needed
    }
}
#endif
