import NimbusProxyCore
import SwiftUI

struct ProfileEditorView: View {
    @ObservedObject var model: AppModel
    @Binding var profile: MappingProfile
    @State private var showsDeleteConfirmation = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: Metrics.rowGap) {
                Picker(R.L.Main_PROFILE, selection: model.selectedProfileIDBinding()) {
                    ForEach(model.library.profiles) { candidate in
                        Text(candidate.name).tag(Optional(candidate.id))
                    }
                }
                .frame(minWidth: 230, idealWidth: 280)

                Button(R.L.Main_ADD_PROFILE, action: model.addProfile)
                    .controlSize(.small)
                Button(R.L.Main_DUPLICATE_PROFILE, action: model.duplicateSelectedProfile)
                    .controlSize(.small)
                Button(R.L.Main_DELETE_PROFILE, role: .destructive) {
                    showsDeleteConfirmation = true
                }
                .controlSize(.small)
            }

            TextField(R.L.Main_PROFILE_NAME, text: $profile.name)
                .textFieldStyle(.roundedBorder)
            TextField(R.L.Main_PROFILE_NOTE, text: $profile.note, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...3)
        }
        .alert(R.L.Dialog_DELETE_PROFILE_TITLE, isPresented: $showsDeleteConfirmation) {
            Button(R.L.Dialog_DELETE, role: .destructive, action: model.deleteSelectedProfile)
            Button(R.L.Dialog_CANCEL, role: .cancel) {}
        } message: {
            Text(R.L.Dialog_DELETE_PROFILE_BODY)
        }
    }
}
