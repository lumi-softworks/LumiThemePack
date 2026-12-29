import LumiUI
import SwiftUI

@MainActor
struct FileIconThemeSection: View {
    enum Style {
        case horizontal
        case formRows
    }

    @ObservedObject var registry: LumiFileIconThemeRegistry
    let style: Style

    var body: some View {
        switch style {
        case .horizontal:
            HStack(spacing: 12) {
                Label(LumiThemePackLocalization.string("File Icon Theme"), systemImage: "square.on.square")
                    .font(.appCaptionEmphasized)
                    .frame(minWidth: 120, alignment: .leading)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(registry.themes, id: \.id) { contributor in
                            optionChip(contributor)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        case .formRows:
            ForEach(registry.themes, id: \.id) { contributor in
                Button {
                    registry.select(themeID: contributor.id)
                } label: {
                    optionContent(contributor)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("lumi.setting.appearance.fileIconTheme.\(contributor.id)")
                .accessibilityAddTraits(registry.selectedThemeID == contributor.id ? [.isSelected] : [])
            }
        }
    }

    private func optionChip(_ contributor: any LumiFileIconThemeContributor) -> some View {
        let isActive = registry.selectedThemeID == contributor.id
        return Button {
            registry.select(themeID: contributor.id)
        } label: {
            optionContent(contributor)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isActive ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("lumi.setting.appearance.fileIconTheme.\(contributor.id)")
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }

    private func optionContent(_ contributor: any LumiFileIconThemeContributor) -> some View {
        HStack(spacing: 10) {
            previewIcons(for: contributor)
            Text(contributor.displayName)
                .font(.appCaption)
                .foregroundStyle(.primary)
                .lineLimit(1)
            Spacer(minLength: 4)
            Image(systemName: "checkmark")
                .font(.appCaptionEmphasized)
                .foregroundStyle(Color.accentColor)
                .opacity(registry.selectedThemeID == contributor.id ? 1 : 0)
                .accessibilityHidden(registry.selectedThemeID != contributor.id)
        }
    }

    private func previewIcons(for contributor: any LumiFileIconThemeContributor) -> some View {
        let samples = [
            LumiFileIconContext(
                url: URL(fileURLWithPath: "/Sources", isDirectory: true),
                fileName: "Sources",
                fileExtension: "",
                isDirectory: true,
                isExpanded: false,
                projectRootPath: "/"
            ),
            LumiFileIconContext(
                url: URL(fileURLWithPath: "/main.swift"),
                fileName: "main.swift",
                fileExtension: "swift",
                isDirectory: false,
                isExpanded: false,
                projectRootPath: "/"
            ),
            LumiFileIconContext(
                url: URL(fileURLWithPath: "/config.json"),
                fileName: "config.json",
                fileExtension: "json",
                isDirectory: false,
                isExpanded: false,
                projectRootPath: "/"
            ),
            LumiFileIconContext(
                url: URL(fileURLWithPath: "/README.md"),
                fileName: "README.md",
                fileExtension: "md",
                isDirectory: false,
                isExpanded: false,
                projectRootPath: "/"
            ),
        ]
        return HStack(spacing: 4) {
            ForEach(Array(samples.enumerated()), id: \.offset) { _, context in
                FileIconPreviewImage(icon: resolvedIcon(context, from: contributor), size: 14)
            }
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }

    private func resolvedIcon(
        _ context: LumiFileIconContext,
        from contributor: any LumiFileIconThemeContributor
    ) -> LumiFileIcon {
        if let icon = contributor.icon(for: context) { return icon }
        return context.isDirectory
            ? contributor.defaultFolderIcon(isExpanded: context.isExpanded)
            : contributor.defaultFileIcon()
    }
}

@MainActor
struct FileIconPreviewImage: View {
    let icon: LumiFileIcon
    let size: CGFloat

    var body: some View {
        switch icon {
        case .systemImage(let name):
            Image(systemName: name)
                .font(.system(size: size))
                .frame(width: size, height: size)
        case .assetImage(let name, let bundle):
            Image(name, bundle: bundle)
                .renderingMode(.original)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        }
    }
}
