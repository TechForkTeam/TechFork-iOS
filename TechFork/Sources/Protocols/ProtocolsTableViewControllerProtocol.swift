import UIKit

// MARK: - Table View Controller Protocol

/// 테이블뷰를 사용하는 ViewController 프로토콜
protocol TableViewControllerProtocol: BaseViewControllerProtocol {
    var tableView: UITableView { get }
    
    func setupTableView()
    func registerCells()
    func reloadData()
}

// MARK: - Default Implementations

extension TableViewControllerProtocol {
    func reloadData() {
        tableView.reloadData()
    }
}
