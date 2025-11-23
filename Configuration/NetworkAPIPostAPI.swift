import Foundation
import Moya

// MARK: - Post API

enum PostAPI {
    case getPostDetail(id: Int)
    case getRecentPosts(sortBy: SortBy, lastPostId: Int?, size: Int)
    case getCompanies
    case getPostsByCompany(company: String, lastPostId: Int?, size: Int)
}

extension PostAPI: TargetType {
    var baseURL: URL {
        guard let urlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: urlString) else {
            fatalError("❌ API_URL not found in Info.plist")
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
        case .getPostDetail, .getCompanies:
            return .requestPlain
        case .getRecentPosts(let sortBy, let lastPostId, let size):
            var params: [String: Any] = ["sortBy": sortBy.rawValue, "size": size]
            if let lastPostId = lastPostId {
                params["lastPostId"] = lastPostId
            }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .getPostsByCompany(let company, let lastPostId, let size):
            var params: [String: Any] = ["company": company, "size": size]
            if let lastPostId = lastPostId {
                params["lastPostId"] = lastPostId
            }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }
    
    var headers: [String: String]? {
        return ["Content-Type": "application/json"]
    }
    
    var sampleData: Data {
        let response = """
        {
            "isSuccess": true,
            "code": "COMMON200",
            "message": "요청에 성공했습니다.",
            "data": {
                "posts": [],
                "lastPostId": null,
                "hasNext": false
            }
        }
        """
        return response.data(using: .utf8)!
    }
}
