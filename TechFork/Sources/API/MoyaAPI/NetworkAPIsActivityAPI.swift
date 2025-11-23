import Foundation
import Moya

// MARK: - Activity API

enum ActivityAPI {
    case saveSearch(SaveSearchRequest)
    case saveReadPost(SaveReadPostRequest)
    case addBookmark(BookmarkRequest)
    case getBookmarks(lastBookmarkId: Int?, size: Int)
    case deleteBookmark(BookmarkRequest)
}

extension ActivityAPI: TargetType {
    var baseURL: URL {
        guard let baseUrlString = Bundle.main.object(forInfoDictionaryKey: "API_URL") as? String,
              let url = URL(string: baseUrlString) else {
            fatalError("❌ API_URL not found or invalid in Info.plist")
        }
        return url
    }
    
    var path: String {
        switch self {
        case .saveSearch:
            return "/api/v1/activities/searches"
        case .saveReadPost:
            return "/api/v1/activities/read-posts"
        case .addBookmark, .getBookmarks, .deleteBookmark:
            return "/api/v1/activities/bookmarks"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .saveSearch, .saveReadPost, .addBookmark:
            return .post
        case .getBookmarks:
            return .get
        case .deleteBookmark:
            return .delete
        }
    }
    
    var task: Moya.Task {
        switch self {
        case .saveSearch(let request):
            return .requestJSONEncodable(request)
        case .saveReadPost(let request):
            return .requestJSONEncodable(request)
        case .addBookmark(let request):
            return .requestJSONEncodable(request)
        case .getBookmarks(let lastBookmarkId, let size):
            var params: [String: Any] = ["size": size]
            if let lastBookmarkId = lastBookmarkId {
                params["lastBookmarkId"] = lastBookmarkId
            }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        case .deleteBookmark(let request):
            return .requestJSONEncodable(request)
        }
    }
    
    var headers: [String: String]? {
        return [
            "Content-Type": "application/json",
            "Accept": "*/*"
        ]
    }
}
