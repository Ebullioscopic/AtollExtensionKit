//
//  AtollRPCMapping.swift
//  AtollExtensionKit
//
//  1:1 conversion of AtollExtensionKit descriptor types into their AtollRPC
//  counterparts, which are what actually travel to Atoll.
//

import CoreGraphics
import Foundation
import AtollRPC

// MARK: - Shared primitives

extension AtollColorDescriptor {
    var rpcValue: AtollRPC.AtollColorDescriptor {
        AtollRPC.AtollColorDescriptor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

extension AtollLiveActivityPriority {
    var rpcValue: AtollRPC.AtollLiveActivityPriority {
        switch self {
        case .low: return .low
        case .normal: return .normal
        case .high: return .high
        case .critical: return .critical
        }
    }
}

extension AtollFontWeight {
    var rpcValue: AtollRPC.AtollFontWeight {
        switch self {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        }
    }
}

extension AtollFontDesign {
    var rpcValue: AtollRPC.AtollFontDesign {
        switch self {
        case .default: return .default
        case .serif: return .serif
        case .rounded: return .rounded
        case .monospaced: return .monospaced
        }
    }
}

extension AtollFontDescriptor {
    var rpcValue: AtollRPC.AtollFontDescriptor {
        AtollRPC.AtollFontDescriptor(
            size: size,
            weight: weight.rpcValue,
            design: design.rpcValue,
            isMonospacedDigit: isMonospacedDigit
        )
    }
}

extension AtollIconDescriptor {
    var rpcValue: AtollRPC.AtollIconDescriptor {
        switch self {
        case let .symbol(name, size, weight):
            return .symbol(name: name, size: size, weight: weight.rpcValue)
        case let .image(data, size, cornerRadius):
            return .image(data: data, size: size, cornerRadius: cornerRadius)
        case let .appIcon(bundleIdentifier, size, cornerRadius):
            return .appIcon(bundleIdentifier: bundleIdentifier, size: size, cornerRadius: cornerRadius)
        case let .lottie(animationData, size):
            return .lottie(animationData: animationData, size: size)
        case .none:
            return .none
        }
    }
}

extension AtollProgressIndicator {
    var rpcValue: AtollRPC.AtollProgressIndicator {
        switch self {
        case let .ring(diameter, strokeWidth, color):
            return .ring(diameter: diameter, strokeWidth: strokeWidth, color: color?.rpcValue)
        case let .bar(width, height, cornerRadius, color):
            return .bar(width: width, height: height, cornerRadius: cornerRadius, color: color?.rpcValue)
        case let .percentage(font, color):
            return .percentage(font: font.rpcValue, color: color?.rpcValue)
        case let .countdown(font, color):
            return .countdown(font: font.rpcValue, color: color?.rpcValue)
        case let .lottie(animationData, size):
            return .lottie(animationData: animationData, size: size)
        case .none:
            return .none
        }
    }
}

// MARK: - Live activities

extension AtollCenterTextStyle {
    var rpcValue: AtollRPC.AtollCenterTextStyle {
        switch self {
        case .inheritUser: return .inheritUser
        case .standard: return .standard
        case .inline: return .inline
        }
    }
}

extension AtollSneakPeekStyle {
    var rpcValue: AtollRPC.AtollSneakPeekStyle {
        switch self {
        case .standard: return .standard
        case .inline: return .inline
        }
    }
}

extension AtollSneakPeekConfig {
    var rpcValue: AtollRPC.AtollSneakPeekConfig {
        AtollRPC.AtollSneakPeekConfig(
            enabled: enabled,
            duration: duration,
            style: style?.rpcValue,
            showOnUpdate: showOnUpdate
        )
    }
}

extension AtollTrailingContent {
    var rpcValue: AtollRPC.AtollTrailingContent {
        switch self {
        case let .text(text, font, color):
            return .text(text, font: font.rpcValue, color: color?.rpcValue)
        case let .marquee(text, font, minDuration, color):
            return .marquee(text, font: font.rpcValue, minDuration: minDuration, color: color?.rpcValue)
        case let .countdownText(targetDate, font, color):
            return .countdownText(targetDate: targetDate, font: font.rpcValue, color: color?.rpcValue)
        case let .icon(descriptor):
            return .icon(descriptor.rpcValue)
        case let .spectrum(color):
            return .spectrum(color: color.rpcValue)
        case let .animation(data, size):
            return .animation(data: data, size: size)
        case .none:
            return .none
        }
    }
}

extension AtollLiveActivityDescriptor {
    var rpcValue: AtollRPC.AtollLiveActivityDescriptor {
        AtollRPC.AtollLiveActivityDescriptor(
            id: id,
            bundleIdentifier: bundleIdentifier,
            priority: priority.rpcValue,
            title: title,
            subtitle: subtitle,
            leadingIcon: leadingIcon.rpcValue,
            trailingContent: trailingContent.rpcValue,
            progressIndicator: progressIndicator?.rpcValue,
            progress: progress,
            accentColor: accentColor.rpcValue,
            badgeIcon: badgeIcon?.rpcValue,
            allowsMusicCoexistence: allowsMusicCoexistence,
            estimatedDuration: estimatedDuration,
            metadata: metadata,
            leadingContent: leadingContent?.rpcValue,
            centerTextStyle: centerTextStyle.rpcValue,
            sneakPeekConfig: sneakPeekConfig?.rpcValue,
            sneakPeekTitle: sneakPeekTitle,
            sneakPeekSubtitle: sneakPeekSubtitle
        )
    }
}

// MARK: - Lock screen widgets

extension AtollWidgetLayoutStyle {
    var rpcValue: AtollRPC.AtollWidgetLayoutStyle {
        switch self {
        case .inline: return .inline
        case .circular: return .circular
        case .card: return .card
        case .custom: return .custom
        }
    }
}

extension AtollWidgetPosition {
    var rpcValue: AtollRPC.AtollWidgetPosition {
        let rpcAlignment: AtollRPC.AtollWidgetPosition.Alignment
        switch alignment {
        case .leading: rpcAlignment = .leading
        case .center: rpcAlignment = .center
        case .trailing: rpcAlignment = .trailing
        }
        let rpcClampMode: AtollRPC.AtollWidgetPosition.ClampMode
        switch clampMode {
        case .safeRegion: rpcClampMode = .safeRegion
        case .relaxed: rpcClampMode = .relaxed
        case .unconstrained: rpcClampMode = .unconstrained
        }
        return AtollRPC.AtollWidgetPosition(
            alignment: rpcAlignment,
            verticalOffset: verticalOffset,
            horizontalOffset: horizontalOffset,
            clampMode: rpcClampMode
        )
    }
}

extension AtollWidgetMaterial {
    var rpcValue: AtollRPC.AtollWidgetMaterial {
        switch self {
        case .frosted: return .frosted
        case .liquid: return .liquid
        case .solid: return .solid
        case .semiTransparent: return .semiTransparent
        case .clear: return .clear
        }
    }
}

extension AtollLiquidGlassVariant {
    var rpcValue: AtollRPC.AtollLiquidGlassVariant {
        AtollRPC.AtollLiquidGlassVariant(rawValue)
    }
}

extension AtollWidgetContentInsets {
    var rpcValue: AtollRPC.AtollWidgetContentInsets {
        AtollRPC.AtollWidgetContentInsets(top: top, leading: leading, bottom: bottom, trailing: trailing)
    }
}

extension AtollWidgetBorderStyle {
    var rpcValue: AtollRPC.AtollWidgetBorderStyle {
        AtollRPC.AtollWidgetBorderStyle(color: color.rpcValue, opacity: opacity, width: width)
    }
}

extension AtollWidgetShadowStyle {
    var rpcValue: AtollRPC.AtollWidgetShadowStyle {
        AtollRPC.AtollWidgetShadowStyle(color: color.rpcValue, opacity: opacity, radius: radius, offset: offset)
    }
}

extension AtollWidgetAppearanceOptions {
    var rpcValue: AtollRPC.AtollWidgetAppearanceOptions {
        AtollRPC.AtollWidgetAppearanceOptions(
            tintColor: tintColor?.rpcValue,
            tintOpacity: tintOpacity,
            enableGlassHighlight: enableGlassHighlight,
            contentInsets: contentInsets?.rpcValue,
            border: border?.rpcValue,
            shadow: shadow?.rpcValue,
            liquidGlassVariant: liquidGlassVariant?.rpcValue
        )
    }
}

extension AtollWidgetWebContentDescriptor {
    var rpcValue: AtollRPC.AtollWidgetWebContentDescriptor {
        AtollRPC.AtollWidgetWebContentDescriptor(
            html: html,
            preferredHeight: preferredHeight,
            isTransparent: isTransparent,
            allowLocalhostRequests: allowLocalhostRequests,
            allowRemoteRequests: allowRemoteRequests,
            backgroundColor: backgroundColor?.rpcValue,
            maximumContentWidth: maximumContentWidth
        )
    }
}

extension AtollWidgetContentElement {
    var rpcValue: AtollRPC.AtollWidgetContentElement {
        switch self {
        case let .text(text, font, color, alignment):
            let rpcAlignment: AtollRPC.AtollWidgetContentElement.TextAlignment
            switch alignment {
            case .leading: rpcAlignment = .leading
            case .center: rpcAlignment = .center
            case .trailing: rpcAlignment = .trailing
            }
            return .text(text, font: font.rpcValue, color: color?.rpcValue, alignment: rpcAlignment)
        case let .icon(descriptor, tint):
            return .icon(descriptor.rpcValue, tint: tint?.rpcValue)
        case let .progress(indicator, value, color):
            return .progress(indicator.rpcValue, value: value, color: color?.rpcValue)
        case let .graph(data, color, size):
            return .graph(data: data, color: color.rpcValue, size: size)
        case let .gauge(value, minValue, maxValue, style, color):
            let rpcStyle: AtollRPC.AtollWidgetContentElement.GaugeStyle
            switch style {
            case .circular: rpcStyle = .circular
            case .linear: rpcStyle = .linear
            }
            return .gauge(value: value, minValue: minValue, maxValue: maxValue, style: rpcStyle, color: color?.rpcValue)
        case let .spacer(height):
            return .spacer(height: height)
        case let .divider(color, thickness):
            return .divider(color: color.rpcValue, thickness: thickness)
        case let .webView(descriptor):
            return .webView(descriptor.rpcValue)
        }
    }
}

extension AtollLockScreenWidgetDescriptor {
    var rpcValue: AtollRPC.AtollLockScreenWidgetDescriptor {
        AtollRPC.AtollLockScreenWidgetDescriptor(
            id: id,
            bundleIdentifier: bundleIdentifier,
            layoutStyle: layoutStyle.rpcValue,
            position: position.rpcValue,
            size: size,
            material: material.rpcValue,
            appearance: appearance?.rpcValue,
            cornerRadius: cornerRadius,
            content: content.map(\.rpcValue),
            accentColor: accentColor.rpcValue,
            dismissOnUnlock: dismissOnUnlock,
            priority: priority.rpcValue,
            metadata: metadata
        )
    }
}

// MARK: - Notch experiences

extension AtollNotchContentSection {
    var rpcValue: AtollRPC.AtollNotchContentSection {
        let rpcLayout: AtollRPC.AtollNotchContentSection.Layout
        switch layout {
        case .stack: rpcLayout = .stack
        case .columns: rpcLayout = .columns
        case .metrics: rpcLayout = .metrics
        }
        return AtollRPC.AtollNotchContentSection(
            id: id,
            title: title,
            subtitle: subtitle,
            layout: rpcLayout,
            elements: elements.map(\.rpcValue)
        )
    }
}

extension AtollNotchExperienceDescriptor.TabConfiguration {
    /// `contentLayout` has no AtollRPC counterpart yet, so it is not transmitted;
    /// Atoll renders the standard layout, exactly as hosts that predate the field do.
    var rpcValue: AtollRPC.AtollNotchExperienceDescriptor.TabConfiguration {
        AtollRPC.AtollNotchExperienceDescriptor.TabConfiguration(
            title: title,
            iconSymbolName: iconSymbolName,
            badgeIcon: badgeIcon?.rpcValue,
            preferredHeight: preferredHeight,
            appearance: appearance?.rpcValue,
            sections: sections.map(\.rpcValue),
            webContent: webContent?.rpcValue,
            allowWebInteraction: allowWebInteraction,
            footnote: footnote
        )
    }
}

extension AtollNotchExperienceDescriptor.MinimalisticConfiguration {
    var rpcValue: AtollRPC.AtollNotchExperienceDescriptor.MinimalisticConfiguration {
        let rpcLayout: AtollRPC.AtollNotchExperienceDescriptor.MinimalisticLayout
        switch layout {
        case .stack: rpcLayout = .stack
        case .metrics: rpcLayout = .metrics
        case .custom: rpcLayout = .custom
        }
        return AtollRPC.AtollNotchExperienceDescriptor.MinimalisticConfiguration(
            headline: headline,
            subtitle: subtitle,
            sections: sections.map(\.rpcValue),
            webContent: webContent?.rpcValue,
            layout: rpcLayout,
            hidesMusicControls: hidesMusicControls
        )
    }
}

extension AtollNotchExperienceDescriptor {
    var rpcValue: AtollRPC.AtollNotchExperienceDescriptor {
        AtollRPC.AtollNotchExperienceDescriptor(
            id: id,
            bundleIdentifier: bundleIdentifier,
            priority: priority.rpcValue,
            accentColor: accentColor.rpcValue,
            metadata: metadata,
            tab: tab?.rpcValue,
            minimalistic: minimalistic?.rpcValue,
            durationHint: durationHint
        )
    }
}

// MARK: - Errors

extension AtollExtensionKitError {
    /// Translates an AtollRPC failure into the error vocabulary AtollExtensionKit has always exposed.
    static func from(_ error: Error, atollInstalled: Bool) -> AtollExtensionKitError {
        if let error = error as? AtollExtensionKitError { return error }
        guard let rpcError = error as? AtollRPCError else {
            return .connectionFailed(underlying: error)
        }
        switch rpcError {
        case .atollNotReachable:
            return atollInstalled ? .serviceUnavailable : .atollNotInstalled
        case let .incompatibleVersion(required, found):
            return .incompatibleVersion(required: required, found: found)
        case .notAuthorized:
            return .notAuthorized
        case let .invalidDescriptor(reason):
            return .invalidDescriptor(reason: reason)
        case .connectionFailed, .timeout:
            return .connectionFailed(underlying: rpcError)
        case .serviceUnavailable:
            return .serviceUnavailable
        case let .limitExceeded(limit):
            return .limitExceeded(limit: limit)
        case let .rpcError(code, message, _):
            switch AtollRPCErrorCode(rawValue: code) {
            case .unauthorized, .notPaired:
                return .notAuthorized
            case .descriptorInvalid, .invalidParams:
                return .invalidDescriptor(reason: message)
            case .featureDisabled, .transportNotAllowed:
                return .serviceUnavailable
            default:
                return .unknown(rpcError.localizedDescription)
            }
        case let .unknown(message):
            return .unknown(message)
        }
    }
}
