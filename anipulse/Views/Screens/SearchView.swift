//
//  SearchView.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI

struct SearchView: View {
    @State private var viewModel = SearchViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                PageHeader(title: "搜索")
                
                if viewModel.searchText.isEmpty {
                    // Show popular searches when no search text
                    VStack(alignment: .leading, spacing: 12) {
                        Text("热门搜索")
                            .font(.headline)
                            .padding(.horizontal, 16)
                        
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(viewModel.popularSearches, id: \.self) { search in
                                Button(search) {
                                    viewModel.searchText = search
                                    viewModel.search()
                                }
                                .padding(.horizontal, 16)
                                .foregroundStyle(.primary)
                            }
                        }
                    }
                } else if viewModel.isSearching {
                    ProgressView("搜索中...")
                        .padding()
                } else {
                    // Show search results
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(viewModel.searchResults, id: \.self) { result in
                            Text(result)
                                .font(.title3)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 4)
                        }
                    }
                }
                
                Spacer()
            }
            .toolbar(.hidden, for: .navigationBar)
            .searchable(text: $viewModel.searchText)
            .onSubmit(of: .search) {
                viewModel.search()
            }
        }
    }
}

#Preview {
    SearchView()
}