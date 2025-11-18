import UIKit
import WebKit

// MARK: - Blog Detail ViewController Protocol

/// 블로그 상세 화면 프로토콜
protocol BlogDetailViewControllerProtocol: BaseViewControllerProtocol {
    var blogDetail: BlogDetail { get }
    var isBookmarked: Bool { get set }
    var webView: WKWebView { get }
    
    func loadWebContent()
    func toggleBookmark()
    func showLoadError()
}
