import UIKit

// MARK: - Navigation Protocol

/// 네비게이션 기능이 있는 ViewController 프로토콜
protocol NavigatableViewControllerProtocol: AnyObject {
    var navigationBar: UIView { get }
    var backButton: UIButton { get }
    var navigationTitleLabel: UILabel { get }
    
    func setupNavigationBar()
    func backButtonTapped()
}
