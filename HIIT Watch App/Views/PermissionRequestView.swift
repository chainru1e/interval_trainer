//
//  PermissionRequestView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/28/25.
//


import SwiftUI

struct PermissionRequestView: View {
    @Binding var isPresented: Bool
    @StateObject private var healthKitManager = HealthKitManager.shared
    @State private var isRequesting = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Spacer()
                
                // 아이콘
                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
                
                // 제목
                Text("권한 요청")
                    .font(.system(size: 20, weight: .bold))
                
                // 설명
                VStack(spacing: 12) {
                    PermissionRow(
                        icon: "heart.fill",
                        title: "심박수",
                        description: "운동 강도 측정",
                        color: .red
                    )
                    
                    PermissionRow(
                        icon: "location.fill",
                        title: "위치",
                        description: "거리 및 페이스 추적",
                        color: .blue
                    )
                    
                    PermissionRow(
                        icon: "figure.run",
                        title: "운동 데이터",
                        description: "HealthKit 기록 저장",
                        color: .green
                    )
                }
                
                Spacer()
                
                // 허용 버튼
                Button {
                    requestPermissions()
                } label: {
                    if isRequesting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    } else {
                        Text("허용")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.orange)
                )
                .disabled(isRequesting)
                .buttonStyle(.plain)
                
                // 나중에 하기 버튼
                Button {
                    isPresented = false
                } label: {
                    Text("나중에")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 10)
            }
            .padding()
        }
    }
    
    private func requestPermissions() {
        isRequesting = true
        
        healthKitManager.requestAuthorization { success, error in
            DispatchQueue.main.async {
                isRequesting = false
                
                if success || healthKitManager.isAuthorized {
                    HapticHelper.success()
                    isPresented = false
                } else {
                    HapticHelper.failure()
                    // 에러 처리 (옵션)
                }
            }
        }
    }
}

// MARK: - Permission Row
struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.15))
        )
    }
}

#Preview {
    PermissionRequestView(isPresented: .constant(true))
}
