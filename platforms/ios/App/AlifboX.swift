import SwiftUI

@main
struct AlifboXApp: App {
    var body: some Scene { WindowGroup { Guide() } }
}

private struct Guide: View {
    @State private var sample = ""
    @FocusState private var focused: Bool
    @Environment(\.openURL) private var openURL
    private let green = Color(red: 0.06, green: 0.35, blue: 0.30)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    Image(systemName: "keyboard.fill").font(.title2)
                        .foregroundStyle(.white).frame(width: 50, height: 50)
                        .background(green, in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading) {
                        Text("AlifboX").font(.title.bold())
                        Text("O‘zbekcha  ·  1995 → 2026").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                if !focused {
                    Text("Sozlamalarda General → Keyboard → Keyboards → Add New Keyboard orqali AlifboX’ni qo‘shing.").font(.body)
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: {
                        Label("Sozlamalarni ochish", systemImage: "gearshape").font(.headline)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                    }.buttonStyle(.borderedProminent).tint(green)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sinab ko‘ring").font(.title2.bold())
                    Text("🌐 orqali AlifboX’ni tanlang. choy yozing va bo‘sh joyni bosing.").foregroundStyle(.secondary)
                }
                TextField("choy  →  çoy", text: $sample, axis: .vertical)
                    .accessibilityIdentifier("sample")
                    .font(.title3).lineLimit(3...6).textInputAutocapitalization(.never)
                    .autocorrectionDisabled().focused($focused).padding(16)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                Label("Oflayn ishlaydi. To‘liq ruxsat kerak emas.", systemImage: "lock.shield")
                    .foregroundStyle(.secondary).font(.footnote)
            }.padding(22).frame(maxWidth: 600)
        }.frame(maxWidth: .infinity).background(Color(uiColor: .systemGroupedBackground))
        .scrollDismissesKeyboard(.interactively)
    }
}
