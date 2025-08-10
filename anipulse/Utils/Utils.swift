//
//  Utils.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/10.
//

import Foundation
import UIKit
import CommonCrypto

/// Core utility functions for the application
/// Contains commonly used helper methods for string processing, time formatting, network requests, etc.
class Utils {
    
    // MARK: - Random Generators
    
    /// Get a random User-Agent string from the predefined list
    /// - Returns: Random User-Agent string for HTTP requests
    static func getRandomUA() -> String {
        return Constants.userAgentsList.randomElement() ?? Constants.userAgentsList[0]
    }
    
    /// Get a random Accept-Language header value
    /// - Returns: Random Accept-Language string for HTTP requests
    static func getRandomAcceptLanguage() -> String {
        return Constants.acceptLanguageList.randomElement() ?? Constants.acceptLanguageList[0]
    }
    
    // MARK: - Video URL Processing
    
    /// Decode video source URL from iframe URL parameters
    /// Extracts m3u8 or mp4 URLs from URL query parameters
    /// - Parameter iframeUrl: The iframe URL containing video source
    /// - Returns: Decoded video URL (m3u8/mp4)
    static func decodeVideoSource(_ iframeUrl: String) -> String {
        guard let decodedUrl = iframeUrl.removingPercentEncoding else {
            return iframeUrl
        }
        
        // Regex pattern for m3u8 and mp4 URLs
        let pattern = #"(https?://.*?\.m3u8)|(https?://.*?\.mp4)"#
        let regex = try! NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        
        guard let url = URL(string: decodedUrl),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return iframeUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? iframeUrl
        }
        
        // Check each query parameter for video URLs
        for queryItem in queryItems {
            guard let value = queryItem.value else { continue }
            
            let range = NSRange(location: 0, length: value.utf16.count)
            if regex.firstMatch(in: value, options: [], range: range) != nil {
                return value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value
            }
        }
        
