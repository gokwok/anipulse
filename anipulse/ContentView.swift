//
//  ContentView.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI
import SwiftData

// MARK: - Common Page Header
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

// MARK: - SimplePageView
/// Minimal scaffold used by all tabs in this prototype.
struct SimplePageView: View {
    let title: String
    let message: String

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                PageHeader(title: title)
                Text(message)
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

// MARK: - ContentView
struct ContentView: View {
    @State private var searchText = ""

    var body: some View {
        TabView {
            Tab("推荐", systemImage: "sparkles") {
                SimplePageView(title: "推荐", message: "推荐页面内容")
            }
            Tab("时间表", systemImage: "calendar") {
                SimplePageView(title: "时间表", message: "时间表页面内容")
            }
            Tab("追番", systemImage: "play.rectangle.fill") {
                SimplePageView(title: "追番", message: "追番页面内容")
            }
            Tab("我的", systemImage: "person.crop.circle") {
                SimplePageView(title: "我的", message: "我的页面内容")
            }
            Tab("搜索", systemImage: "magnifyingglass", role: .search) {
                NavigationStack {
                    SimplePageView(title: "搜索", message: "搜索页面内容")
                }
            }
        }
        .searchable(text: $searchText)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
