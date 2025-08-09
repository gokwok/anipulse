//
//  ContentView.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI
import SwiftData

// MARK: - ContentView
struct ContentView: View {
    @State private var searchViewModel = SearchViewModel()

    var body: some View {
        TabView {
            Tab("推荐", systemImage: "sparkles") {
                RecommendView()
            }
            Tab("时间表", systemImage: "calendar") {
                ScheduleView()
            }
            Tab("追番", systemImage: "play.rectangle.fill") {
                FollowView()
            }
            Tab("我的", systemImage: "person.crop.circle") {
                ProfileView()
            }
            Tab("搜索", systemImage: "magnifyingglass", role: .search) {
                SearchView()
            }
        }
        .searchable(text: $searchViewModel.searchText)
        .onSubmit(of: .search) {
            searchViewModel.search()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
