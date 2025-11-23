import Foundation
import RxSwift
import Moya

// MARK: - Post Service Protocol

protocol PostServiceProtocol {
    func getPostDetail(id: Int) -> Single<PostDetail>
    func getRecentPosts(sortBy: PostSortType, lastPostId: Int?, size: Int) -> Single<PostsResponse>
    func getCompanies() -> Single<[String]>
    func getPostsByCompany(company: String, lastPostId: Int?, size: Int) -> Single<PostsResponse>
}

// MARK: - Post Service

final class PostService<Provider: NetworkProviderProtocol>: PostServiceProtocol where Provider.Target == PostAPI {
    
    private let provider: Provider
    
    init(provider: Provider) {
        self.provider = provider
    }
    
    func getPostDetail(id: Int) -> Single<PostDetail> {
        return provider.request(.getPostDetail(id: id))
            .map(BaseResponse<PostDetail>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data
            }
    }
    
    func getRecentPosts(sortBy: PostSortType = .latest, lastPostId: Int? = nil, size: Int = 20) -> Single<PostsResponse> {
        return provider.request(.getRecentPosts(sortBy: sortBy, lastPostId: lastPostId, size: size))
            .map(BaseResponse<PostsResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data
            }
    }
    
    func getCompanies() -> Single<[String]> {
        return provider.request(.getCompanies)
            .map(BaseResponse<CompaniesResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data.companies
            }
    }
    
    func getPostsByCompany(company: String, lastPostId: Int? = nil, size: Int = 20) -> Single<PostsResponse> {
        return provider.request(.getPostsByCompany(company: company, lastPostId: lastPostId, size: size))
            .map(BaseResponse<PostsResponse>.self)
            .map { response in
                guard response.isSuccess, let data = response.data else {
                    throw NetworkError.serverError(response.message)
                }
                return data
            }
    }
}

extension PostService where Provider == NetworkProvider<PostAPI> {
    convenience init() {
        self.init(provider: NetworkProvider<PostAPI>())
    }
}
