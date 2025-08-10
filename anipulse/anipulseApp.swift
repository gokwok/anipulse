//
//  anipulseApp.swift
//  anipulse
//
//  Created by 徐延东 on 2025/8/9.
//

import SwiftUI
import SwiftData

@main
struct anipulseApp: App {
    var sharedModelContainer: ModelContainer = {
        logDebug("Initializing SwiftData ModelContainer")
        
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            logInfo("SwiftData ModelContainer created successfully")
            return container
        } catch {
            logError("Failed to create ModelContainer", error: error)
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        setupApplication()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    logInfo("Main UI appeared, application ready for user interaction")
                }
                .onDisappear {
                    logInfo("Main UI disappeared")
                }
        }
        .modelContainer(sharedModelContainer)
        .onChange(of: scenePhase) { _, phase in
            handleScenePhaseChange(phase)
        }
    }
    
    @Environment(\.scenePhase) private var scenePhase
    
    // MARK: - Application Setup
    
    private func setupApplication() {
        logInfo("Anipulse application starting up")
        logDebug("App bundle identifier: \(Bundle.main.bundleIdentifier ?? "unknown")")
        logDebug("App version: \(getAppVersion())")
        logDebug("System version: \(getSystemVersion())")
        
        setupLogging()
        setupApplicationConfiguration()
        
        logInfo("Application setup completed successfully")
    }
    
    private func setupLogging() {
        logDebug("Initializing logging system")
        
        // Verify log directory is accessible
        let logFileURL = AnipulseLogger.shared.getLogFileURL()
        logDebug("Log file path: \(logFileURL.path)")
        
        // Log initial system info
        logInfo("Device model: \(getDeviceModel())")
        logDebug("Available memory: \(getAvailableMemory()) MB")
        logDebug("Storage space: \(getAvailableStorage()) GB")
    }
    
    private func setupApplicationConfiguration() {
        logDebug("Setting up application configuration")
        
        // Setup user defaults
        registerUserDefaults()
        
        // Setup network configuration
        setupNetworkConfiguration()
        
        logDebug("Application configuration setup completed")
    }
    
    // MARK: - Scene Phase Handling
    
    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background:
            logInfo("Application moved to background")
            performBackgroundTasks()
            
        case .inactive:
            logDebug("Application became inactive")
            
        case .active:
            logInfo("Application became active")
            performForegroundTasks()
            
        @unknown default:
            logWarning("Unknown scene phase encountered")
        }
    }
    
    private func performBackgroundTasks() {
        logDebug("Performing background tasks")
        
        // Save any pending data
        // Pause timers
        // Reduce memory usage if needed
        
        logDebug("Background tasks completed")
    }
    
    private func performForegroundTasks() {
        logDebug("Performing foreground tasks")
        
        // Resume timers
        // Refresh data if needed
        // Update UI components
        
        logDebug("Foreground tasks completed")
    }
    
    // MARK: - Helper Methods
    
    private func getAppVersion() -> String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown"
        return "\(version) (\(build))"
    }
    
    private func getSystemVersion() -> String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }
    
    private func getDeviceModel() -> String {
        #if os(iOS)
        return UIDevice.current.model
        #elseif os(macOS)
        return "Mac"
        #else
        return "Unknown"
        #endif
    }
    
    private func getAvailableMemory() -> Int {
        var memoryInfo = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let result: kern_return_t = withUnsafeMutablePointer(to: &memoryInfo) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        return result == KERN_SUCCESS ? Int(memoryInfo.resident_size) / (1024 * 1024) : 0
    }
    
    private func getAvailableStorage() -> Int {
        do {
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let values = try url.resourceValues(forKeys: [.volumeAvailableCapacityKey])
            if let capacity = values.volumeAvailableCapacity {
                return Int(capacity) / (1024 * 1024 * 1024)
            }
        } catch {
            logError("Failed to get available storage", error: error)
        }
        return 0
    }
    
    private func registerUserDefaults() {
        let defaults: [String: Any] = [
            "firstLaunch": true,
            "debugMode": false,
            "autoUpdate": true
        ]
        
        UserDefaults.standard.register(defaults: defaults)
        logDebug("User defaults registered successfully")
    }
    
    private func setupNetworkConfiguration() {
        // Setup network monitoring, timeouts, etc.
        logDebug("Network configuration setup completed")
    }
}
