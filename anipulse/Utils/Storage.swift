//
//  Storage.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/10.
//

import Foundation

/// UserDefaults storage keys and utilities
/// Provides type-safe access to app settings stored in UserDefaults
enum Storage {
    
    // MARK: - UserDefaults Keys
    
    /// Setting keys for UserDefaults storage
    enum SettingKey {
        // MARK: - Playback Settings
        static let defaultPlaySpeed = "defaultPlaySpeed"
        static let defaultAspectRatioType = "defaultAspectRatioType"
        static let autoPlay = "autoPlay"
        static let playResume = "playResume"
        
        // MARK: - Danmaku Settings
        static let danmakuEnabledByDefault = "danmakuEnabledByDefault"
        static let danmakuOpacity = "danmakuOpacity"
        static let danmakuFontSize = "danmakuFontSize"
        static let danmakuArea = "danmakuArea"
        static let danmakuColor = "danmakuColor"
        static let danmakuFontWeight = "danmakuFontWeight"
        static let danmakuBiliBiliSource = "danmakuBiliBiliSource"
        static let danmakuGamerSource = "danmakuGamerSource"
        static let danmakuDanDanSource = "danmakuDanDanSource"
        
        // MARK: - App Settings
        static let autoUpdate = "autoUpdate"
        static let privateMode = "privateMode"
        static let showPlayerError = "showPlayerError"
        
        // MARK: - Network Settings
        static let enableSystemProxy = "enableSystemProxy"
        
        // MARK: - WebDAV Settings
        static let webDavEnable = "webDavEnable"
        static let webDavEnableHistory = "webDavEnableHistory"
        static let webDavEnableCollect = "webDavEnableCollect"
        static let webDavURL = "webDavURL"
        static let webDavUsername = "webDavUsername"
        static let webDavPassword = "webDavPassword"
    }
    
    // MARK: - UserDefaults Helpers
    
    /// Shared UserDefaults instance
    private static let userDefaults = UserDefaults.standard
    
    /// Save a value to UserDefaults
    /// - Parameters:
    ///   - value: The value to save
    ///   - key: The key to save under
    static func set<T>(_ value: T, forKey key: String) {
        userDefaults.set(value, forKey: key)
        userDefaults.synchronize()
    }
    
    /// Retrieve a value from UserDefaults
    /// - Parameters:
    ///   - key: The key to retrieve
    ///   - defaultValue: Default value if key doesn't exist
    /// - Returns: The stored value or default value
    static func get<T>(_ key: String, defaultValue: T) -> T {
        let value = userDefaults.object(forKey: key)
        return value as? T ?? defaultValue
    }
    
    /// Retrieve a string value from UserDefaults
    /// - Parameters:
    ///   - key: The key to retrieve
    ///   - defaultValue: Default value if key doesn't exist
    /// - Returns: The stored string or default value
    static func getString(_ key: String, defaultValue: String = "") -> String {
        return userDefaults.string(forKey: key) ?? defaultValue
    }
    
    /// Retrieve a boolean value from UserDefaults
    /// - Parameters:
    ///   - key: The key to retrieve
    ///   - defaultValue: Default value if key doesn't exist
    /// - Returns: The stored boolean or default value
    static func getBool(_ key: String, defaultValue: Bool = false) -> Bool {
        if userDefaults.object(forKey: key) == nil {
            return defaultValue
        }
        return userDefaults.bool(forKey: key)
    }
    
    /// Retrieve a double value from UserDefaults
    /// - Parameters:
    ///   - key: The key to retrieve
    ///   - defaultValue: Default value if key doesn't exist
    /// - Returns: The stored double or default value
    static func getDouble(_ key: String, defaultValue: Double = 0.0) -> Double {
        if userDefaults.object(forKey: key) == nil {
            return defaultValue
        }
        return userDefaults.double(forKey: key)
    }
    
    /// Retrieve an integer value from UserDefaults
    /// - Parameters:
    ///   - key: The key to retrieve
    ///   - defaultValue: Default value if key doesn't exist
    /// - Returns: The stored integer or default value
    static func getInt(_ key: String, defaultValue: Int = 0) -> Int {
        if userDefaults.object(forKey: key) == nil {
            return defaultValue
        }
        return userDefaults.integer(forKey: key)
    }
    
    /// Remove a value from UserDefaults
    /// - Parameter key: The key to remove
    static func remove(forKey key: String) {
        userDefaults.removeObject(forKey: key)
        userDefaults.synchronize()
    }
}