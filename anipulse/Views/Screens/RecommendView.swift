//
//  RecommendView.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI

struct RecommendView: View {
    @State private var viewModel = RecommendViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                PageHeader(title: "推荐")
                
                if viewModel.isLoading {
                    ProgressView("加载中...")
                        .padding()
                } else {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.recommendations, id: \.self) { recommendation in
                            Text(recommendation)
                                .font(.title3)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                        }
                    }
                }
                
                Spacer()
            }
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                viewModel.refreshRecommendations()
            }
        }
    }
}

#Preview {
    RecommendView()
}