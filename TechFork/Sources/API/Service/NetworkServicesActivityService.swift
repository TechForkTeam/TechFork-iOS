import Foundation
import RxSwift
import Moya

// MARK: - Activity Service Protocol

protocol ActivityServiceProtocol {
    func saveSearch(searchWord: String, searchedAt: Date) -> Single<Void>
    func saveReadPost(postId: Int, readAt: Date, readDurationSeconds: Int) -> Single<Void>
    func addBookmark(postId: Int) -> Single<Void>
    func getBookmarks(lastBookmarkId: Int?, size: Int) -> Single<BookmarksResponse>
    func deleteBookmark(postId: Int) -> Single<Void>
}

// MARK: - Activity Service

final class ActivityService<Provider: NetworkProviderProtocol>: ActivityServiceProtocol where Provider.Target == ActivityAPI {
    
    private let provider: Provider
    private let dateFormatter: ISO8601DateFormatter
    
    init(provider: Provider) {
        self.provider = provider
        self.dateFormatter = ISO8601DateFormatter()
        self.dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    }
    
    func saveSearch(searchWord: String, searchedAt: Date) -> Single<Void> {
        let request = SaveSearchRequest(
            searchWord: searchWord,
            searchedAt: dateFormatter.string(from: searchedAt)
        )
        return provider.request(.saveSearch(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
    
    func saveReadPost(postId: Int, readAt: Date, readDurationSeconds: Int) -> Single<Void> {
        let request = SaveReadPostRequest(
            postId: postId,
            readAt: dateFormatter.string(from: readAt),
            readDurationSeconds: readDurationSeconds
        )
        return provider.request(.saveReadPost(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
    
    func addBookmark(postId: Int) -> Single<Void> {
        let request = BookmarkRequest(postId: postId)
        return provider.request(.addBookmark(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
    
    func getBookmarks(lastBookmarkId: Int? = nil, size: Int = 20) -> Single<BookmarksResponse> {
        return provider.request(.getBookmarks(lastBookmarkId: lastBookmarkId, size: size))
            .map(BaseResponse<BookmarksResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data
            }
    }
    
    func deleteBookmark(postId: Int) -> Single<Void> {
        let request = BookmarkRequest(postId: postId)
        return provider.request(.deleteBookmark(request))
            .map(BaseResponse<EmptyResponse>.self)
            .map { response in
                guard response.isSuccess else {
                    throw NetworkError.serverError(response.message)
                }
                return ()
            }
    }
}

extension ActivityService where Provider == NetworkProvider<ActivityAPI> {
    convenience init() {
        self.init(provider: NetworkProvider<ActivityAPI>())
    }
}
