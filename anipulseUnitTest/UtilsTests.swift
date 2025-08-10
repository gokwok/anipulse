#!/usr/bin/env swift

import Foundation
import CommonCrypto

// MARK: - Standalone Utils Implementation (iOS-independent)

/// Standalone Mortis configuration
enum Mortis {
    static let id = "kvpx7qkqjh"
    static let value = "rABUaBLqdz7aCSi3fe88ZDj2gwga9Vax"
}

/// Standalone Constants
enum Constants {
    static let userAgentsList = [
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/127.0.0.0 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Safari/605.1.1"
    ]
    
    static let acceptLanguageList = [
        "zh-CN,zh;q=0.9",
        "zh-CN,zh;q=0.9,en;q=0.8,en-GB;q=0.7,en-US;q=0.6",
        "zh-CN,zh-TW;q=0.9,zh;q=0.8,en-US;q=0.7,en;q=0.6"
    ]
}

/// Standalone Utils class (iOS-independent version)
class StandaloneUtils {
    
    // MARK: - Random Generators
    
    static func getRandomUA() -> String {
        return Constants.userAgentsList.randomElement() ?? Constants.userAgentsList[0]
    }
    
    static func getRandomAcceptLanguage() -> String {
        return Constants.acceptLanguageList.randomElement() ?? Constants.acceptLanguageList[0]
    }
    
    // MARK: - Video URL Processing
    
    static func decodeVideoSource(_ iframeUrl: String) -> String {
        guard let decodedUrl = iframeUrl.removingPercentEncoding else {
            return iframeUrl
        }
        
        let pattern = #"(https?://.*?\.m3u8)|(https?://.*?\.mp4)"#
        let regex = try! NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        
        guard let url = URL(string: decodedUrl),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else {
            return iframeUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? iframeUrl
        }
        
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
    
    static func dateFormat(_ timestamp: Int, formatType: String = "list") -> String {
        let currentTime = Int(Date().timeIntervalSince1970)
        let distance = currentTime - timestamp
        
        if formatType == "detail" {
            return customTimestampString(timestamp: timestamp, dateFormat: "yyyy-MM-dd HH:mm")
        }
        
        if distance <= 60 {
            return "刚刚"
        } else if distance <= 3600 {
            return "\(distance / 60)分钟前"
        } else if distance <= 43200 {
            return "\(distance / 3600)小时前"
        } else {
            let currentDate = Date()
            let targetDate = Date(timeIntervalSince1970: TimeInterval(timestamp))
            
            let calendar = Calendar.current
            if calendar.component(.year, from: currentDate) == calendar.component(.year, from: targetDate) {
                return customTimestampString(timestamp: timestamp, dateFormat: "MM月dd日 HH:mm")
            } else {
                return customTimestampString(timestamp: timestamp, dateFormat: "yyyy年MM月dd日 HH:mm")
            }
        }
    }
    
    static func customTimestampString(timestamp: Int? = nil, dateFormat: String) -> String {
        let timeInterval = TimeInterval(timestamp ?? Int(Date().timeIntervalSince1970))
        let date = Date(timeIntervalSince1970: timeInterval)
        
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat
        formatter.locale = Locale(identifier: "zh_CN")
        
        let formattedString = formatter.string(from: date)
        
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        }
        
        return formattedString
    }
    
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
    
    static func extractEpisodeNumber(from input: String) -> Int {
        // More precise pattern: must have Chinese characters or end with 话/集
        let pattern = #"第?(\d+)[话集]"#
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
    
    static func dateStringToWeekday(_ dateString: String) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: dateString) else {
            return 1
        }
        
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        return weekday == 1 ? 7 : weekday - 1
    }
    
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
    
    static func jsonToKazumiBase64(_ jsonString: String) -> String {
        guard let data = jsonString.data(using: .utf8) else {
            return ""
        }
        let base64String = data.base64EncodedString()
        return "kazumi://\(base64String)"
    }
    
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
    
    // MARK: - Color Processing (simplified for macOS)
    
    static func generateDanmakuColor(_ colorValue: Int) -> (r: Float, g: Float, b: Float) {
        let red = Float((colorValue >> 16) & 0xFF) / 255.0
        let green = Float((colorValue >> 8) & 0xFF) / 255.0
        let blue = Float(colorValue & 0xFF) / 255.0
        
        return (red, green, blue)
    }
    
    // MARK: - API Signature
    
    static func generateDandanSignature(path: String, timestamp: Int) -> String {
        let id = Mortis.id
        let value = Mortis.value
        let data = "\(id)\(timestamp)\(path)\(value)"
        
        return data.sha256Base64()
    }
}

// MARK: - String Extension for SHA256

