//
//  HapticHelper.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//



import WatchKit

struct HapticHelper {
    /// 성공 햅틱
    static func success() {
        WKInterfaceDevice.current().play(.success)
    }
    
    /// 클릭 햅틱
    static func click() {
        WKInterfaceDevice.current().play(.click)
    }
    
    /// 알림 햅틱
    static func notification() {
        WKInterfaceDevice.current().play(.notification)
    }
    
    /// 시작 햅틱
    static func start() {
        WKInterfaceDevice.current().play(.start)
    }
    
    /// 중지 햅틱
    static func stop() {
        WKInterfaceDevice.current().play(.stop)
    }
    
    /// 실패 햅틱
    static func failure() {
        WKInterfaceDevice.current().play(.failure)
    }
}