        return iframeUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? iframeUrl
    }
    
    // MARK: - Time Formatting
    
    /// Format timestamp to relative time string (e.g., "2小时前", "3天前")
    /// - Parameter timestamp: Unix timestamp in seconds
    /// - Returns: Relative time string in Chinese
    static func formatTimestampToRelativeTime(_ timestamp: Int) -> String {
        let currentTime = Date()
        let targetTime = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let difference = currentTime.timeIntervalSince(targetTime)
        
        let years = Int(difference) / (365 * 24 * 3600)
        let months = Int(difference) / (30 * 24 * 3600)
        let days = Int(difference) / (24 * 3600)
        let hours = Int(difference) / 3600
        let minutes = Int(difference) / 60
        
        if years > 0 {
            return "\(years)年前"
        } else if months > 0 {
            return "\(months)个月前"
        } else if days > 0 {
            return "\(days)天前"
        } else if hours > 0 {
            return "\(hours)小时前"
        } else if minutes > 0 {
            return "\(minutes)分钟前"
        } else {
            return "刚刚"
        }
    }
    
    /// Format timestamp with smart date display logic
    /// - Parameters:
    ///   - timestamp: Unix timestamp in seconds
    ///   - formatType: Format type ("list" or "detail")
    /// - Returns: Formatted date string
    static func dateFormat(_ timestamp: Int, formatType: String = "list") -> String {
        let currentTime = Int(Date().timeIntervalSince1970)
        let distance = currentTime - timestamp
        
        let currentYearFormat = "MM月dd日 HH:mm"
        let lastYearFormat = "yyyy年MM月dd日 HH:mm"
        
        if formatType == "detail" {
            return customTimestampString(timestamp: timestamp, dateFormat: "yyyy-MM-dd HH:mm")
        }
        
        if distance <= 60 {
            return "刚刚"
        } else if distance <= 3600 {
            return "\(distance / 60)分钟前"
        } else if distance <= 43200 { // 12 hours
            return "\(distance / 3600)小时前"
        } else {
            let currentDate = Date()
            let targetDate = Date(timeIntervalSince1970: TimeInterval(timestamp))
            
            let calendar = Calendar.current
            if calendar.component(.year, from: currentDate) == calendar.component(.year, from: targetDate) {
                return customTimestampString(timestamp: timestamp, dateFormat: currentYearFormat)
            } else {
                return customTimestampString(timestamp: timestamp, dateFormat: lastYearFormat)
            }
        }
    }
    
    /// Convert timestamp to custom formatted string
    /// - Parameters:
    ///   - timestamp: Unix timestamp in seconds (nil for current time)
    ///   - dateFormat: Date format string
    /// - Returns: Formatted date string
    static func customTimestampString(timestamp: Int? = nil, dateFormat: String) -> String {
        let timeInterval = TimeInterval(timestamp ?? Int(Date().timeIntervalSince1970))
        let date = Date(timeIntervalSince1970: timeInterval)
        
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat
        formatter.locale = Locale(identifier: "zh_CN")
        
        let formattedString = formatter.string(from: date)
        
        // Handle special cases for "today"
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        }
        
        return formattedString
    }
    
    /// Convert Duration to string format (HH:mm:ss or mm:ss)
    /// - Parameter duration: TimeInterval in seconds
    /// - Returns: Formatted duration string
    static func durationToString(_ duration: TimeInterval) -> String {
        let totalSeconds = Int(duration)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    // MARK: - Version Comparison
    
    /// Check if app needs update by comparing versions
    /// - Parameters:
    ///   - localVersion: Current app version (e.g., "1.0.0")
    ///   - remoteVersion: Remote version (e.g., "v1.0.1")
    /// - Returns: True if update is needed
    static func needUpdate(localVersion: String, remoteVersion: String) -> Bool {
        let localComponents = localVersion.split(separator: ".").compactMap { Int($0) }
        let remoteComponents = remoteVersion.replacingOccurrences(of: "v", with: "")
            .split(separator: ".").compactMap { Int($0) }
        
        let maxCount = max(localComponents.count, remoteComponents.count)
        
        for i in 0..<maxCount {
            let local = i < localComponents.count ? localComponents[i] : 0
            let remote = i < remoteComponents.count ? remoteComponents[i] : 0
            
            if remote > local {
                return true
            } else if remote < local {
                return false
            }
        }
        
        return false
    }
    
    // MARK: - String Processing
    
    /// Extract episode number from string (e.g., "第12话" -> 12)
    /// - Parameter input: Input string containing episode info
    /// - Returns: Episode number, 0 if not found
    static func extractEpisodeNumber(from input: String) -> Int {
        let pattern = #"第?(\d+)[话集]?"#
        let regex = try! NSRegularExpression(pattern: pattern)
        let range = NSRange(location: 0, length: input.utf16.count)
        
        if let match = regex.firstMatch(in: input, options: [], range: range) {
            let matchRange = match.range(at: 1)
            if let swiftRange = Range(matchRange, in: input) {
                return Int(input[swiftRange]) ?? 0
            }
        }
        
        return 0
    }
    
    /// Convert date string to weekday number (1 = Monday, 7 = Sunday)
    /// - Parameter dateString: Date string in format "yyyy-MM-dd"
    /// - Returns: Weekday number (1-7)
    static func dateStringToWeekday(_ dateString: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: dateString) else {
            return 1
        }
        
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        // Convert Sunday=1 to Monday=1 format
        return weekday == 1 ? 7 : weekday - 1
    }
    
    /// Get season string by month number
    /// - Parameter month: Month number (1-12)
    /// - Returns: Season string in Chinese
    static func getSeasonStringByMonth(_ month: Int) -> String {
        switch month {
        case 1...3: return "冬"
        case 4...6: return "春"
        case 7...9: return "夏"
        case 10...12: return "秋"
        default: return "春"
        }
    }
    
    // MARK: - Data Encoding
    
    /// Convert JSON string to Kazumi base64 format
    /// - Parameter jsonString: JSON string to encode
    /// - Returns: Kazumi base64 encoded string
    static func jsonToKazumiBase64(_ jsonString: String) -> String {
        guard let data = jsonString.data(using: .utf8) else {
            return ""
        }
        let base64String = data.base64EncodedString()
        return "kazumi://\(base64String)"
    }
    
    /// Convert Kazumi base64 format back to JSON string
    /// - Parameter kazumiBase64String: Kazumi base64 encoded string
    /// - Returns: Decoded JSON string
    static func kazumiBase64ToJson(_ kazumiBase64String: String) -> String {
        guard kazumiBase64String.hasPrefix("kazumi://") else {
            return ""
        }
        
        let base64String = String(kazumiBase64String.dropFirst(9))
        guard let data = Data(base64Encoded: base64String),
              let jsonString = String(data: data, encoding: .utf8) else {
            return ""
        }
        
        return jsonString
    }
    
    // MARK: - Color Processing
    
    /// Generate UIColor from danmaku color value
    /// - Parameter colorValue: Integer color value
    /// - Returns: UIColor object
    static func generateDanmakuColor(_ colorValue: Int) -> UIColor {
        let red = CGFloat((colorValue >> 16) & 0xFF) / 255.0
        let green = CGFloat((colorValue >> 8) & 0xFF) / 255.0
        let blue = CGFloat(colorValue & 0xFF) / 255.0
        
        return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
    }
    
    // MARK: - API Signature
    
    /// Generate DanDan Play API signature
    /// - Parameters:
    ///   - path: API path
    ///   - timestamp: Unix timestamp
    /// - Returns: Base64 encoded signature
    static func generateDandanSignature(path: String, timestamp: Int) -> String {
        let id = Mortis.id
        let value = Mortis.value
        let data = "\(id)\(timestamp)\(path)\(value)"
        
        return data.sha256Base64()
    }
}

// MARK: - String Extensions

private extension String {
    /// Generate SHA256 hash and return base64 encoded string
    func sha256Base64() -> String {
        guard let data = self.data(using: .utf8) else { return "" }
        
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash)
        }
        
        let hashData = Data(hash)
        return hashData.base64EncodedString()
    }
}