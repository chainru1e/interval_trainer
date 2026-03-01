import Foundation
import Combine

class iPhoneAppSettings: ObservableObject {
    static let shared = iPhoneAppSettings()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let intervalDataFields = "iphone_intervalDataFields"
    }

    @Published var intervalDataFields: [DataFieldType] = DataFieldType.defaultFields

    private init() {
        if let data = defaults.data(forKey: Keys.intervalDataFields),
           let decoded = try? JSONDecoder().decode([DataFieldType].self, from: data),
           !decoded.isEmpty {
            intervalDataFields = decoded
        }
    }

    func saveIntervalDataFields(_ fields: [DataFieldType]) {
        let clamped = Array(fields.prefix(6))
        guard !clamped.isEmpty else { return }
        intervalDataFields = clamped
        if let data = try? JSONEncoder().encode(clamped) {
            defaults.set(data, forKey: Keys.intervalDataFields)
        }
        WatchSessionManager.shared.sendDataFieldsToWatch(clamped)
    }

    func updateFieldsFromSync(_ fields: [DataFieldType]) {
        let clamped = Array(fields.prefix(6))
        guard !clamped.isEmpty else { return }
        intervalDataFields = clamped
        if let data = try? JSONEncoder().encode(clamped) {
            defaults.set(data, forKey: Keys.intervalDataFields)
        }
    }
}
