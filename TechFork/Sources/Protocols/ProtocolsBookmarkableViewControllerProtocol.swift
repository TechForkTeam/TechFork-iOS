import Foundation

// MARK: - Bookmark Protocol

/// 북마크 기능이 있는 ViewController 프로토콜
protocol BookmarkableViewControllerProtocol: AnyObject {
    var bookmarkedPosts: [BlogPost] { get set }
    
    func addBookmark(_ post: BlogPost)
    func removeBookmark(at index: Int)
    func updateUI()
}
