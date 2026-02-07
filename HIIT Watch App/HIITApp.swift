//
//  HIITApp.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/23/25.
//

//
//  HIITApp.swift
//  HIIT Watch App
//


import SwiftUI

@main
struct HIITApp: App {
    @StateObject private var healthKitManager = HealthKitManager.shared
    @State private var showingPermissionSheet = false
    
    var body: some Scene {
        WindowGroup {
            HomeView()
                .onAppear {
                    // 이전에 권한이 부여되었는지 확인
                    healthKitManager.checkAuthorizationStatus()
                    if !healthKitManager.isAuthorized {
                        showingPermissionSheet = true
                    }
                }
                .sheet(isPresented: $showingPermissionSheet) {
                    PermissionRequestView(isPresented: $showingPermissionSheet)
                }
        }
    }
}
