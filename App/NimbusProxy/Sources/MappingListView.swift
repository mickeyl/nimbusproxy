import NimbusProxyCore
import SwiftUI

struct MappingListView: View {
    @Binding var profile: MappingProfile
    var onStructuralChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(R.L.Main_MAPPINGS)
                    .font(Theme.TextRole.section)
                Spacer()
                Button(R.L.Main_ADD_MAPPING, action: addMapping)
                    .controlSize(.small)
            }

            HStack(spacing: Metrics.rowGap) {
                Text(R.L.Main_MAPPING_ENABLED)
                    .frame(width: 22, alignment: .leading)
                Text(R.L.Main_INPUT)
                    .frame(width: Metrics.inputColumnWidth, alignment: .leading)
                Text(R.L.Main_KEY)
                    .frame(width: Metrics.keyColumnWidth, alignment: .leading)
                Text(R.L.Main_REPEAT)
                    .frame(width: Metrics.repeatColumnWidth, alignment: .leading)
                Text(R.L.Main_NAME)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("")
                    .frame(width: 24)
            }
            .font(Theme.TextRole.caption)
            .foregroundStyle(Theme.ColorRole.secondaryText)

            if profile.mappings.isEmpty {
                ContentUnavailableView {
                    Label(R.L.Main_MAPPINGS, systemImage: "keyboard")
                } description: {
                    Text(R.L.Main_EMPTY_MAPPINGS)
                }
                .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach($profile.mappings) { $mapping in
                            MappingRowView(
                                mapping: $mapping,
                                onStructuralChange: onStructuralChange,
                                onDelete: { delete(mapping.id) }
                            )
                            Divider()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.ColorRole.surface)
                .clipShape(RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func addMapping() {
        profile.mappings.append(
            InputMapping(input: .a, key: .space, name: ControllerInput.a.localizedName)
        )
        onStructuralChange()
    }

    private func delete(_ id: InputMapping.ID) {
        profile.mappings.removeAll { $0.id == id }
        onStructuralChange()
    }
}
