//
//  Logger.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/10.
//

import Foundation
import os.log

/// Logging levels for AnipulseLogger
enum LogLevel: Int, CaseIterable {
    case debug = 0
    case info = 1
    case warning = 2
    case error = 3
    
    var description: String {
        switch self {
        case .debug: return "DEBUG"
        case .info: return "INFO"
        case .warning: return "WARNING"
        case .error: return "ERROR"
        }
    }
    
    var osLogType: OSLogType {
        switch self {
        case .debug: return .debug
        case .info: return .info
        case .warning: return .fault
        case .error: return .error
        }
    }
}

/// Thread-safe logger for Anipulse application
/// Provides console and file logging with error level persistence
class AnipulseLogger {
    
    // MARK: - Singleton
    static let shared = AnipulseLogger()
    private init() {
        setupLogDirectory()
    }
    
    // MARK: - Properties
    private let osLog = OSLog(subsystem: "com.gokwok.anipulse", category: "general")
    private let fileManager = FileManager.default
    private let logQueue = DispatchQueue(label: "com.gokwok.anipulse.logger", qos: .utility)
    
    /// Log file URL in application support directory
    private lazy var logFileURL: URL = {
        let appSupportDir = fileManager.urls(for: .applicationSupportDirectory, 
                                           in: .userDomainMask).first!
        let logDir = appSupportDir.appendingPathComponent("logs")
        return logDir.appendingPathComponent("anipulse_logs.log")
    }()
    
    /// Log directory URL
    private lazy var logDirectoryURL: URL = {
        let appSupportDir = fileManager.urls(for: .applicationSupportDirectory, 
                                           in: .userDomainMask).first!
        return appSupportDir.appendingPathComponent("logs")
    }()
    
    // MARK: - Setup
    
    /// Create log directory if it doesn't exist
    private func setupLogDirectory() {
        do {
            try fileManager.createDirectory(at: logDirectoryURL, 
                                          withIntermediateDirectories: true)
        } catch {
            os_log("Failed to create log directory: %@", log: osLog, type: .error, error.localizedDescription)
        }
    }
    
    // MARK: - Logging Methods
    
    /// Main logging method
    /// - Parameters:
    ///   - level: Log level
    ///   - message: Log message
    ///   - file: Source file (automatically filled)
    ///   - function: Source function (automatically filled)
    ///   - line: Source line (automatically filled)
    ///   - error: Optional error object
    func log(_ level: LogLevel, 
             _ message: String, 
             file: String = #file, 
             function: String = #function, 
             line: Int = #line, 
             error: Error? = nil) {
        
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let logMessage = "[\(level.description)] [\(fileName):\(line)] \(function) - \(message)"
        
        // Console logging using os_log
        if #available(iOS 14.0, macOS 11.0, *) {
            let logger = Logger(subsystem: "com.gokwok.anipulse", category: "general")
            switch level {
            case .debug:
                logger.debug("\(logMessage)")
            case .info:
                logger.info("\(logMessage)")
            case .warning:
                logger.warning("\(logMessage)")
            case .error:
                logger.error("\(logMessage)")
            }
        } else {
            os_log("%@", log: osLog, type: level.osLogType, logMessage)
        }
        
