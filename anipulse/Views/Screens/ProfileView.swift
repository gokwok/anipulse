//
//  ProfileView.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                PageHeader(title: "我的")
                Text("我的页面内容")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 16)
                Spacer()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    ProfileView()
}