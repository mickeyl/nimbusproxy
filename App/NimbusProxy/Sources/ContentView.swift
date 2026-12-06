import NimbusProxyCore
import SwiftUI

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        let profileBinding = model.selectedProfileBinding()
        VStack(spacing: 0) {
            Image(nsImage: R.I.NimbusPlus)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.bannerHeight)
                .clipped()
                .accessibilityLabel(Text(R.L.Main_IMAGE_ACCESSIBILITY))

            VStack(alignment: .leading, spacing: Metrics.sectionGap) {
                header
                if !model.permissionGranted {
                    permissionNotice
                }
                if let errorMessage = model.errorMessage {
                    Text(errorMessage)
                        .font(Theme.TextRole.caption)
                        .foregroundStyle(Theme.ColorRole.destructive)
                }
                ProfileEditorView(model: model, profile: profileBinding)
                MappingListView(profile: profileBinding, onStructuralChange: model.mappingStructureDidChange)
                Text(R.L.Main_FOCUS_WARNING)
                    .font(Theme.TextRole.caption)
                    .foregroundStyle(Theme.ColorRole.secondaryText)
            }
            .padding(Metrics.pageInset)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .background(Theme.ColorRole.canvas)
        .frame(minWidth: Metrics.windowMinimumWidth, minHeight: Metrics.windowMinimumHeight)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: Metrics.rowGap) {
            VStack(alignment: .leading, spacing: 3) {
                Text(R.L.App_TITLE)
                    .font(Theme.TextRole.title)
                Text(connectionDescription)
                    .font(Theme.TextRole.secondary)
                    .foregroundStyle(Theme.ColorRole.secondaryText)
            }
            Spacer()
            statusBadge
            Toggle(R.L.Main_PROXY_ENABLE, isOn: Binding(
                get: { model.isProxyEnabled },
                set: { model.setProxyEnabled($0) }
            ))
        }
    }

    private var statusBadge: some View {
        let active = model.isRuntimeRunning
        return Text(active ? R.L.Main_PROXY_ACTIVE : R.L.Main_PROXY_INACTIVE)
            .font(Theme.TextRole.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(active ? Theme.ColorRole.success : Theme.ColorRole.secondaryText)
            .background((active ? Theme.ColorRole.success : Theme.ColorRole.secondaryText).opacity(0.14))
            .clipShape(Capsule())
    }

    private var permissionNotice: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(R.L.Main_PERMISSION_MISSING_TITLE, systemImage: "exclamationmark.triangle")
                .font(Theme.TextRole.section)
                .foregroundStyle(Theme.ColorRole.warning)
            Text(R.L.Main_PERMISSION_MISSING_BODY)
                .font(Theme.TextRole.secondary)
                .foregroundStyle(Theme.ColorRole.secondaryText)
            HStack {
                Button(R.L.Main_PERMISSION_OPEN, action: model.requestPermission)
                Button(R.L.Main_PERMISSION_RESTART, action: model.relaunch)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.ColorRole.warning.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous))
    }

    private var connectionDescription: String {
        switch model.connectionState {
            case .waiting:
                return R.L.Menu_STATUS_WAITING
            case .connected(let controller):
                return R.L.Menu_STATUS_CONNECTED(controller.descriptor.displayName)
        }
    }
}