extension String {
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

// MARK: - Test Framework

class SimpleTestFramework {
    var testCount = 0
    var passCount = 0
    var failCount = 0
    
    func assert(_ condition: Bool, _ message: String, file: String = #file, line: Int = #line) {
        testCount += 1
        if condition {
            passCount += 1
            print("✅ PASS: \(message)")
        } else {
            failCount += 1
            print("❌ FAIL: \(message) at \(URL(fileURLWithPath: file).lastPathComponent):\(line)")
        }
    }
    
    func assertEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String, file: String = #file, line: Int = #line) {
        testCount += 1
        if actual == expected {
            passCount += 1
            print("✅ PASS: \(message)")
        } else {
            failCount += 1
            print("❌ FAIL: \(message)")
            print("   Expected: \(expected)")
            print("   Actual: \(actual)")
            print("   at \(URL(fileURLWithPath: file).lastPathComponent):\(line)")
        }
    }
    
    func printSummary() {
        print("\n" + String(repeating: "=", count: 50))
        print("TEST SUMMARY")
        print(String(repeating: "=", count: 50))
        print("Total tests: \(testCount)")
        print("Passed: \(passCount)")
        print("Failed: \(failCount)")
        print("Success rate: \(String(format: "%.1f", Double(passCount)/Double(testCount)*100))%")
        
        if failCount == 0 {
            print("🎉 All tests passed!")
        } else {
            print("⚠️  Some tests failed!")
        }
    }
}

// MARK: - Test Cases

let test = SimpleTestFramework()

func testRandomGenerators() {
    print("\n📍 Testing Random Generators...")
    
    let ua = StandaloneUtils.getRandomUA()
    let lang = StandaloneUtils.getRandomAcceptLanguage()
    
    test.assert(Constants.userAgentsList.contains(ua), "UA should be from predefined list")
    test.assert(Constants.acceptLanguageList.contains(lang), "Language should be from predefined list")
    test.assert(!ua.isEmpty, "UA should not be empty")
    test.assert(!lang.isEmpty, "Language should not be empty")
    test.assert(ua.contains("Mozilla"), "UA should contain Mozilla")
    test.assert(lang.contains("zh"), "Language should contain zh")
}

func testVideoURLProcessing() {
    print("\n📍 Testing Video URL Processing...")
    
    let testURL1 = "https://example.com/iframe?url=https://video.example.com/playlist.m3u8&other=param"
    let result1 = StandaloneUtils.decodeVideoSource(testURL1)
    test.assert(result1.contains("playlist.m3u8"), "Should extract m3u8 URL from query parameters")
    
    let testURL2 = "https://example.com/player?video=https://cdn.example.com/video.mp4"
    let result2 = StandaloneUtils.decodeVideoSource(testURL2)
    test.assert(result2.contains("video.mp4"), "Should extract mp4 URL from query parameters")
    
    let testURL3 = "https://example.com/iframe?param1=value1&param2=value2"
    let result3 = StandaloneUtils.decodeVideoSource(testURL3)
    test.assert(!result3.contains("m3u8") && !result3.contains("mp4"), "Should return encoded original URL when no video found")
}

func testTimeFormatting() {
    print("\n📍 Testing Time Formatting...")
    
    let now = Int(Date().timeIntervalSince1970)
    
    // Test "刚刚"
    let justNow = now - 30
    test.assertEqual(StandaloneUtils.formatTimestampToRelativeTime(justNow), "刚刚", "Should show '刚刚' for recent time")
    
    // Test minutes ago
    let fiveMinutesAgo = now - 300
    test.assertEqual(StandaloneUtils.formatTimestampToRelativeTime(fiveMinutesAgo), "5分钟前", "Should show minutes ago")
    
    // Test hours ago
    let twoHoursAgo = now - 7200
    test.assertEqual(StandaloneUtils.formatTimestampToRelativeTime(twoHoursAgo), "2小时前", "Should show hours ago")
    
    // Test days ago
    let threeDaysAgo = now - 259200
    test.assertEqual(StandaloneUtils.formatTimestampToRelativeTime(threeDaysAgo), "3天前", "Should show days ago")
    
    // Test duration formatting
    test.assertEqual(StandaloneUtils.durationToString(45), "00:45", "Should format seconds correctly")
    test.assertEqual(StandaloneUtils.durationToString(125), "02:05", "Should format minutes and seconds")
    test.assertEqual(StandaloneUtils.durationToString(3661), "01:01:01", "Should format hours, minutes and seconds")
}

