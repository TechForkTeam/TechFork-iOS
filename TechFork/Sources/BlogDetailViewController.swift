import UIKit
import WebKit

// MARK: - Blog Detail Model

struct BlogDetail {
    let id: String
    let blogName: String
    let blogIconColor: UIColor
    let title: String
    let author: String
    let date: String
    let url: String
    let summary: String
    let fullContent: String?
}

// MARK: - Blog Detail View Controller

class BlogDetailViewController: UIViewController {
    
    // MARK: - Tab Type
    private enum TabType: Int {
        case content = 0
        case summary = 1
    }
    
    // MARK: - Properties
    
    private let blogDetail: BlogDetail
    private var currentTab: TabType = .content
    private var isBookmarked: Bool = false
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.backgroundColor = .systemBackground
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemBackground.withAlphaComponent(0.9)
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var bookmarkButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "bookmark"), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemBackground.withAlphaComponent(0.9)
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(bookmarkTapped), for: .touchUpInside)
        return button
    }()
    
    // 헤더 섹션
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let blogIconView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let blogNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // 탭 섹션
    private let tabContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var contentTabButton: UIButton = {
        let button = createTabButton(title: "본문")
        button.tag = TabType.content.rawValue
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var summaryTabButton: UIButton = {
        let button = createTabButton(title: "요약")
        button.tag = TabType.summary.rawValue
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
        return button
    }()
    
    private let tabIndicatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var tabIndicatorLeadingConstraint: NSLayoutConstraint?
    
    // 콘텐츠 섹션
    private let webViewContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.scrollView.isScrollEnabled = false
        webView.translatesAutoresizingMaskIntoConstraints = false
        return webView
    }()
    
    private let summaryContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.font = .nanumSquareNeoRegular(18)
        label.textColor = .label
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private var webViewHeightConstraint: NSLayoutConstraint?
    private var webViewContainerBottomConstraint: NSLayoutConstraint?
    private var summaryContainerBottomConstraint: NSLayoutConstraint?
    
    // MARK: - Initialization
    
    init(blogDetail: BlogDetail) {
        self.blogDetail = blogDetail
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureContent()
        loadWebContent()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // 헤더
        contentView.addSubview(headerView)
        headerView.addSubview(blogIconView)
        headerView.addSubview(blogNameLabel)
        headerView.addSubview(titleLabel)
        headerView.addSubview(authorLabel)
        headerView.addSubview(dateLabel)
        
        // 탭
        contentView.addSubview(tabContainerView)
        tabContainerView.addSubview(contentTabButton)
        tabContainerView.addSubview(summaryTabButton)
        tabContainerView.addSubview(tabIndicatorView)
        
        // 콘텐츠
        contentView.addSubview(webViewContainer)
        webViewContainer.addSubview(webView)
        webViewContainer.addSubview(loadingIndicator)
        
        contentView.addSubview(summaryContainer)
        summaryContainer.addSubview(summaryLabel)
        
        view.addSubview(closeButton)
        view.addSubview(bookmarkButton)
        
        setupConstraints()
        updateTabUI(animated: false)
    }
    
    private func setupConstraints() {
        let safeArea = view.safeAreaLayoutGuide
        
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Close Button
            closeButton.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 40),
            closeButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Bookmark Button
            bookmarkButton.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 16),
            bookmarkButton.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),
            bookmarkButton.widthAnchor.constraint(equalToConstant: 40),
            bookmarkButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Header
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Blog Icon
            blogIconView.topAnchor.constraint(equalTo: headerView.topAnchor),
            blogIconView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            blogIconView.widthAnchor.constraint(equalToConstant: 32),
            blogIconView.heightAnchor.constraint(equalToConstant: 32),
            
            // Blog Name
            blogNameLabel.centerYAnchor.constraint(equalTo: blogIconView.centerYAnchor),
            blogNameLabel.leadingAnchor.constraint(equalTo: blogIconView.trailingAnchor, constant: 8),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: blogIconView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            
            // Author
            authorLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            authorLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            
            // Date
            dateLabel.centerYAnchor.constraint(equalTo: authorLabel.centerYAnchor),
            dateLabel.leadingAnchor.constraint(equalTo: authorLabel.trailingAnchor, constant: 8),
            
            authorLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor),
            
            // Tab Container
            tabContainerView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 20),
            tabContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            tabContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            tabContainerView.heightAnchor.constraint(equalToConstant: 48),
            
            // Tab Buttons
            contentTabButton.topAnchor.constraint(equalTo: tabContainerView.topAnchor),
            contentTabButton.leadingAnchor.constraint(equalTo: tabContainerView.leadingAnchor),
            contentTabButton.widthAnchor.constraint(equalTo: tabContainerView.widthAnchor, multiplier: 0.5),
            contentTabButton.heightAnchor.constraint(equalToConstant: 48),
            
            summaryTabButton.topAnchor.constraint(equalTo: tabContainerView.topAnchor),
            summaryTabButton.leadingAnchor.constraint(equalTo: contentTabButton.trailingAnchor),
            summaryTabButton.trailingAnchor.constraint(equalTo: tabContainerView.trailingAnchor),
            summaryTabButton.heightAnchor.constraint(equalToConstant: 48),
            
            // Tab Indicator
            tabIndicatorView.bottomAnchor.constraint(equalTo: tabContainerView.bottomAnchor),
            tabIndicatorView.widthAnchor.constraint(equalTo: tabContainerView.widthAnchor, multiplier: 0.5),
            tabIndicatorView.heightAnchor.constraint(equalToConstant: 2),
            
            // WebView Container
            webViewContainer.topAnchor.constraint(equalTo: tabContainerView.bottomAnchor, constant: 16),
            webViewContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            webViewContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            // WebView
            webView.topAnchor.constraint(equalTo: webViewContainer.topAnchor),
            webView.leadingAnchor.constraint(equalTo: webViewContainer.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: webViewContainer.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: webViewContainer.bottomAnchor),
            
            // Summary Container
            summaryContainer.topAnchor.constraint(equalTo: tabContainerView.bottomAnchor, constant: 16),
            summaryContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            summaryContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            // Summary Label
            summaryLabel.topAnchor.constraint(equalTo: summaryContainer.topAnchor, constant: 16),
            summaryLabel.leadingAnchor.constraint(equalTo: summaryContainer.leadingAnchor, constant: 16),
            summaryLabel.trailingAnchor.constraint(equalTo: summaryContainer.trailingAnchor, constant: -16),
            summaryLabel.bottomAnchor.constraint(equalTo: summaryContainer.bottomAnchor, constant: -16),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: webViewContainer.centerXAnchor),
            loadingIndicator.topAnchor.constraint(equalTo: webViewContainer.topAnchor, constant: 40)
        ])
        
        tabIndicatorLeadingConstraint = tabIndicatorView.leadingAnchor.constraint(equalTo: tabContainerView.leadingAnchor)
        tabIndicatorLeadingConstraint?.isActive = true
        
        // 컨테이너 바텀 제약 조건 설정
        webViewContainerBottomConstraint = webViewContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        summaryContainerBottomConstraint = summaryContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        
        // 초기 상태는 본문 탭이므로 webViewContainer를 활성화
        webViewContainerBottomConstraint?.isActive = true
    }
    
    private func configureContent() {
        blogIconView.backgroundColor = blogDetail.blogIconColor
        blogNameLabel.text = blogDetail.blogName
        titleLabel.text = blogDetail.title
        authorLabel.text = blogDetail.author
        dateLabel.text = blogDetail.date
        summaryLabel.text = blogDetail.summary
    }
    
    private func loadWebContent() {
        loadingIndicator.startAnimating()
        
        guard let url = URL(string: blogDetail.url) else {
            showLoadError()
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    private func showLoadError() {
        loadingIndicator.stopAnimating()
        
        let alert = UIAlertController(
            title: "로딩 실패",
            message: "블로그 콘텐츠를 불러올 수 없습니다.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Tab Management
    
    private func createTabButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitleColor(.secondaryLabel, for: .normal)
        button.setTitleColor(.label, for: .selected)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    @objc private func tabTapped(_ sender: UIButton) {
        guard let newTab = TabType(rawValue: sender.tag) else { return }
        
        currentTab = newTab
        updateTabUI(animated: true)
        
        // 햅틱 피드백
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
    
    private func updateTabUI(animated: Bool) {
        let isContentTab = currentTab == .content
        
        contentTabButton.isSelected = isContentTab
        summaryTabButton.isSelected = !isContentTab
        
        webViewContainer.isHidden = !isContentTab
        summaryContainer.isHidden = isContentTab
        
        // contentView의 bottom을 적절한 컨테이너에 연결
        webViewContainerBottomConstraint?.isActive = isContentTab
        summaryContainerBottomConstraint?.isActive = !isContentTab
        
        // 요약 탭으로 전환할 때 스크롤을 상단으로 이동
        if !isContentTab {
            scrollView.setContentOffset(.zero, animated: animated)
        }
        
        let indicatorOffset = isContentTab ? 0 : view.bounds.width / 2
        tabIndicatorLeadingConstraint?.constant = indicatorOffset
        
        if animated {
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
                self.view.layoutIfNeeded()
            }
        } else {
            view.layoutIfNeeded()
        }
    }
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func bookmarkTapped() {
        // 북마크 상태 토글
        isBookmarked.toggle()
        
        // 버튼 아이콘 및 색상 업데이트
        let iconName = isBookmarked ? "bookmark.fill" : "bookmark"
        bookmarkButton.setImage(UIImage(systemName: iconName), for: .normal)
        bookmarkButton.tintColor = isBookmarked ? .systemBlue : .label
        
        // 애니메이션 효과
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseInOut) {
            self.bookmarkButton.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                self.bookmarkButton.transform = .identity
            }
        }
        
        // 햅틱 피드백
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // TODO: 서버에 북마크 상태 저장
        if isBookmarked {
            print("✅ 북마크에 추가: \(blogDetail.title)")
        } else {
            print("❌ 북마크에서 제거: \(blogDetail.title)")
        }
    }
}

// MARK: - WKNavigationDelegate

extension BlogDetailViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingIndicator.stopAnimating()
        
        // 웹뷰 높이 계산 및 스크롤 가능하도록 설정
        webView.evaluateJavaScript("document.body.scrollHeight") { [weak self] (height, error) in
            guard let self = self, let height = height as? CGFloat else { return }
            
            // 웹뷰 높이를 콘텐츠 높이에 맞춤
            self.webViewHeightConstraint?.isActive = false
            self.webViewHeightConstraint = self.webView.heightAnchor.constraint(equalToConstant: height)
            self.webViewHeightConstraint?.isActive = true
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showLoadError()
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct BlogDetailViewController_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            BlogDetailViewControllerRepresentable()
                .previewDisplayName("블로그 상세")
            
            BlogDetailViewControllerRepresentable()
                .preferredColorScheme(.dark)
                .previewDisplayName("블로그 상세 - 다크모드")
        }
    }
}

@available(iOS 13.0, *)
struct BlogDetailViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> BlogDetailViewController {
        let mockBlogDetail = BlogDetail(
            id: "1",
            blogName: "tech.kakao.com",
            blogIconColor: .systemYellow,
            title: "iOS 개발자가 알아야 할 SwiftUI의 새로운 기능들",
            author: "홍길동",
            date: "2025.11.11",
            url: "https://tech.kakao.com",
            summary: "2025년 WWDC에서 발표된 SwiftUI의 새로운 기능들을 자세히 살펴봅니다. 이번 업데이트에서는 성능 개선과 함께 더욱 강력한 UI 컴포넌트들이 추가되었습니다. 특히 새로운 애니메이션 시스템과 레이아웃 엔진은 더욱 부드러운 사용자 경험을 제공합니다.",
            fullContent: nil
        )
        return BlogDetailViewController(blogDetail: mockBlogDetail)
    }
    
    func updateUIViewController(_ uiViewController: BlogDetailViewController, context: Context) {
        // No updates needed
    }
}
#endif
