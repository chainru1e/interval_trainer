import Foundation

enum StatsEndpoint: APIEndpoint {
    case summary
    case weekly
    case monthly
    case records

    var path: String {
        switch self {
        case .summary:
            return "/api/stats/summary"
        case .weekly:
            return "/api/stats/weekly"
        case .monthly:
            return "/api/stats/monthly"
        case .records:
            return "/api/stats/records"
        }
    }

    var method: HTTPMethod {
        .GET
    }
}
