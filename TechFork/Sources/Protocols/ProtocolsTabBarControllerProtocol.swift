import UIKit

// MARK: - Tab Bar Controller Protocol

/// 탭바 컨트롤러 프로토콜
protocol TabBarControllerProtocol: AnyObject {
    var customTabBarView: UIView { get }
    var tabBarButtons: [UIButton] { get set }
    
    func setupViewControllers()
    func setupCustomTabBar()
    func updateTabSelection(selectedIndex: Int)
}
