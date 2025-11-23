import Foundation
import Moya

// MARK: - Post API

enum PostAPI {
    case getPostDetail(id: Int)
    case getRecentPosts(sortBy: PostSortType, lastPostId: Int?, size: Int)
    case getCompanies
    case getPostsByCompany(company: String, lastPostId: Int?, size: Int)
}

extension PostAPI: TargetType {
    var baseURL: URL {
        guard let baseUrlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: baseUrlString) else {
            fatalError("❌ API_URL not found or invalid in Info.plist")
        }
        return url
    }
    
    var path: String {
        switch self {
        case .getPostDetail(let id):
            return "/api/v1/posts/\(id)"
        case .getRecentPosts:
            return "/api/v1/posts/recent"
        case .getCompanies:
            return "/api/v1/posts/companies"
        case .getPostsByCompany:
            return "/api/v1/posts/by-company"
        }
    }
    
    var method: Moya.Method {
        return .get
    }
    
    var task: Moya.Task {
        switch self {
        case .getPostDetail:
            return .requestPlain
            
        case .getRecentPosts(let sortBy, let lastPostId, let size):
            var params: [String: Any] = [
                "sortBy": sortBy.rawValue,
                "size": size
            ]
            if let lastPostId = lastPostId {
                params["lastPostId"] = lastPostId
            }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .getCompanies:
            return .requestPlain
            
        case .getPostsByCompany(let company, let lastPostId, let size):
            var params: [String: Any] = [
                "company": company,
                "size": size
            ]
            if let lastPostId = lastPostId {
                params["lastPostId"] = lastPostId
            }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }
    
    var headers: [String: String]? {
        return [
            "Content-Type": "application/json",
            "Accept": "*/*"
        ]
    }
}
