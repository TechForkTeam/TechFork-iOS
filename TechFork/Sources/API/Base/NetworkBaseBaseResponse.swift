import Foundation

// MARK: - Base Response

struct BaseResponse<T: Decodable>: Decodable {
    let isSuccess: Bool
    let code: String
    let message: String
    let data: T?
}

struct EmptyResponse: Decodable {}

// MARK: - Pagination

struct PaginatedResponse<T: Decodable>: Decodable {
    let posts: [T]
    let lastPostId: Int?
    let hasNext: Bool
}

struct BookmarkPaginatedResponse<T: Decodable>: Decodable {
    let bookmarks: [T]
    let lastBookmarkId: Int?
    let hasNext: Bool
}
