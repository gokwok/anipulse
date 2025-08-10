//
//  Constants.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/10.
//

import Foundation

/// Application constants and configuration values
enum Constants {
    
    // MARK: - Network Configuration
    
    /// Random User-Agent strings for HTTP requests
    /// Used to simulate different browsers and avoid detection
    static let userAgentsList = [
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/127.0.0.0 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/127.0.0.0 Safari/537.36 Edg/127.0.0.0",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:125.0) Gecko/20100101 Firefox/125.0",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.1",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.1 Safari/605.1.15",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36 Edg/124.0.0.0",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36 Edg/126.0.0.0"
    ]
    
    /// Random Accept-Language header values for HTTP requests
    /// Used to simulate different language preferences
    static let acceptLanguageList = [
        "zh-CN,zh;q=0.9",
        "zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6",
        "zh-CN,zh-TW;q=0.9,zh;q=0.8,en-US;q=0.7,en;q=0.6"
    ]
    
    // MARK: - Application Info
    
    /// Application version for API requests
    static let appVersion = "1.0.0" // This should be updated to match your app version
    
    /// Bangumi API HTTP headers
    /// Format required by Bangumi API documentation
    static var bangumiHTTPHeader: [String: String] {
        return [
            "user-agent": "Predidit/Anipulse/\(appVersion) (iOS) (https://github.com/Predidit/Anipulse)",
            "referer": ""
        ]
    }
    
    // MARK: - Video Configuration
    
    /// Default video aspect ratio options
    enum AspectRatioType: Int, CaseIterable {
        case auto = 1
        case cropFill = 2
        case stretchFill = 3
        
        var displayName: String {
            switch self {
            case .auto: return "自动"
            case .cropFill: return "裁切填充"
            case .stretchFill: return "拉伸填充"
            }
        }
    }
    
    // MARK: - Playback Configuration
    
    /// Available playback speed options
    static let defaultPlaySpeedList: [Double] = [
        0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5, 2.75, 3.0
    ]
}