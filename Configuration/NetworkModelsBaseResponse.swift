import Foundation

// MARK: - Base Response

struct BaseResponse<T: Codable>: Codable {
    let isSuccess: Bool
    let code: String
    let message: String
    let data: T?
}

struct EmptyData: Codable {}

// MARK: - Network Error

enum NetworkError: Error, LocalizedError {
    case serverError(String)
    case decodingError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .serverError(let message):
            return message
        case .decodingError:
            return "데이터 파싱 오류"
        case .unknown:
            return "알 수 없는 오류"
        }
    }
}

// MARK: - Onboarding Models

struct InterestCategoriesResponse: Codable {
    let categories: [InterestCategoryDTO]
}

struct InterestCategoryDTO: Codable {
    let category: String
    let displayName: String
    let keywords: [InterestKeywordDTO]
}

struct InterestKeywordDTO: Codable {
    let keyword: String
    let displayName: String
}

struct SaveInterestsRequest: Codable {
    let interests: [InterestItemDTO]
}

struct InterestItemDTO: Codable {
    let category: String
    let keywords: [String]
}

// MARK: - Post Models

struct PostDetailResponse: Codable {
    let id: Int
    let title: String
    let summary: String
    let company: String
    let url: String
    let logoUrl: String
    let publishedAt: String
    let keywords: [String]
}

struct PostListResponse: Codable {
    let posts: [PostItemDTO]
    let lastPostId: Int?
    let hasNext: Bool
}

struct PostItemDTO: Codable {
    let id: Int
    let title: String
    let company: String
    let url: String
    let logoUrl: String
    let publishedAt: String
    let keywords: [String]
}

struct CompaniesResponse: Codable {
    let companies: [String]
}

// MARK: - User Models

struct UserInterestsResponse: Codable {
    let interests: [InterestItemDTO]
}

// MARK: - Activity Models

struct SaveSearchRequest: Codable {
    let searchWord: String
    let searchedAt: String
}

struct SaveReadPostRequest: Codable {
    let postId: Int
    let readAt: String
    let readDurationSeconds: Int
}

struct BookmarkRequest: Codable {
    let postId: Int
}

struct BookmarkListResponse: Codable {
    let bookmarks: [BookmarkItemDTO]
    let lastBookmarkId: Int?
    let hasNext: Bool
}

struct BookmarkItemDTO: Codable {
    let bookmarkId: Int
    let postId: Int
    let title: String
    let url: String
    let companyName: String
    let logoUrl: String
    let publishedAt: String
}

// MARK: - Sort Type

enum SortBy: String, Codable {
    case latest = "LATEST"
    case popular = "POPULAR"
}
