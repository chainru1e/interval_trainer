import Foundation

enum AnalysisEndpoint: APIEndpoint {
    case summary

    var path: String {
        switch self {
        case .summary:
            return "/api/analysis/summary"
        }
    }

    var method: HTTPMethod {
        .GET
    }
}
