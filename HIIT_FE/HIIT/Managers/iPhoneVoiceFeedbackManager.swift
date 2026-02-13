//
//  VoiceFeedbackManager.swift
//  HIIT
//
//  iPhone용 음성 피드백 매니저
//  - AVSpeechSynthesizer 기반 TTS
//  - 한국어/영어 지원
//  - 랩 완료, 거리 마일스톤, 페이즈 변경, 페이스 알림, 운동 시작/종료 안내
//

import Foundation
import AVFoundation
import Combine

// MARK: - Voice Language

enum VoiceLanguage: String, CaseIterable {
    case system = "system"
    case korean = "ko-KR"
    case english = "en-US"

    var displayName: String {
        switch self {
        case .system: return "시스템"
        case .korean: return "한국어"
        case .english: return "English"
        }
    }

    /// 실제 사용할 언어 코드 (system인 경우 시스템 언어에서 판별)
    var resolvedLanguageCode: String {
        switch self {
        case .system:
            let systemLang = Locale.current.language.languageCode?.identifier ?? "ko"
            return systemLang == "en" ? "en-US" : "ko-KR"
        case .korean:
            return "ko-KR"
        case .english:
            return "en-US"
        }
    }

    /// 실제 언어가 한국어인지 판별
    var isKorean: Bool {
        return resolvedLanguageCode == "ko-KR"
    }
}

// MARK: - Voice Feedback Manager

@MainActor
class VoiceFeedbackManager: ObservableObject {
    static let shared = VoiceFeedbackManager()

    private let synthesizer = AVSpeechSynthesizer()

