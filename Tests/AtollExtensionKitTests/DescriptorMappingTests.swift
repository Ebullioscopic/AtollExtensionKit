import AtollRPC
import Foundation
import Testing
@testable import AtollExtensionKit

/// Encodes both values and compares their JSON trees, which proves the mapping
/// carries every field across unchanged.
private func jsonTree<T: Encodable>(_ value: T) throws -> NSDictionary {
    let data = try JSONEncoder().encode(value)
    return try #require(JSONSerialization.jsonObject(with: data) as? NSDictionary)
}

private let color = AtollExtensionKit.AtollColorDescriptor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.8)
private let font = AtollExtensionKit.AtollFontDescriptor(size: 14, weight: .bold, design: .rounded, isMonospacedDigit: true)
private let html = AtollExtensionKit.AtollWidgetWebContentDescriptor(
    html: "<p>hi</p>",
    preferredHeight: 180,
    isTransparent: false,
    allowLocalhostRequests: true,
    allowRemoteRequests: true,
    backgroundColor: color,
    maximumContentWidth: 300
)
private let appearance = AtollExtensionKit.AtollWidgetAppearanceOptions(
    tintColor: color,
    tintOpacity: 0.5,
    enableGlassHighlight: true,
    contentInsets: .init(top: 1, leading: 2, bottom: 3, trailing: 4),
    border: .init(color: color, opacity: 0.3, width: 2),
    shadow: .init(color: color, opacity: 0.4, radius: 10, offset: CGSize(width: 3, height: -3)),
    liquidGlassVariant: .init(7)
)
private let elements: [AtollExtensionKit.AtollWidgetContentElement] = [
    .text("Hello", font: font, color: color, alignment: .trailing),
    .icon(.appIcon(bundleIdentifier: "com.example", size: CGSize(width: 10, height: 12), cornerRadius: 3), tint: color),
    .progress(.bar(width: 40, height: 5, cornerRadius: 1, color: color), value: 0.3, color: color),
    .graph(data: [1, 2, 3], color: color, size: CGSize(width: 40, height: 20)),
    .gauge(value: 5, minValue: 0, maxValue: 10, style: .linear, color: color),
    .spacer(height: 6),
    .divider(color: color, thickness: 2),
    .webView(html),
]

@Suite("Descriptor mapping to AtollRPC")
struct DescriptorMappingTests {
    @Test("Every trailing content case maps 1:1")
    func trailingContentCases() throws {
        let cases: [AtollExtensionKit.AtollTrailingContent] = [
            .text("t", font: font, color: color),
            .marquee("m", font: font, minDuration: 2, color: nil),
            .countdownText(targetDate: Date(timeIntervalSince1970: 1_000), font: font, color: color),
            .icon(.symbol(name: "bolt", size: 18, weight: .heavy)),
            .spectrum(color: color),
            .animation(data: Data([1, 2, 3]), size: CGSize(width: 9, height: 8)),
            .none,
        ]
        for content in cases {
            let wrapper = AtollExtensionKit.AtollLiveActivityDescriptor(
                id: "a", bundleIdentifier: "b", title: "t", leadingIcon: .none, trailingContent: content
            )
            #expect(try jsonTree(wrapper) == jsonTree(wrapper.rpcValue))
        }
    }

    @Test("Live activity maps every field")
    func liveActivity() throws {
        let descriptor = AtollExtensionKit.AtollLiveActivityDescriptor(
            id: "timer",
            bundleIdentifier: "com.example.app",
            priority: .high,
            title: "Focus",
            subtitle: "25 min",
            leadingIcon: .image(data: Data([0xFF]), size: CGSize(width: 16, height: 16), cornerRadius: 2),
            progressIndicator: .ring(diameter: 20, strokeWidth: 2, color: color),
            progress: 0.42,
            accentColor: color,
            badgeIcon: .lottie(animationData: Data([7]), size: CGSize(width: 5, height: 5)),
            allowsMusicCoexistence: true,
            estimatedDuration: 1_500,
            metadata: ["k": "v"],
            leadingContent: .icon(.symbol(name: "timer")),
            centerTextStyle: .inline,
            sneakPeekConfig: .init(enabled: true, duration: 3, style: .inline, showOnUpdate: true),
            sneakPeekTitle: "Peek",
            sneakPeekSubtitle: "Sub"
        )
        let rpc = descriptor.rpcValue
        #expect(rpc.id == "timer")
        #expect(rpc.bundleIdentifier == "com.example.app")
        #expect(rpc.priority == .high)
        #expect(rpc.progress == 0.42)
        #expect(rpc.centerTextStyle == .inline)
        #expect(rpc.sneakPeekConfig?.style == .inline)
        #expect(rpc.isValid == descriptor.isValid)
        #expect(try jsonTree(descriptor) == jsonTree(rpc))
    }