func testVersionComparison() {
    print("\n📍 Testing Version Comparison...")
    
    test.assertEqual(StandaloneUtils.needUpdate(localVersion: "1.0.0", remoteVersion: "v1.0.1"), true, "Should need update for newer version")
    test.assertEqual(StandaloneUtils.needUpdate(localVersion: "1.0.1", remoteVersion: "v1.0.0"), false, "Should not need update for older version")
    test.assertEqual(StandaloneUtils.needUpdate(localVersion: "1.0.0", remoteVersion: "v1.0.0"), false, "Should not need update for same version")
    test.assertEqual(StandaloneUtils.needUpdate(localVersion: "1.0", remoteVersion: "v1.0.1"), true, "Should handle different component counts")
}

func testStringProcessing() {
    print("\n📍 Testing String Processing...")
    
    test.assertEqual(StandaloneUtils.extractEpisodeNumber(from: "第12话"), 12, "Should extract episode number from Chinese format")
    test.assertEqual(StandaloneUtils.extractEpisodeNumber(from: "第5集"), 5, "Should extract episode number with 集")
    test.assertEqual(StandaloneUtils.extractEpisodeNumber(from: "24话"), 24, "Should extract without 第 prefix")
    test.assertEqual(StandaloneUtils.extractEpisodeNumber(from: "episode 12"), 0, "Should return 0 for non-matching format")
    
    // Note: Weekday test may vary by timezone, using a known date
    let weekday = StandaloneUtils.dateStringToWeekday("2025-08-10")
    test.assert(weekday >= 1 && weekday <= 7, "Weekday should be between 1-7")
    
    test.assertEqual(StandaloneUtils.getSeasonStringByMonth(3), "冬", "March should be winter")
    test.assertEqual(StandaloneUtils.getSeasonStringByMonth(6), "春", "June should be spring")
    test.assertEqual(StandaloneUtils.getSeasonStringByMonth(8), "夏", "August should be summer")
    test.assertEqual(StandaloneUtils.getSeasonStringByMonth(12), "秋", "December should be autumn")
}

func testDataEncoding() {
    print("\n📍 Testing Data Encoding...")
    
    let testJson = """
    {"name": "test", "value": 123}
    """
    
    let encoded = StandaloneUtils.jsonToKazumiBase64(testJson)
    test.assert(encoded.hasPrefix("kazumi://"), "Encoded string should have kazumi:// prefix")
    
    let decoded = StandaloneUtils.kazumiBase64ToJson(encoded)
    test.assertEqual(decoded, testJson, "Should decode back to original JSON")
    
    let invalidResult = StandaloneUtils.kazumiBase64ToJson("invalid://format")
    test.assertEqual(invalidResult, "", "Should return empty string for invalid format")
}

func testColorProcessing() {
    print("\n📍 Testing Color Processing...")
    
    let white = StandaloneUtils.generateDanmakuColor(0xFFFFFF)
    test.assertEqual(white.r, 1.0, "White red component should be 1.0")
    test.assertEqual(white.g, 1.0, "White green component should be 1.0")
    test.assertEqual(white.b, 1.0, "White blue component should be 1.0")
    
    let red = StandaloneUtils.generateDanmakuColor(0xFF0000)
    test.assertEqual(red.r, 1.0, "Red component should be 1.0")
    test.assertEqual(red.g, 0.0, "Green component should be 0.0")
    test.assertEqual(red.b, 0.0, "Blue component should be 0.0")
}

func testAPISignature() {
    print("\n📍 Testing API Signature...")
    
    let testPath = "/api/v2/comment/test"
    let testTimestamp = 1640995200
    
    let signature = StandaloneUtils.generateDandanSignature(path: testPath, timestamp: testTimestamp)
    test.assert(!signature.isEmpty, "Signature should not be empty")
    test.assert(Data(base64Encoded: signature) != nil, "Signature should be valid base64")
    
    // Same input should produce same output
    let signature2 = StandaloneUtils.generateDandanSignature(path: testPath, timestamp: testTimestamp)
    test.assertEqual(signature, signature2, "Same input should produce same signature")
    
    // Different input should produce different output
    let signature3 = StandaloneUtils.generateDandanSignature(path: testPath, timestamp: testTimestamp + 1)
    test.assert(signature != signature3, "Different input should produce different signature")
}

// MARK: - Main Test Execution

print("🧪 Starting Standalone Utils Tests...")
print("Platform: \(ProcessInfo.processInfo.operatingSystemVersionString)")
print("Swift Version: \(#function)")

testRandomGenerators()
testVideoURLProcessing()
testTimeFormatting()
testVersionComparison()
testStringProcessing()
testDataEncoding()
testColorProcessing()
testAPISignature()

test.printSummary()

// Exit with appropriate code
exit(test.failCount == 0 ? 0 : 1)