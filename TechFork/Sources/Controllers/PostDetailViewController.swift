import UIKit
import WebKit
import RxSwift

// MARK: - Post Detail View Controller

class PostDetailViewController: UIViewController {
    
    // MARK: - Properties
    
    private let post: BlogPost
    private let activityService = ActivityService<NetworkProvider<ActivityAPI>>()
    private let disposeBag = DisposeBag()
    private var isBookmarked: Bool
    
    // MARK: - UI Components
    
    private let webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.translatesAutoresizingMaskIntoConstraints = false
        return webView
    }()
    
    private let tagsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let tagsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private lazy var bookmarkButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            image: UIImage(systemName: isBookmarked ? "bookmark.fill" : "bookmark"),
            style: .plain,
            target: self,
            action: #selector(bookmarkTapped)
        )
        return button
    }()
    
    private lazy var shareButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            style: .plain,
            target: self,
            action: #selector(shareTapped)
        )
        return button
    }()
    
    // MARK: - Initialization
    
    init(post: BlogPost) {
        self.post = post
        self.isBookmarked = post.isBookmarked
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        loadWebContent()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - Setup
    
    private var tagsContainerHeightConstraint: NSLayoutConstraint?
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(tagsContainerView)
        tagsContainerView.addSubview(tagsStackView)
        view.addSubview(webView)
        view.addSubview(loadingIndicator)
        
        tagsContainerHeightConstraint = tagsContainerView.heightAnchor.constraint(equalToConstant: post.tags.isEmpty ? 0 : 44)
        
        NSLayoutConstraint.activate([
            tagsContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tagsContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tagsContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tagsContainerHeightConstraint!,
            
            tagsStackView.topAnchor.constraint(equalTo: tagsContainerView.topAnchor, constant: 8),
            tagsStackView.leadingAnchor.constraint(equalTo: tagsContainerView.leadingAnchor),
            tagsStackView.trailingAnchor.constraint(equalTo: tagsContainerView.trailingAnchor),
            tagsStackView.bottomAnchor.constraint(equalTo: tagsContainerView.bottomAnchor, constant: -8),
            
            webView.topAnchor.constraint(equalTo: tagsContainerView.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        webView.navigationDelegate = self
        setupTags()
    }
    
    private func setupTags() {
        guard !post.tags.isEmpty else { return }
        
        // 먼저 한 줄로 시작
        let firstRow = createTagRow(tags: post.tags)
        tagsStackView.addArrangedSubview(firstRow)
        
        // 레이아웃 후 너비 확인하여 2줄로 재구성
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            let containerWidth = self.view.bounds.width
            if let scrollView = firstRow as? UIScrollView,
               let rowStack = scrollView.subviews.first,
               containerWidth > 0 && rowStack.bounds.width > containerWidth - 32 {
                // 한 줄이 넘치면 2줄로 재구성
                self.tagsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
                
                let midIndex = (self.post.tags.count + 1) / 2
                let firstRowTags = Array(self.post.tags.prefix(midIndex))
                let secondRowTags = Array(self.post.tags.suffix(from: midIndex))
                
                let newFirstRow = self.createTagRow(tags: firstRowTags)
                self.tagsStackView.addArrangedSubview(newFirstRow)
                
                if !secondRowTags.isEmpty {
                    let secondRow = self.createTagRow(tags: secondRowTags)
                    self.tagsStackView.addArrangedSubview(secondRow)
                }
                
                // 높이를 2줄로 변경
                self.tagsContainerHeightConstraint?.constant = 84
            }
        }
    }
    
    private func createTagRow(tags: [String]) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        let rowStack = UIStackView()
        rowStack.axis = .horizontal
        rowStack.spacing = 8
        rowStack.alignment = .center
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.addSubview(rowStack)
        
        NSLayoutConstraint.activate([
            rowStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            rowStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            rowStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            rowStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            rowStack.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
        ])
        
        for tag in tags {
            let paddingView = UIView()
            paddingView.translatesAutoresizingMaskIntoConstraints = false
            paddingView.backgroundColor = .systemBlue.withAlphaComponent(0.1)
            paddingView.layer.cornerRadius = 12
            paddingView.clipsToBounds = true
            
            let label = UILabel()
            label.text = tag
            label.font = .systemFont(ofSize: 12, weight: .medium)
            label.textColor = .systemBlue
            label.translatesAutoresizingMaskIntoConstraints = false
            
            paddingView.addSubview(label)
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: paddingView.topAnchor, constant: 6),
                label.bottomAnchor.constraint(equalTo: paddingView.bottomAnchor, constant: -6),
                label.leadingAnchor.constraint(equalTo: paddingView.leadingAnchor, constant: 12),
                label.trailingAnchor.constraint(equalTo: paddingView.trailingAnchor, constant: -12)
            ])
            
            rowStack.addArrangedSubview(paddingView)
        }
        
        return scrollView
    }
    
    private func setupNavigationBar() {
        title = post.blogName ?? ""
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItems = [shareButton, bookmarkButton]
        
        // 뒤로가기 버튼
        let backButton = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )
        navigationItem.leftBarButtonItem = backButton
    }
    
    // MARK: - Web Content
    
    private func loadWebContent() {
        guard let urlString = post.url, let url = URL(string: urlString) else {
            showLoadError()
            return
        }
        
        loadingIndicator.startAnimating()
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    private func showLoadError() {
        let alert = UIAlertController(
            title: "오류",
            message: "페이지를 불러올 수 없습니다",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "확인", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    
    @objc private func backTapped() {
        if let navController = navigationController {
            if navController.viewControllers.count > 1 {
                navController.popViewController(animated: true)
            } else {
                dismiss(animated: true)
            }
        } else {
            dismiss(animated: true)
        }
    }
    
    @objc private func bookmarkTapped() {
        guard let postId = Int(post.id) else { return }
        
        if isBookmarked {
            // 북마크 삭제
            activityService.deleteBookmark(postId: postId)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] _ in
                        self?.isBookmarked = false
                        self?.updateBookmarkButton()
                        self?.showToast("북마크가 삭제되었습니다")
                    },
                    onFailure: { [weak self] error in
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        } else {
            // 북마크 추가
            activityService.addBookmark(postId: postId)
                .observe(on: MainScheduler.instance)
                .subscribe(
                    onSuccess: { [weak self] _ in
                        self?.isBookmarked = true
                        self?.updateBookmarkButton()
                        self?.showToast("북마크에 추가되었습니다")
                    },
                    onFailure: { [weak self] error in
                        self?.showError(error)
                    }
                )
                .disposed(by: disposeBag)
        }
    }
    
    private func updateBookmarkButton() {
        bookmarkButton.image = UIImage(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
    }
    
    @objc private func shareTapped() {
        guard let urlString = post.url, let url = URL(string: urlString) else { return }
        
        let activityVC = UIActivityViewController(
            activityItems: [post.title, url],
            applicationActivities: nil
        )
        
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = shareButton
        }
        
        present(activityVC, animated: true)
    }
    
    private func showError(_ error: Error) {
        let message = (error as? NetworkError)?.localizedDescription ?? error.localizedDescription
        let alert = UIAlertController(title: "오류", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }
    
    private func showToast(_ message: String) {
        let toastLabel = UILabel()
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        toastLabel.textColor = .white
        toastLabel.textAlignment = .center
        toastLabel.font = .systemFont(ofSize: 14, weight: .medium)
        toastLabel.text = message
        toastLabel.alpha = 0
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(toastLabel)
        
        NSLayoutConstraint.activate([
            toastLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toastLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            toastLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 150),
            toastLabel.heightAnchor.constraint(equalToConstant: 35)
        ])
        
        // 패딩 추가
        toastLabel.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        
        UIView.animate(withDuration: 0.3, animations: {
            toastLabel.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, options: .curveEaseOut, animations: {
                toastLabel.alpha = 0
            }) { _ in
                toastLabel.removeFromSuperview()
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension PostDetailViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loadingIndicator.stopAnimating()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showLoadError()
    }
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadingIndicator.stopAnimating()
        showLoadError()
    }
}

// MARK: - Preview

#if DEBUG
import SwiftUI

@available(iOS 13.0, *)
struct PostDetailViewController_Previews: PreviewProvider {
    static var previews: some View {
        PostDetailViewControllerRepresentable()
            .previewDisplayName("게시글 상세")
    }
}

@available(iOS 13.0, *)
struct PostDetailViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let post = BlogPost(
            id: "1",
            blogName: "카카오",
            blogIconColor: .systemYellow,
            title: "테스트 게시글",
            summary: "테스트 요약",
            author: "카카오",
            date: "2024-01-01",
            tags: ["Swift", "iOS"],
            url: "https://tech.kakao.com",
            isBookmarked: false
        )
        let vc = PostDetailViewController(post: post)
        return UINavigationController(rootViewController: vc)
    }
    
    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}
}
#endif
