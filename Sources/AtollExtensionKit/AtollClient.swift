//
//  AtollClient.swift
//  AtollExtensionKit
//
//  Main client interface for third-party apps to communicate with Atoll.
//

import AppKit
import AtollRPC
import Foundation

/// Main client class for interacting with Atoll.
///
/// Requests travel over AtollRPC (JSON-RPC on Atoll's unix socket or local
/// WebSocket), so any app can talk to either edition of Atoll regardless of
/// its bundle identifier.
@MainActor
public final class AtollClient: @unchecked Sendable {
    /// Shared singleton instance
    public static let shared = AtollClient()

    private static let atollBundleIdentifiers = [
        "com.ebullioscopic.Atoll",
        "com.Ebullioscopic.Atoll",
        "com.ebullioscopic.Atoll.dev",
        "com.Ebullioscopic.Atoll.dev"
    ]

    private let rpcClient: AtollRPCClient

    /// Initialize a new AtollClient instance.
    /// For most use cases, use `AtollClient.shared` instead.
    public init() {
        self.rpcClient = AtollRPCClient()
    }

    // MARK: - Installation & Version Checks

    /// Check if Atoll is installed on this system.
    public var isAtollInstalled: Bool {
        let isRunning = Self.atollBundleIdentifiers.contains {
            !NSRunningApplication.runningApplications(withBundleIdentifier: $0).isEmpty
        }
        if isRunning || AtollDiscovery.read() != nil {
            return true
        }

        let workspace = NSWorkspace.shared
        if Self.atollBundleIdentifiers.contains(where: { workspace.urlForApplication(withBundleIdentifier: $0) != nil }) {
            return true
        }

        let fallbackPaths = [
            "/Applications/Atoll.app",
            NSString(string: NSHomeDirectory()).appendingPathComponent("Applications/Atoll.app")
        ]
        return fallbackPaths.contains { FileManager.default.fileExists(atPath: $0) }
    }

    /// Get the installed Atoll version.
    public func getAtollVersion() async throws -> String {
        try await perform { try await $0.getAtollVersion() }
    }

    /// Check version compatibility.
    public func checkCompatibility(minimumVersion: String = "1.0.0") async throws {
        try await perform { try await $0.checkCompatibility(minimumVersion: minimumVersion) }
    }

    // MARK: - Authorization

    /// Request authorization to display live activities.
    /// This will prompt the user if not already authorized.
    public func requestAuthorization() async throws -> Bool {
        try await perform { try await $0.requestAuthorization() }
    }

    /// Check if the app is currently authorized.
    public func checkAuthorization() async throws -> Bool {
        try await perform { try await $0.checkAuthorization() }
    }

    /// Register a callback for authorization status changes.
    public func onAuthorizationChange(_ callback: @escaping (Bool) -> Void) {
        rpcClient.onAuthorizationChange(callback)
    }

    // MARK: - Live Activities

    /// Present a live activity.
    /// - Parameter descriptor: The activity descriptor
    /// - Throws: AtollExtensionKitError if presentation fails
    public func presentLiveActivity(_ descriptor: AtollLiveActivityDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Descriptor validation failed")
        }
        try await perform { try await $0.presentLiveActivity(descriptor.rpcValue) }
    }

    /// Update an existing live activity.
    /// - Parameter descriptor: Updated descriptor (must have same ID)
    /// - Throws: AtollExtensionKitError if update fails
    public func updateLiveActivity(_ descriptor: AtollLiveActivityDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Descriptor validation failed")
        }
        try await perform { try await $0.updateLiveActivity(descriptor.rpcValue) }
    }

    /// Dismiss a live activity.
    /// - Parameter activityID: The activity identifier to dismiss
    /// - Throws: AtollExtensionKitError if dismissal fails
    public func dismissLiveActivity(activityID: String) async throws {
        try await perform { try await $0.dismissLiveActivity(activityID: activityID) }
    }

    /// Register a callback for when an activity is dismissed (by user or system).
    /// - Parameter activityID: The activity to monitor
    /// - Parameter callback: Called when activity is dismissed
    public func onActivityDismiss(activityID: String, callback: @escaping () -> Void) {
        rpcClient.onActivityDismiss(activityID: activityID, callback: callback)
    }

    // MARK: - Lock Screen Widgets

    /// Present a lock screen widget.
    /// - Parameter descriptor: The widget descriptor
    /// - Throws: AtollExtensionKitError if presentation fails
    public func presentLockScreenWidget(_ descriptor: AtollLockScreenWidgetDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Widget descriptor validation failed")
        }
        try await perform { try await $0.presentLockScreenWidget(descriptor.rpcValue) }
    }

    /// Update an existing lock screen widget.
    /// - Parameter descriptor: Updated descriptor (must have same ID)
    /// - Throws: AtollExtensionKitError if update fails
    public func updateLockScreenWidget(_ descriptor: AtollLockScreenWidgetDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Widget descriptor validation failed")
        }
        try await perform { try await $0.updateLockScreenWidget(descriptor.rpcValue) }
    }

    /// Dismiss a lock screen widget.
    /// - Parameter widgetID: The widget identifier to dismiss
    /// - Throws: AtollExtensionKitError if dismissal fails
    public func dismissLockScreenWidget(widgetID: String) async throws {
        try await perform { try await $0.dismissLockScreenWidget(widgetID: widgetID) }
    }

    /// Register a callback for when a widget is dismissed.
    /// - Parameter widgetID: The widget to monitor
    /// - Parameter callback: Called when widget is dismissed
    public func onWidgetDismiss(widgetID: String, callback: @escaping () -> Void) {
        rpcClient.onWidgetDismiss(widgetID: widgetID, callback: callback)
    }

    // MARK: - Notch Experiences

    /// Present a notch experience (standard + minimalistic layouts).
    /// - Parameter descriptor: The notch descriptor
    public func presentNotchExperience(_ descriptor: AtollNotchExperienceDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Notch descriptor validation failed")
        }
        try await perform { try await $0.presentNotchExperience(descriptor.rpcValue) }
    }

    /// Update a notch experience.
    /// - Parameter descriptor: Updated descriptor (must match ID)
    public func updateNotchExperience(_ descriptor: AtollNotchExperienceDescriptor) async throws {
        guard descriptor.isValid else {
            throw AtollExtensionKitError.invalidDescriptor(reason: "Notch descriptor validation failed")
        }
        try await perform { try await $0.updateNotchExperience(descriptor.rpcValue) }
    }

    /// Dismiss a notch experience.
    /// - Parameter experienceID: Identifier of the notch experience
    public func dismissNotchExperience(experienceID: String) async throws {
        try await perform { try await $0.dismissNotchExperience(experienceID: experienceID) }
    }

    /// Register a callback for notch experience dismissal events.
    public func onNotchExperienceDismiss(experienceID: String, callback: @escaping () -> Void) {
        rpcClient.onNotchExperienceDismiss(experienceID: experienceID, callback: callback)
    }

    // MARK: - Private Helpers

    private func perform<T>(_ operation: (AtollRPCClient) async throws -> T) async throws -> T {
        do {
            return try await operation(rpcClient)
        } catch {
            throw AtollExtensionKitError.from(error, atollInstalled: isAtollInstalled)
        }
    }
}
