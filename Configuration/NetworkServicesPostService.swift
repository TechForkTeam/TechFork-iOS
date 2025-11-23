import Foundation
import Moya
import RxSwift

// MARK: - Post Service Protocol

protocol PostServiceProtocol {
    func getPostDetail(id: Int) -> Single<PostDetailResponse>
    func getRecentPosts(sortBy: SortBy, lastPostId: Int?, size: Int) -> Single<PostListResponse>
    func getCompanies() -> Single<[String]>
    func getPostsByCompany(company: String, lastPostId: Int?, size: Int) -> Single<PostListResponse>
}

// MARK: - Post Service

final class PostService: PostServiceProtocol {
    
    private let provider: MoyaProvider<PostAPI>
    
    init(provider: MoyaProvider<PostAPI> = MoyaProvider<PostAPI>(plugins: [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))])) {
        self.provider = provider
    }
    
    func getPostDetail(id: Int) -> Single<PostDetailResponse> {
        return provider.rx.request(.getPostDetail(id: id))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<PostDetailResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data)
            }
    }
    
    func getRecentPosts(sortBy: SortBy = .latest, lastPostId: Int? = nil, size: Int = 20) -> Single<PostListResponse> {
        return provider.rx.request(.getRecentPosts(sortBy: sortBy, lastPostId: lastPostId, size: size))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<PostListResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data)
            }
    }
    
    func getCompanies() -> Single<[String]> {
        return provider.rx.request(.getCompanies)
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<CompaniesResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data.companies)
            }
    }
    
    func getPostsByCompany(company: String, lastPostId: Int? = nil, size: Int = 20) -> Single<PostListResponse> {
        return provider.rx.request(.getPostsByCompany(company: company, lastPostId: lastPostId, size: size))
            .filterSuccessfulStatusCodes()
            .map(BaseResponse<PostListResponse>.self)
            .flatMap { response in
                guard response.isSuccess, let data = response.data else {
                    return .error(NetworkError.serverError(response.message))
                }
                return .just(data)
            }
    }
}
