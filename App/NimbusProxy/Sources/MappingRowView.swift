import NimbusProxyCore
import SwiftUI

struct MappingRowView: View {
    @Binding var mapping: InputMapping
    var onStructuralChange: () -> Void
    var onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Metrics.rowGap) {
            Toggle("", isOn: structuralBinding(\.isEnabled))
                .labelsHidden()
                .toggleStyle(.checkbox)
                .frame(width: 22, alignment: .leading)

            Picker("", selection: structuralBinding(\.input)) {
                ForEach(ControllerInput.allCases, id: \.self) { input in
                    Text(input.localizedName).tag(input)
                }
            }
            .labelsHidden()
            .frame(width: Metrics.inputColumnWidth, alignment: .leading)

            KeyCaptureButton(key: structuralBinding(\.key))
                .frame(width: Metrics.keyColumnWidth, height: Metrics.controlHeight)

            Toggle("", isOn: structuralBinding(\.repeats))
                .labelsHidden()
                .toggleStyle(.checkbox)
                .accessibilityLabel(Text(R.L.Main_REPEAT))
                .frame(width: Metrics.repeatColumnWidth, alignment: .leading)

            VStack(spacing: 4) {
                TextField(R.L.Main_NAME, text: $mapping.name)
                    .textFieldStyle(.roundedBorder)
                TextField(R.L.Main_NOTE, text: $mapping.note)
                    .textFieldStyle(.roundedBorder)
                    .font(Theme.TextRole.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "minus.circle")
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(R.L.Main_DELETE)
        }
        .padding(.vertical, 5)
    }

    private func structuralBinding<Value>(_ keyPath: WritableKeyPath<InputMapping, Value>) -> Binding<Value> where Value: Equatable {
        Binding(
            get: { mapping[keyPath: keyPath] },
            set: { value in
                guard mapping[keyPath: keyPath] != value else { return }
                mapping[keyPath: keyPath] = value
                onStructuralChange()
            }
        )
    }
}