    @Test("Progress indicators map 1:1", arguments: [
        AtollExtensionKit.AtollProgressIndicator.ring(diameter: 1, strokeWidth: 2, color: nil),
        .bar(width: nil, height: 3, cornerRadius: 4, color: color),
        .percentage(font: font, color: color),
        .countdown(font: font, color: nil),
        .lottie(animationData: Data([9]), size: CGSize(width: 2, height: 2)),
        .none,
    ])
    func progressIndicators(_ indicator: AtollExtensionKit.AtollProgressIndicator) throws {
        let descriptor = AtollExtensionKit.AtollLiveActivityDescriptor(
            id: "a", bundleIdentifier: "b", title: "t", leadingIcon: .none, progressIndicator: indicator
        )
        #expect(try jsonTree(descriptor) == jsonTree(descriptor.rpcValue))
    }

    @Test("Lock screen widget maps every field and content element")
    func lockScreenWidget() throws {
        let descriptor = AtollExtensionKit.AtollLockScreenWidgetDescriptor(
            id: "w",
            bundleIdentifier: "com.example.app",
            layoutStyle: .card,
            position: .init(alignment: .trailing, verticalOffset: 12, horizontalOffset: -8, clampMode: .relaxed),
            size: CGSize(width: 300, height: 150),
            material: .liquid,
            appearance: appearance,
            cornerRadius: 20,
            content: elements,
            accentColor: color,
            dismissOnUnlock: false,
            priority: .critical,
            metadata: ["a": "b"]
        )
        let rpc = descriptor.rpcValue
        #expect(rpc.content.count == elements.count)
        #expect(rpc.material == .liquid)
        #expect(rpc.position.clampMode == .relaxed)
        #expect(rpc.appearance?.liquidGlassVariant?.rawValue == 7)
        #expect(rpc.isValid == descriptor.isValid)
        #expect(try jsonTree(descriptor) == jsonTree(rpc))
    }

    @Test("Notch experience maps tab and minimalistic configurations")
    func notchExperience() throws {
        let sections = [
            AtollExtensionKit.AtollNotchContentSection(id: "s1", title: "T", subtitle: "S", layout: .columns, elements: Array(elements.prefix(4))),
            AtollExtensionKit.AtollNotchContentSection(layout: .metrics, elements: Array(elements.suffix(4))),
        ]
        let descriptor = AtollExtensionKit.AtollNotchExperienceDescriptor(
            id: "n",
            bundleIdentifier: "com.example.app",
            priority: .low,
            accentColor: color,
            metadata: ["x": "y"],
            tab: .init(
                title: "Dashboard",
                iconSymbolName: "gauge",
                badgeIcon: .symbol(name: "star"),
                preferredHeight: 200,
                appearance: appearance,
                sections: sections,
                webContent: html,
                allowWebInteraction: true,
                footnote: "note"
            ),
            minimalistic: .init(
                headline: "H",
                subtitle: "S",
                sections: [sections[0]],
                webContent: html,
                layout: .metrics,
                hidesMusicControls: false
            ),
            durationHint: 60
        )
        let rpc = descriptor.rpcValue
        #expect(rpc.tab?.sections.first?.layout == .columns)
        #expect(rpc.minimalistic?.layout == .metrics)
        #expect(rpc.isValid == descriptor.isValid)
        #expect(try jsonTree(descriptor) == jsonTree(rpc))
    }

    @Test("Notch tab contentLayout is transmitted")
    func notchContentLayoutIsTransmitted() throws {
        let tab = AtollExtensionKit.AtollNotchExperienceDescriptor.TabConfiguration(title: "T", contentLayout: .contentOnly)
        #expect(try jsonTree(tab.rpcValue) == jsonTree(tab))
        #expect(tab.rpcValue.contentLayout == .contentOnly)
    }

    @Test("The accent sentinel survives the color initializer")
    func accentSurvives() {
        #expect(AtollExtensionKit.AtollColorDescriptor.accent.isAccent)
        #expect(AtollExtensionKit.AtollColorDescriptor(red: 2, green: -0.5, blue: 0.5).red == 1)
        #expect(!AtollExtensionKit.AtollColorDescriptor(red: 2, green: -0.5, blue: 0.5).isAccent)
    }
}

@Suite("AtollRPC error mapping")
struct ErrorMappingTests {
    @Test func unreachableDependsOnInstallation() {
        guard case .atollNotInstalled = AtollExtensionKitError.from(AtollRPCError.atollNotReachable, atollInstalled: false) else {
            Issue.record("expected atollNotInstalled"); return
        }
        guard case .serviceUnavailable = AtollExtensionKitError.from(AtollRPCError.atollNotReachable, atollInstalled: true) else {
            Issue.record("expected serviceUnavailable"); return
        }
    }

    @Test func rpcErrorCodesMapToKitErrors() {
        let unauthorized = AtollRPCError.rpcError(code: AtollRPCErrorCode.unauthorized.rawValue, message: "no", data: nil)
        guard case .notAuthorized = AtollExtensionKitError.from(unauthorized, atollInstalled: true) else {
            Issue.record("expected notAuthorized"); return
        }
        let invalid = AtollRPCError.rpcError(code: AtollRPCErrorCode.descriptorInvalid.rawValue, message: "bad", data: nil)
        guard case .invalidDescriptor(let reason) = AtollExtensionKitError.from(invalid, atollInstalled: true) else {
            Issue.record("expected invalidDescriptor"); return
        }
        #expect(reason == "bad")
    }
}
