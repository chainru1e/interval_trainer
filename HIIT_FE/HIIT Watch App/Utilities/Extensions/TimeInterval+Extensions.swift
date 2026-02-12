//
//  TimeInterval+Extensions.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import Foundation

extension TimeInterval {
    /// 시간을 시:분:초 형식으로 변환
    func toTimeString(includeHours: Bool = true) -> String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        let seconds = Int(self) % 60
        
        if hours > 0 && includeHours {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    /// 카운트다운용
    func toCountdownString() -> String {
        let minutes = Int(self) / 60
        let seconds = Int(self) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
