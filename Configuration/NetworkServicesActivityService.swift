import Foundation
import Moya
import RxSwift

// MARK: - Activity Service Protocol

protocol ActivityServiceProtocol {
    func saveSearch(_ request: SaveSearchRequest) -> Single<Void>
    func saveReadPost(_ request: SaveReadPostRequest) -> Single<Void>
    func addBookmark(postId: Int) -> Single<Void>
    func getBookmarks(lastBookmarkId: Int?, size: Int) -> Single<BookmarkListResponse>
    func deleteBookmark(postId: Int) -> Single<Void>
}

// MARK: - Activity Service

final class ActivityService: ActivityServiceProtocol {
    
    private let provider: MoyaProvider<ActivityAPI>
    
    init(provider: MoyaProvider<ActivityAPI> = MoyaProvider<ActivityAPI>(plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))])) {
        self.provider = provider
    }
    
    func saveSearch(_ request: SaveSearchRequest) -> Single<Void> {
        return provider.rx.request(.saveSearch(request))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<EmptyData>.self)
            .flatMap { response in
                guard response.isSuccess else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(())
            }
    }
    
    func saveReadPost(_ request: SaveReadPostRequest) -> Single<Void> {
        return provider.rx.request(.saveReadPost(request))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<EmptyData>.self)
            .flatMap { response in
                guard response.isSuccess else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(())
            }
    }
    
    func addBookmark(postId: Int) -> Single<Void> {
        return provider.rx.request(.addBookmark(BookmarkRequest(postId: postId)))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<EmptyData>.self)
            .flatMap { response in
                guard response.isSuccess else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(())
            }
    }
    
    func getBookmarks(lastBookmarkId: Int? = nil, size: Int = 20) -> Single<BookmarkListResponse> {
        return provider.rx.request(.getBookmarks(lastBookmarkId: lastBookmarkId, size: size))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<BookmarkListResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data)
            }
    }
    
    func deleteBookmark(postId: Int) -> Single<Void> {
        return provider.rx.request(.deleteBookmark(BookmarkRequest(postId: postId)))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<EmptyData>.self)
            .flatMap { response in
                guard response.isSuccess else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(())
            }
    }
}
