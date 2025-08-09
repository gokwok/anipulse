//
//  RecommendViewModel.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import Foundation
import SwiftUI

@Observable
class RecommendViewModel {
    var isLoading: Bool = false
    var recommendations: [String] = []
    
    init() {
        loadRecommendations()
    }
    
    func loadRecommendations() {
        isLoading = true
        // TODO: Implement recommendation loading logic
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.recommendations = ["推荐动画1", "推荐动画2", "推荐动画3"]
            self.isLoading = false
        }
    }
    
    func refreshRecommendations() {
        loadRecommendations()
    }
}