import Foundation
import Moya
import RxMoya
import RxSwift

// MARK: - Network Provider Protocol

protocol NetworkProviderProtocol {
    associatedtype Target: TargetType
    func request(_ target: Target) -> Single<Response>
}

// MARK: - Network Provider

final class NetworkProvider<Target: TargetType>: MoyaProvider<Target>, NetworkProviderProtocol {
    
    init(plugins: [PluginType] = []) {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 30
        
        let session = Session(configuration: configuration)
        
        #if DEBUG
        let allPlugins = plugins + [NetworkLoggerPlugin(configuration: .init(logOptions: .verbose))]
        #else
        let allPlugins = plugins
        #endif
        
        super.init(session: session, plugins: allPlugins)
    }
    
    func request(_ target: Target) -> Single<Response> {
        return rx.request(target)
            .filterSuccessfulStatusCodes()
    }
}

// MARK: - Network Error

enum NetworkError: Error {
    case invalidResponse
    case decodingFailed
    case serverError(String)
    case unauthorized
    case notFound
    case unknown
    
    var localizedDescription: String {
        switch self {
        case .invalidResponse:
            return "잘못된 응답입니다."
        case .decodingFailed:
            return "데이터 파싱에 실패했습니다."
        case .serverError(let message):
            return message
        case .unauthorized:
            return "인증이 필요합니다."
        case .notFound:
            return "요청한 리소스를 찾을 수 없습니다."
        case .unknown:
            return "알 수 없는 오류가 발생했습니다."
        }
    }
}
