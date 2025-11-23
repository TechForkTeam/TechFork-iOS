import Foundation

// MARK: - Post Models

struct Post: Decodable {
    let id: Int
    let title: String
    let company: String
    let url: String
    let logoUrl: String
    let publishedAt: String
    let keywords: [String]
}

struct PostDetail: Decodable {
    let id: Int
    let title: String
    let summary: String
    let company: String
    let url: String
    let logoUrl: String
    let publishedAt: String
    let keywords: [String]
}

struct PostsResponse: Decodable {
    let posts: [Post]
    let lastPostId: Int?
    let hasNext: Bool
}

struct CompaniesResponse: Decodable {
    let companies: [String]
}

// MARK: - Post Extension

extension Post {
    func toBlogPost() -> BlogPost {
        return BlogPost(
            id: String(id),
            blogName: company,
            blogIconColor: .systemBlue,
            title: title,
            summary: "",
            author: company,
            date: publishedAt,
            tags: keywords,
            url: url,
            isBookmarked: false
        )
    }
}

enum PostSortType: String, Encodable {
    case latest = "LATEST"
    case popular = "POPULAR"
}
