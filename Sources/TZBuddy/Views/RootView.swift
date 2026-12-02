import SwiftUI

struct RootView: View {
    let store: ZoneStore
    let panel: PanelState

    static let width: CGFloat = 320

    var body: some View {
        Group {
            switch panel.route {
            case .zones:
                ZoneListView(store: store, panel: panel)
            case .settings:
                SettingsView(store: store, panel: panel)
            case .addZone:
                ZonePickerView(store: store, panel: panel)
            }
        }
        .frame(width: Self.width)
        .animation(.snappy(duration: 0.2), value: panel.route)
    }
}

/// Shared title bar for every screen in the panel.
struct PanelHeader<Trailing: View>: View {
    let title: String
    var back: (() -> Void)?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 8) {
            if let back {
                Button(action: back) {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .help("Back")
                .accessibilityLabel("Back")
            }
            Text(title)
                .font(.headline)
            Spacer()
            trailing
        }
        .padding(.horizontal, 16)
        .frame(height: 40)
    }
}

extension PanelHeader where Trailing == EmptyView {
    init(title: String, back: (() -> Void)? = nil) {
        self.init(title: title, back: back) { EmptyView() }
    }
}
