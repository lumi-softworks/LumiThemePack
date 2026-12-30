import Foundation
import ProviderTheme
import Testing
@testable import LumiThemePack

@Suite("主题框架层与编辑层背景契约")
struct ThemeSurfaceHierarchyTests {
    @Test("VS Code Dark 使用官方 Dark+ 侧栏 #252526 与编辑器 #1E1E1E")
    func vscodeDarkMatchesOfficialDarkPlusLayers() {
        let palette = LumiThemeCatalog.vscodeDark.palette
        #expect(palette.backgroundDeep.dark.uppercased() == "252526")
        #expect(palette.backgroundMedium.dark.uppercased() == "1E1E1E")
        #expect(palette.backgroundLight.dark.uppercased() == "2D2D2D")
    }

    @Test("VS Code 自适应主题亮暗两档均符合官方 Light+/Dark+ 侧栏与编辑器分层")
    func vscodeAutoMatchesOfficialLightAndDarkLayers() {
        let palette = LumiThemeCatalog.vscodeAuto.palette
        #expect(palette.backgroundDeep.light.uppercased() == "F3F3F3")
        #expect(palette.backgroundMedium.light.uppercased() == "FFFFFF")
        #expect(palette.backgroundDeep.dark.uppercased() == "252526")
        #expect(palette.backgroundMedium.dark.uppercased() == "1E1E1E")
    }

    @Test("VS Code Light 维持 Light+ 侧栏 #F3F3F3 与编辑器 #FFFFFF")
    func vscodeLightKeepsOfficialLayers() {
        let palette = LumiThemeCatalog.vscodeLight.palette
        #expect(palette.backgroundDeep.light.uppercased() == "F3F3F3")
        #expect(palette.backgroundMedium.light.uppercased() == "FFFFFF")
    }

    @Test("全部内置主题的框架层底色与编辑器底色均不同，保证侧栏与编辑区可区分")
    func allThemesSeparateChromeFromEditorSurface() {
        for theme in LumiThemeCatalog.all {
            #expect(
                theme.palette.backgroundDeep.light.uppercased() != theme.palette.backgroundMedium.light.uppercased(),
                "\(theme.id) 的亮色框架层与编辑层背景不应相同"
            )
            #expect(
                theme.palette.backgroundDeep.dark.uppercased() != theme.palette.backgroundMedium.dark.uppercased(),
                "\(theme.id) 的暗色框架层与编辑层背景不应相同"
            )
        }
    }
}