    @Published var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "voiceFeedbackEnabled")
        }
    }

    @Published var language: VoiceLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "voiceFeedbackLanguage")
        }
    }

    // 마일스톤 트래킹 (중복 안내 방지)
    private var lastAnnouncedKm: Int = 0
    private var lastAnnouncedMinute: Int = 0

    private init() {
        self.isEnabled = UserDefaults.standard.object(forKey: "voiceFeedbackEnabled") as? Bool ?? true
        let savedLanguage = UserDefaults.standard.string(forKey: "voiceFeedbackLanguage") ?? VoiceLanguage.system.rawValue
        self.language = VoiceLanguage(rawValue: savedLanguage) ?? .system
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(
                .playback,
                mode: .voicePrompt,
                options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers]
            )
            try audioSession.setActive(true)
        } catch {
            print("🔊 Audio session setup error: \(error)")
        }
    }

    /// 새 운동 시작 시 마일스톤 리셋
    func resetMilestones() {
        lastAnnouncedKm = 0
        lastAnnouncedMinute = 0
    }

    // MARK: - 운동 시작/종료

    func announceWorkoutStart() {
        guard isEnabled else { return }
        resetMilestones()
        let text = language.isKorean ? "운동을 시작합니다" : "Workout started"
        speak(text)
    }

    func announceIntervalStart(sets: Int, distance: Int) {
        guard isEnabled else { return }
        resetMilestones()
        let text: String
        if language.isKorean {
            text = "인터벌 러닝을 시작합니다. \(sets)세트, \(distance)미터"
        } else {
            text = "Starting interval running. \(sets) sets, \(distance) meters"
        }
        speak(text)
    }

    func announceWorkoutEnd(totalDistance: Double, totalTime: TimeInterval, averagePace: Double) {
        guard isEnabled else { return }

        let distanceKm = totalDistance / 1000.0
        let paceMinutes = Int(averagePace)
        let paceSeconds = Int((averagePace - Double(paceMinutes)) * 60)
        let totalMinutes = Int(totalTime) / 60
        let totalSeconds = Int(totalTime) % 60

        let text: String
        if language.isKorean {
            text = "운동 완료. " +
                   "총 거리 \(formatDistanceKorean(distanceKm)), " +
                   "총 시간 \(totalMinutes)분 \(totalSeconds)초, " +
                   "평균 페이스 킬로미터당 \(paceMinutes)분 \(paceSeconds)초"
        } else {
            text = "Workout complete. " +
                   "Total distance \(String(format: "%.2f", distanceKm)) kilometers, " +
                   "total time \(totalMinutes) minutes \(totalSeconds) seconds, " +
                   "average pace \(paceMinutes) minutes \(paceSeconds) seconds per kilometer"
        }
        speak(text)
    }

    // MARK: - 인터벌 랩 안내

    func announceLap(lapNumber: Int, pace: Double, distance: Double, isRecoveryLap: Bool = false) {
        guard isEnabled else { return }

        let paceMinutes = Int(pace)
        let paceSeconds = Int((pace - Double(paceMinutes)) * 60)
        let distanceKm = distance / 1000.0

        let text: String
        if language.isKorean {
            let lapText = numberToKorean(lapNumber)
            let distanceText = formatDistanceKorean(distanceKm)
            if isRecoveryLap {
                text = "회복 \(lapText) 완료, \(distanceText)"
            } else {
                text = "랩 \(lapText) 완료, \(distanceText), 페이스 \(paceMinutes)분 \(paceSeconds)초"
            }
        } else {
            let lapText = numberToEnglishWord(lapNumber)
            let distanceText = formatDistanceEnglish(distanceKm)
            if isRecoveryLap {
                text = "Recovery lap \(lapText) complete, \(distanceText)"
            } else {
                text = "Lap \(lapText) complete, \(distanceText), pace \(paceMinutes) minutes \(paceSeconds) seconds"
            }
        }
        speak(text)
    }

    // MARK: - 페이즈 변경 안내 (인터벌)

    func announcePhaseChange(toSprint: Bool, setNumber: Int, totalSets: Int) {
        guard isEnabled else { return }

        let text: String
        if language.isKorean {
            if toSprint {
                text = "\(setNumber)세트 질주 시작"
            } else {
                text = "회복 구간 시작"
            }
        } else {
            if toSprint {
                text = "Set \(setNumber) sprint, go"
            } else {
                text = "Recovery phase"
            }
        }
        speak(text)
    }

    // MARK: - 거리 마일스톤 (일반 러닝)

    /// 매 1km마다 자동 안내. 호출 측에서 총 거리를 계속 넘겨주면 됨.
    func checkDistanceMilestone(totalDistance: Double, elapsedTime: TimeInterval, averagePace: Double) {
        guard isEnabled else { return }

        let currentKm = Int(totalDistance / 1000.0)
        guard currentKm > lastAnnouncedKm else { return }

        lastAnnouncedKm = currentKm

        let paceMinutes = Int(averagePace)
        let paceSeconds = Int((averagePace - Double(paceMinutes)) * 60)
        let totalMinutes = Int(elapsedTime) / 60
        let totalSeconds = Int(elapsedTime) % 60

        let text: String
        if language.isKorean {
            text = "\(currentKm)킬로미터 달성. " +
                   "시간 \(totalMinutes)분 \(totalSeconds)초, " +
                   "평균 페이스 \(paceMinutes)분 \(paceSeconds)초"
        } else {
            text = "\(currentKm) kilometer\(currentKm > 1 ? "s" : "") reached. " +
                   "Time \(totalMinutes) minutes \(totalSeconds) seconds, " +
                   "average pace \(paceMinutes) minutes \(paceSeconds) seconds"
        }
        speak(text)
    }

    // MARK: - 페이스 알림

    func announcePaceAlert(isSlow: Bool, diffSeconds: Int) {
        guard isEnabled else { return }

        let text: String
        if language.isKorean {
            if isSlow {
                text = "페이스가 느립니다. 목표보다 \(abs(diffSeconds))초 느림"
            } else {
                text = "페이스가 빠릅니다. 목표보다 \(abs(diffSeconds))초 빠름"
            }
        } else {
            if isSlow {
                text = "Pace is slow. \(abs(diffSeconds)) seconds behind target"
            } else {
                text = "Pace is fast. \(abs(diffSeconds)) seconds ahead of target"
            }
        }
        speak(text)
    }

    // MARK: - 일시정지/재개

    func announcePause() {
        guard isEnabled else { return }
        let text = language.isKorean ? "일시정지" : "Paused"
        speak(text)
    }

    func announceResume() {
        guard isEnabled else { return }
        let text = language.isKorean ? "다시 시작" : "Resumed"
        speak(text)
    }

    // MARK: - 모든 세트 완료 (인터벌)

    func announceAllSetsComplete(totalSets: Int) {
        guard isEnabled else { return }
        let text: String
        if language.isKorean {
            text = "\(totalSets)세트 모두 완료! 수고하셨습니다"
        } else {
            text = "All \(totalSets) sets complete! Great job"
        }
        speak(text)
    }

    // MARK: - TTS Engine

    private func speak(_ text: String) {
        // 이전 음성 중지
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language.resolvedLanguageCode)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        synthesizer.speak(utterance)
    }

    // MARK: - Formatting Helpers

    private func formatDistanceKorean(_ km: Double) -> String {
        if km >= 1.0 {
            return String(format: "%.2f킬로미터", km)
        } else {
            let meters = Int(km * 1000)
            return "\(meters)미터"
        }
    }

    private func formatDistanceEnglish(_ km: Double) -> String {
        if km >= 1.0 {
            return String(format: "%.2f kilometers", km)
        } else {
            let meters = Int(km * 1000)
            return "\(meters) meters"
        }
    }

    private func numberToKorean(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    private func numberToEnglishWord(_ number: Int) -> String {
        let words = ["zero", "one", "two", "three", "four", "five",
                     "six", "seven", "eight", "nine", "ten",
                     "eleven", "twelve", "thirteen", "fourteen", "fifteen",
                     "sixteen", "seventeen", "eighteen", "nineteen"]
        let tens = ["", "", "twenty", "thirty", "forty", "fifty", "sixty"]

        if number < 20 {
            return words[number]
        } else if number < 70 {
            let tenPart = number / 10
            let unitPart = number % 10
            if unitPart == 0 {
                return tens[tenPart]
            } else {
                return "\(tens[tenPart]) \(words[unitPart])"
            }
        } else {
            return "\(number)"
        }
    }
}
