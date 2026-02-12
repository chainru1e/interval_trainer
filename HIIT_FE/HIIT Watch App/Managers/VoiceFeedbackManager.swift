//
//  VoiceFeedbackManager.swift
//  HIIT Watch App
//
//  Created by Claude on 2025.
//

import Foundation
import AVFoundation
import Combine

enum VoiceLanguage: String, CaseIterable {
    case korean = "ko-KR"
    case english = "en-US"

    var displayName: String {
        switch self {
        case .korean: return "한국어"
        case .english: return "English"
        }
    }
}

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

    private init() {
        self.isEnabled = UserDefaults.standard.object(forKey: "voiceFeedbackEnabled") as? Bool ?? true
        let savedLanguage = UserDefaults.standard.string(forKey: "voiceFeedbackLanguage") ?? VoiceLanguage.korean.rawValue
        self.language = VoiceLanguage(rawValue: savedLanguage) ?? .korean

        // 오디오 세션 설정
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .voicePrompt, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Audio session setup error: \(error)")
        }
    }

    // MARK: - 랩 음성 피드백
    func announceLap(lapNumber: Int, pace: Double, distance: Double, isRecoveryLap: Bool = false) {
        guard isEnabled else { return }
        guard !isRecoveryLap else { return } // 회복 랩은 음성 안내 안함

        let text = buildLapAnnouncement(lapNumber: lapNumber, pace: pace, distance: distance)
        speak(text)
    }

    private func buildLapAnnouncement(lapNumber: Int, pace: Double, distance: Double) -> String {
        let paceMinutes = Int(pace)
        let paceSeconds = Int((pace - Double(paceMinutes)) * 60)
        let distanceKm = distance / 1000.0

        switch language {
        case .korean:
            return buildKoreanAnnouncement(lapNumber: lapNumber, paceMinutes: paceMinutes, paceSeconds: paceSeconds, distanceKm: distanceKm)
        case .english:
            return buildEnglishAnnouncement(lapNumber: lapNumber, paceMinutes: paceMinutes, paceSeconds: paceSeconds, distanceKm: distanceKm)
        }
    }

    private func buildKoreanAnnouncement(lapNumber: Int, paceMinutes: Int, paceSeconds: Int, distanceKm: Double) -> String {
        let lapNumberText = numberToKorean(lapNumber)
        let distanceText: String

        if distanceKm >= 1.0 {
            distanceText = String(format: "%.2f킬로미터", distanceKm)
        } else {
            let meters = Int(distanceKm * 1000)
            distanceText = "\(meters)미터"
        }

        // "랩 1, 400미터, 4분 33초"
        return "랩 \(lapNumberText), \(distanceText), \(paceMinutes)분 \(paceSeconds)초"
    }

    private func buildEnglishAnnouncement(lapNumber: Int, paceMinutes: Int, paceSeconds: Int, distanceKm: Double) -> String {
        let lapText = numberToEnglishOrdinal(lapNumber)
        let distanceText: String

        if distanceKm >= 1.0 {
            distanceText = String(format: "%.2f kilometers", distanceKm)
        } else {
            let meters = Int(distanceKm * 1000)
            distanceText = "\(meters) meters"
        }

        let paceText = formatPaceEnglish(minutes: paceMinutes, seconds: paceSeconds)

        // "Lap one, 400 meters, four thirty-three"
        return "Lap \(lapText), \(distanceText), \(paceText)"
    }

    private func formatPaceEnglish(minutes: Int, seconds: Int) -> String {
        let minuteWord = numberToEnglishWord(minutes)

        if seconds == 0 {
            return minuteWord
        } else if seconds < 10 {
            return "\(minuteWord) oh \(numberToEnglishWord(seconds))"
        } else {
            return "\(minuteWord) \(numberToEnglishWord(seconds))"
        }
    }

    private func numberToKorean(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .spellOut
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }

    private func numberToEnglishOrdinal(_ number: Int) -> String {
        // 1 -> one, 2 -> two, etc.
        return numberToEnglishWord(number)
    }

    private func numberToEnglishWord(_ number: Int) -> String {
        let words = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
                     "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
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

    // MARK: - TTS 실행
    private func speak(_ text: String) {
        // 이전 음성 중지
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language.rawValue)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        synthesizer.speak(utterance)
    }

    // MARK: - 기타 음성 안내
    func announceWorkoutStart() {
        guard isEnabled else { return }
        let text = language == .korean ? "운동을 시작합니다" : "Workout started"
        speak(text)
    }

    func announceWorkoutEnd(totalDistance: Double, totalTime: TimeInterval, averagePace: Double) {
        guard isEnabled else { return }

        let distanceKm = totalDistance / 1000.0
        let paceMinutes = Int(averagePace)
        let paceSeconds = Int((averagePace - Double(paceMinutes)) * 60)

        let text: String
        if language == .korean {
            text = String(format: "운동 완료. 총 거리 %.2f킬로미터, 평균 페이스 %d분 %d초", distanceKm, paceMinutes, paceSeconds)
        } else {
            text = String(format: "Workout complete. Total distance %.2f kilometers, average pace %d minutes %d seconds", distanceKm, paceMinutes, paceSeconds)
        }
        speak(text)
    }
}
