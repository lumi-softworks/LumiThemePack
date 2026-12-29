import Foundation
import LumiUI
import Testing
@testable import LumiThemePack

#if os(macOS)
import AppKit
import SwiftUI
#endif

@MainActor
struct FileIconThemeSectionTests {
    private func makeRegistry() -> LumiFileIconThemeRegistry {
        let suite = "FileIconThemeSectionTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return LumiFileIconThemeRegistry(userDefaults: defaults, storageKey: "icons")
    }

    private func makeContributor(id: String, name: String) -> LumiRuleBasedFileIconThemeContributor {
        LumiRuleBasedFileIconThemeContributor(
            id: id,
            displayName: name,
            extensionIcons: ["swift": .assetImage(name: "material-swift", bundle: nil)],
            defaultFile: .assetImage(name: "material-file", bundle: nil),
            defaultFolder: LumiFolderFileIcon(
                collapsed: .assetImage(name: "material-folder", bundle: nil),
                expanded: .assetImage(name: "material-folder-open", bundle: nil)
            )
        )
    }

    @Test
    func localizedStringsArePresentInEnglishAndChinese() throws {
        let titleKey = "File Icon Theme"
        let footerKey = "Choose which icon theme the file tree uses. Choices are saved on this device."
        let expectedLocalizations: [(String, String, String)] = [
            ("en", titleKey, titleKey),
            ("zh-Hans", titleKey, "文件图标主题"),
            ("zh-Hant", titleKey, "檔案圖示主題"),
        ]
        for (language, key, expected) in expectedLocalizations {
            let lprojPath = try #require(Bundle.module.path(forResource: language, ofType: "lproj"))
            let languageBundle = try #require(Bundle(path: lprojPath))
            #expect(languageBundle.localizedString(forKey: key, value: nil, table: nil) == expected)
        }

        let zhPath = try #require(Bundle.module.path(forResource: "zh-Hans", ofType: "lproj"))
        let zhBundle = try #require(Bundle(path: zhPath))
        let footer = zhBundle.localizedString(forKey: footerKey, value: nil, table: nil)
        #expect(!footer.isEmpty)
        #expect(footer != footerKey)
    }

    #if os(macOS)
    @Test
    func fileIconSectionRendersRegisteredThemesOffscreen() async throws {
        let registry = makeRegistry()
        registry.register(makeContributor(id: "material", name: "Material Icons"), autoSelectIfUnchosen: true)
        #expect(registry.selectedThemeID == "material")

        for style in [FileIconThemeSection.Style.horizontal, .formRows] {
            let hostingView = NSHostingView(
                rootView: FileIconThemeSection(registry: registry, style: style)
                    .frame(width: 600, height: 120)
            )
            hostingView.frame = NSRect(x: 0, y: 0, width: 600, height: 120)
            hostingView.layoutSubtreeIfNeeded()
            try await Task.sleep(nanoseconds: 50_000_000)
            hostingView.layoutSubtreeIfNeeded()
            #expect(hostingView.bounds.size.width == 600)
            hostingView.removeFromSuperview()
        }

        registry.unregister(themeID: "material")
        #expect(registry.selectedThemeID == LumiFileIconThemeRegistry.defaultThemeID)
    }
    #endif
}
