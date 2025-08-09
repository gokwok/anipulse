//
//  ProfileViewModel.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import Foundation
import SwiftUI

@Observable
class ProfileViewModel {
    var userName: String = "用户名"
    var userAvatar: String = ""
    var watchedCount: Int = 0
    var followingCount: Int = 0
    var isLoggedIn: Bool = false
    
    init() {
        loadUserProfile()
    }
    
    func loadUserProfile() {
        // TODO: Implement user profile loading logic
        userName = "动画爱好者"
        watchedCount = 42
        followingCount = 15
        isLoggedIn = true
    }
    
    func login() {
        // TODO: Implement login logic
        isLoggedIn = true
    }
    
    func logout() {
        // TODO: Implement logout logic
        isLoggedIn = false
        userName = ""
        watchedCount = 0
        followingCount = 0
    }
    
    func updateProfile(name: String) {
        userName = name
        // TODO: Save to backend
    }
}