        // File logging for error level
        if level == .error {
            writeToFile(message: logMessage, error: error)
        }
    }
    
    /// Simple file logging without console output
    /// - Parameter message: Message to log
    func simpleLog(_ message: String) {
        let timestamp = DateFormatter.logTimestamp.string(from: Date())
        let logEntry = "**\(timestamp)** \n\(message) \n"
        
        logQueue.async { [weak self] in
            self?.appendToFile(logEntry)
        }
    }
    
    /// Debug level logging
    func debug(_ message: String, 
               file: String = #file, 
               function: String = #function, 
               line: Int = #line) {
        log(.debug, message, file: file, function: function, line: line)
    }
    
    /// Info level logging
    func info(_ message: String, 
              file: String = #file, 
              function: String = #function, 
              line: Int = #line) {
        log(.info, message, file: file, function: function, line: line)
    }
    
    /// Warning level logging
    func warning(_ message: String, 
                 file: String = #file, 
                 function: String = #function, 
                 line: Int = #line) {
        log(.warning, message, file: file, function: function, line: line)
    }
    
    /// Error level logging with optional Error object
    func error(_ message: String, 
               error: Error? = nil, 
               file: String = #file, 
               function: String = #function, 
               line: Int = #line) {
        log(.error, message, file: file, function: function, line: line, error: error)
    }
    
    // MARK: - File Operations
    
    /// Write error message to log file
    private func writeToFile(message: String, error: Error?) {
        let timestamp = DateFormatter.logTimestamp.string(from: Date())
        var logEntry = "**\(timestamp)** \n\(message) \n"
        
        if let error = error {
            logEntry += "Error: \(error.localizedDescription) \n"
            if let nsError = error as NSError? {
                logEntry += "Domain: \(nsError.domain), Code: \(nsError.code) \n"
                if !nsError.userInfo.isEmpty {
                    logEntry += "UserInfo: \(nsError.userInfo) \n"
                }
            }
        }
        
        logEntry += "\n"
        
        logQueue.async { [weak self] in
            self?.appendToFile(logEntry)
        }
    }
    
    /// Append log entry to file
    private func appendToFile(_ logEntry: String) {
        guard let data = logEntry.data(using: .utf8) else { return }
        
        if fileManager.fileExists(atPath: logFileURL.path) {
            // Append to existing file
            if let fileHandle = try? FileHandle(forWritingTo: logFileURL) {
                defer { fileHandle.closeFile() }
                fileHandle.seekToEndOfFile()
                fileHandle.write(data)
            }
        } else {
            // Create new file
            fileManager.createFile(atPath: logFileURL.path, contents: data)
        }
    }
    
    // MARK: - Log Management
    
    /// Get the log file URL
    /// - Returns: URL of the log file, creates file if it doesn't exist
    func getLogFileURL() -> URL {
        if !fileManager.fileExists(atPath: logFileURL.path) {
            fileManager.createFile(atPath: logFileURL.path, contents: Data())
        }
        return logFileURL
    }
    
    /// Clear all logs from file
    /// - Returns: Success status
    @discardableResult
    func clearLogs() -> Bool {
        do {
            try "".write(to: logFileURL, atomically: true, encoding: .utf8)
            return true
        } catch {
            os_log("Failed to clear logs: %@", log: osLog, type: .error, error.localizedDescription)
            return false
        }
    }
    
    /// Get log file size in bytes
    /// - Returns: File size in bytes, 0 if file doesn't exist
    func getLogFileSize() -> Int64 {
        guard let attributes = try? fileManager.attributesOfItem(atPath: logFileURL.path),
              let fileSize = attributes[.size] as? Int64 else {
            return 0
        }
        return fileSize
    }
    
    /// Check if log file exists
    /// - Returns: True if log file exists
    func logFileExists() -> Bool {
        return fileManager.fileExists(atPath: logFileURL.path)
    }
}

// MARK: - DateFormatter Extension

private extension DateFormatter {
    static let logTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        return formatter
    }()
}

// MARK: - Global Logger Functions

/// Global debug logging function
func logDebug(_ message: String, 
              file: String = #file, 
              function: String = #function, 
              line: Int = #line) {
    AnipulseLogger.shared.debug(message, file: file, function: function, line: line)
}

/// Global info logging function
func logInfo(_ message: String, 
             file: String = #file, 
             function: String = #function, 
             line: Int = #line) {
    AnipulseLogger.shared.info(message, file: file, function: function, line: line)
}

/// Global warning logging function
func logWarning(_ message: String, 
                file: String = #file, 
                function: String = #function, 
                line: Int = #line) {
    AnipulseLogger.shared.warning(message, file: file, function: function, line: line)
}

/// Global error logging function
func logError(_ message: String, 
              error: Error? = nil, 
              file: String = #file, 
              function: String = #function, 
              line: Int = #line) {
    AnipulseLogger.shared.error(message, error: error, file: file, function: function, line: line)
}

/// Global simple logging function (file only)
func logSimple(_ message: String) {
    AnipulseLogger.shared.simpleLog(message)
}