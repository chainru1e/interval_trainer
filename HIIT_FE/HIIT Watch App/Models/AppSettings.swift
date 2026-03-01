//
//  AppSettings.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/28/25.
//

import Foundation
import Combine

enum VoiceLanguageSetting: String, CaseIterable {
    case korean = "ko-KR"
    case english = "en-US"

    var displayName: String {
        switch self {
        case .korean: return "한국어"
        case .english: return "English"
        }
    }
}

class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    // MARK: - Keys
    private enum Keys {
        static let autoLapDistance = "autoLapDistance"
        static let autoLapEnabled = "autoLapEnabled"
        static let voiceFeedbackEnabled = "voiceFeedbackEnabled"
        static let voiceLanguage = "voiceLanguage"
        static let intervalDataFields = "intervalDataFields"
    }

    // MARK: - Published Properties
    @Published var autoLapDistance: Int = 1000
    @Published var autoLapEnabled: Bool = true
    @Published var voiceFeedbackEnabled: Bool = true
    @Published var voiceLanguage: VoiceLanguageSetting = .korean
    @Published var intervalDataFields: [DataFieldType] = DataFieldType.defaultFields

    // MARK: - Initialization
    private init() {
        // 자동 랩 설정
        let savedDistance = defaults.integer(forKey: Keys.autoLapDistance)
        autoLapDistance = savedDistance > 0 ? savedDistance : 1000

        if defaults.object(forKey: Keys.autoLapEnabled) == nil {
            autoLapEnabled = true
            defaults.set(true, forKey: Keys.autoLapEnabled)
        } else {
            autoLapEnabled = defaults.bool(forKey: Keys.autoLapEnabled)
        }

        // 음성 피드백 설정
        if defaults.object(forKey: Keys.voiceFeedbackEnabled) == nil {
            voiceFeedbackEnabled = true
            defaults.set(true, forKey: Keys.voiceFeedbackEnabled)
        } else {
            voiceFeedbackEnabled = defaults.bool(forKey: Keys.voiceFeedbackEnabled)
        }

        let savedLanguage = defaults.string(forKey: Keys.voiceLanguage) ?? VoiceLanguageSetting.korean.rawValue
        voiceLanguage = VoiceLanguageSetting(rawValue: savedLanguage) ?? .korean

        // 데이터 필드 설정
        if let data = defaults.data(forKey: Keys.intervalDataFields),
           let decoded = try? JSONDecoder().decode([DataFieldType].self, from: data),
           !decoded.isEmpty {
            intervalDataFields = decoded
        }
    }

    // MARK: - Save Methods
    func saveAutoLapDistance(_ distance: Int) {
        autoLapDistance = distance
        defaults.set(distance, forKey: Keys.autoLapDistance)
    }

    func saveAutoLapEnabled(_ enabled: Bool) {
        autoLapEnabled = enabled
        defaults.set(enabled, forKey: Keys.autoLapEnabled)
    }

    func saveVoiceFeedbackEnabled(_ enabled: Bool) {
        voiceFeedbackEnabled = enabled
        defaults.set(enabled, forKey: Keys.voiceFeedbackEnabled)
        VoiceFeedbackManager.shared.isEnabled = enabled
    }

    func saveVoiceLanguage(_ language: VoiceLanguageSetting) {
        voiceLanguage = language
        defaults.set(language.rawValue, forKey: Keys.voiceLanguage)
        VoiceFeedbackManager.shared.language = VoiceLanguage(rawValue: language.rawValue) ?? .korean
    }

    func saveIntervalDataFields(_ fields: [DataFieldType]) {
        let clamped = Array(fields.prefix(6))
        guard !clamped.isEmpty else { return }
        intervalDataFields = clamped
        if let data = try? JSONEncoder().encode(clamped) {
            defaults.set(data, forKey: Keys.intervalDataFields)
        }
        WatchSessionManager.shared.sendDataFieldsToPhone(clamped)
    }

    func updateFieldsFromSync(_ fields: [DataFieldType]) {
        let clamped = Array(fields.prefix(6))
        guard !clamped.isEmpty else { return }
        intervalDataFields = clamped
        if let data = try? JSONEncoder().encode(clamped) {
            defaults.set(data, forKey: Keys.intervalDataFields)
        }
    }

    // MARK: - Helper
    var autoLapDistanceString: String {
        if autoLapDistance >= 1000 {
            return String(format: "%.1fkm", Double(autoLapDistance) / 1000.0)
        } else {
            return "\(autoLapDistance)m"
        }
    }

    // 사용 가능한 자동 랩 거리 옵션
    static let lapDistanceOptions: [Int] = [200, 400, 500, 1000, 2000, 5000]
}
