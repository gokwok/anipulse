//
//  PageHeader.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI

/// Reusable large title header that hugs the top safe area like Apple Music.
struct PageHeader: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.largeTitle).bold()
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .accessibilityAddTraits(.isHeader)
            Spacer()
        }
        // Keep very small gap to the top safe area
        .safeAreaPadding(.top, 6)
    }
}