import UIKit

// MARK: - My Page ViewController Protocol

/// 마이페이지 화면 프로토콜
protocol MyPageViewControllerProtocol: BaseViewControllerProtocol {
    var scrollView: UIScrollView { get }
    var profileImageView: UIImageView { get }
    var userNameLabel: UILabel { get }
    var userEmailLabel: UILabel { get }
    
    func setupStats()
    func setupSettings()
    func setupAppInfo()
}
