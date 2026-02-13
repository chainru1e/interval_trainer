//
//  HIITApp.swift
//  HIIT
//
//  Created by 조승범 on 12/23/25.
//

import SwiftUI
import SwiftData
import Combine

@main
struct HIITApp: App {
    @StateObject private var authManager = AuthManager()
    @StateObject private var localStore = LocalStore()
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isAuthenticated {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(authManager)
            .environmentObject(localStore)
            .modelContainer(localStore.modelContainer)
            .preferredColorScheme(.dark)
            .onAppear {
                appState.startSync(localStore: localStore)
                WatchSessionManager.shared.activate()
            }
        }
    }
}

/// App-level state holder for SyncManager lifecycle
@MainActor
final class AppState: ObservableObject {
    private var syncManager: SyncManager?

    func startSync(localStore: LocalStore) {
        guard syncManager == nil else { return }
        let manager = SyncManager(localStore: localStore)
        self.syncManager = manager
        Task { await manager.syncAll() }
    }
}
