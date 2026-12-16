import CoreText
import Foundation

/// Registers the bundled OFL font files with CoreText at runtime.
@MainActor
public enum ThemeFontRegistrar {
    /// Exact bundled font file basenames without the extension.
    public static let fontFileNames: [String] = [
        "Literata-Regular",
        "Literata-Medium",
        "Literata-SemiBold",
        "Literata-Bold",
        "Literata-Italic",
        "Literata-SemiBoldItalic",
        "Manrope-Regular",
        "Manrope-Medium",
        "Manrope-SemiBold",
        "Manrope-Bold",
        "Manrope-ExtraBold",
        "BricolageGrotesque-Medium",
        "BricolageGrotesque-SemiBold",
        "BricolageGrotesque-Bold",
        "Geist-Regular",
        "Geist-Medium",
        "Geist-SemiBold",
        "Geist-Bold",
        "JetBrainsMono-Regular",
        "JetBrainsMono-Medium",
        "JetBrainsMono-SemiBold",
        "JetBrainsMono-Bold",
        "Gabarito-SemiBold",
        "Gabarito-Bold",
        "Gabarito-ExtraBold",
        "Gabarito-Black",
        "Onest-Regular",
        "Onest-Medium",
        "Onest-SemiBold",
        "Onest-Bold",
    ]

    /// Whether registration has already run in this process.
    private static var didRegister = false

    /// Registers every bundled theme font once per process.
    public static func registerIfNeeded() {
        guard !didRegister else { return }
        didRegister = true
        for name in fontFileNames {
            registerFont(named: name)
        }
    }

    /// Registers one bundled font file found at the app bundle root or Fonts folder.
    private static func registerFont(named name: String) {
        let candidates: [URL?] = [
            Bundle.main.url(forResource: name, withExtension: "ttf"),
            Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts"),
            Bundle.main.resourceURL?.appendingPathComponent("Fonts/\(name).ttf"),
        ]
        let fileManager = FileManager.default
        guard let url = candidates.compactMap(\.self).first(where: { fileManager.fileExists(atPath: $0.path) }) else {
            return
        }
        _ = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}
