import Foundation

// MARK: - Interest Models

struct InterestCategory: Codable {
    let category: String
    let displayName: String
    let keywords: [InterestKeyword]
}

struct InterestKeyword: Codable {
    let keyword: String
    let displayName: String
}

struct InterestCategoriesResponse: Decodable {
    let categories: [InterestCategory]
}

// MARK: - User Interest Models

struct UserInterest: Codable {
    let category: String
    let keywords: [String]
}

struct UserInterestsResponse: Decodable {
    let interests: [UserInterest]
}

struct SaveInterestsRequest: Encodable {
    let interests: [UserInterest]
}
