//
//  FollowViewModel.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import Foundation
import SwiftUI

@Observable
class FollowViewModel {
    var isLoading: Bool = false
    var followedAnimes: [String] = []
    var watchHistory: [String] = []
    
    init() {
        loadFollowedAnimes()
    }
    
    func loadFollowedAnimes() {
        isLoading = true
        // TODO: Implement followed animes loading logic
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.followedAnimes = ["追番动画1", "追番动画2", "追番动画3"]
            self.watchHistory = ["观看历史1", "观看历史2"]
            self.isLoading = false
        }
    }
    
    func addToFollowList(_ animeName: String) {
        if !followedAnimes.contains(animeName) {
            followedAnimes.append(animeName)
        }
    }
    
    func removeFromFollowList(_ animeName: String) {
        followedAnimes.removeAll { $0 == animeName }
    }
}