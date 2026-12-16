import SwiftUI

/// One of the three switchable altreview visual themes.
public enum Theme: String, CaseIterable, Codable, Sendable, Identifiable {
    /// Editorial daylight reading desk.
    case margin
    /// Night lab instrument panel.
    case nocturne
    /// Sunny tactile color-blocked reader.
    case tempo

    /// Stable identifier matching the persisted raw value.
    public var id: String { rawValue }

    /// Human-readable theme name.
    public var displayName: String {
        switch self {
        case .margin: "Margin"
        case .nocturne: "Nocturne"
        case .tempo: "Tempo"
        }
    }

    /// Short theme description used in the picker.
    public var tagline: String {
        switch self {
        case .margin: "Editorial daylight"
        case .nocturne: "Night lab"
        case .tempo: "Sunny and tactile"
        }
    }

    /// Semantic color tokens for the theme.
    public var palette: ThemePalette {
        switch self {
        case .margin: .margin
        case .nocturne: .nocturne
        case .tempo: .tempo
        }
    }

    /// Dynamic Type typography tokens for the theme.
    public var typography: ThemeTypography {
        switch self {
        case .margin: .margin
        case .nocturne: .nocturne
        case .tempo: .tempo
        }
    }

    /// Spacing, shape, and control metrics for the theme.
    public var layout: ThemeLayout {
        switch self {
        case .margin: .margin
        case .nocturne: .nocturne
        case .tempo: .tempo
        }
    }

    /// Native SwiftUI motion tokens for the theme.
    public var motion: ThemeMotion {
        switch self {
        case .margin: .margin
        case .nocturne: .nocturne
        case .tempo: .tempo
        }
    }

    /// Preferred interface appearance for the theme.
    public var colorScheme: ColorScheme {
        self == .nocturne ? .dark : .light
    }
}
