import UIKit

// MARK: - Search Protocol

/// 검색 기능이 있는 ViewController 프로토콜
protocol SearchableViewControllerProtocol: AnyObject {
    var searchBar: UISearchBar { get }
    
    func performSearch(query: String)
    func clearSearch()
}
