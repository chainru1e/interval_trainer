//
//  Double+Extensions.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import Foundation

extension Double {
    /// 미터를 킬로미터 문자열로 변환
    func toDistanceString() -> String {
        String(format: "%.2f", self / 1000)
    }
    
    /// 페이스를 분:초 형식으로 변환
    func toPaceString() -> String {
        guard self.isFinite, self > 0 else { return "--'--\"" }
        
        let totalSeconds = self * 60
        let minutes = Int(totalSeconds / 60)
        let seconds = Int(totalSeconds.truncatingRemainder(dividingBy: 60))
        
        return String(format: "%d'%02d\"", minutes, seconds)
    }
    
    /// 심박수 반올림
    func toHeartRateString() -> String {
        String(format: "%.0f", self)
    }
}
