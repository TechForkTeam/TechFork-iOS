import Foundation

// MARK: - Search History

struct SaveSearchRequest: Encodable {
    let searchWord: String
    let searchedAt: String
}

// MARK: - Read Post

struct SaveReadPostRequest: Encodable {
    let postId: Int
    let readAt: String
    let readDurationSeconds: Int
}

// MARK: - Bookmark

struct BookmarkRequest: Encodable {
    let postId: Int
}

struct Bookmark: Decodable {
    let bookmarkId: Int
    let postId: Int
    let title: String
    let url: String
    let companyName: String
    let logoUrl: String
    let publishedAt: String
}

struct BookmarksResponse: Decodable {
    let bookmarks: [Bookmark]
    let lastBookmarkId: Int?
    let hasNext: Bool
}
