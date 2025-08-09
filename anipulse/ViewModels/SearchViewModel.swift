//
//  SearchViewModel.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import Foundation
import SwiftUI

@Observable
class SearchViewModel {
    var searchText: String = ""
    var searchResults: [String] = []
    var isSearching: Bool = false
    var recentSearches: [String] = []
    var popularSearches: [String] = []
    
    init() {
        loadPopularSearches()
        loadRecentSearches()
    }
    
    func search() {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            return
        }
        
        isSearching = true
        
        // TODO: Implement actual search logic
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.searchResults = ["搜索结果1", "搜索结果2", "搜索结果3"]
            self.isSearching = false
            self.addToRecentSearches(self.searchText)
        }
    }
    
    func clearSearch() {
        searchText = ""
        searchResults = []
    }
    
    private func addToRecentSearches(_ query: String) {
        if !recentSearches.contains(query) {
            recentSearches.insert(query, at: 0)
            if recentSearches.count > 10 {
                recentSearches.removeLast()
            }
        }
    }
    
    private func loadPopularSearches() {
        popularSearches = ["热门搜索1", "热门搜索2", "热门搜索3"]
    }
    
    private func loadRecentSearches() {
        // TODO: Load from UserDefaults or CoreData
        recentSearches = []
    }
}