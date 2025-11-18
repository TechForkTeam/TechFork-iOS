import Foundation

// MARK: - User Model

struct User {
    let id: String
    var name: String
    var email: String
    var profileImageURL: String?
    var selectedCategories: Set<String>
    var selectedSubcategories: Set<String>
    var bookmarkedPostIds: Set<String>
    
    // 통계
    var bookmarkCount: Int {
        return bookmarkedPostIds.count
    }
    
    var interestTagCount: Int {
        return selectedSubcategories.count
    }
    
    init(id: String, name: String, email: String) {
        self.id = id
        self.name = name
        self.email = email
        self.selectedCategories = []
        self.selectedSubcategories = []
        self.bookmarkedPostIds = []
    }
}
