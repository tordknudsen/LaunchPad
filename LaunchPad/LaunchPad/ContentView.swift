import SwiftUI
import PhotosUI
import Combine

struct AppShortcut: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var url: String
    var symbol: String = "app.fill"
    var iconData: Data? = nil
}

@MainActor
final class ShortcutStore: ObservableObject {
    @Published var shortcuts: [AppShortcut] = [] { didSet { save() } }
    private let key = "launchpad.shortcuts.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([AppShortcut].self, from: data) {
            shortcuts = saved
        } else {
            shortcuts = [
                AppShortcut(name: "Safari", url: "https://www.apple.com", symbol: "safari"),
                AppShortcut(name: "Messages", url: "sms:", symbol: "message.fill"),
                AppShortcut(name: "Mail", url: "mailto:", symbol: "envelope.fill"),
                AppShortcut(name: "Phone", url: "tel:", symbol: "phone.fill")
            ]
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(shortcuts) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}

struct ContentView: View {
    @StateObject private var store = ShortcutStore()
    @State private var editing: AppShortcut?
    @State private var showEditor = false
    @State private var search = ""
    private let columns = [GridItem(.adaptive(minimum: 88), spacing: 18)]

    private var visible: [AppShortcut] {
        search.isEmpty ? store.shortcuts : store.shortcuts.filter {
            $0.name.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.shortcuts.isEmpty {
                    ContentUnavailableView("No shortcuts yet", systemImage: "square.grid.2x2",
                        description: Text("Tap + to add an app shortcut."))
                        .padding(.top, 60)
                } else {
                    LazyVGrid(columns: columns, spacing: 24) {
                        ForEach(visible) { item in
                            ShortcutTile(item: item) { launch(item) }
                                .contextMenu {
                                    Button("Edit", systemImage: "pencil") {
                                        editing = item; showEditor = true
                                    }
                                    Button("Move up", systemImage: "arrow.up") { move(item, -1) }
                                    Button("Move down", systemImage: "arrow.down") { move(item, 1) }
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        store.shortcuts.removeAll { $0.id == item.id }
                                    }
                                }
                        }
                    }.padding()
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("LaunchPad")
            .searchable(text: $search, prompt: "Find shortcut")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editing = nil; showEditor = true
                    } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Add shortcut")
                }
            }
            .sheet(isPresented: $showEditor) {
                ShortcutEditor(shortcut: editing) { updated in
                    if let i = store.shortcuts.firstIndex(where: { $0.id == updated.id }) {
                        store.shortcuts[i] = updated
                    } else {
                        store.shortcuts.append(updated)
                    }
                }
            }
        }
    }

    private func launch(_ item: AppShortcut) {
        guard let url = URL(string: item.url.trimmingCharacters(in: .whitespacesAndNewlines)) else { return }
        UIApplication.shared.open(url)
    }

    private func move(_ item: AppShortcut, _ offset: Int) {
        guard let i = store.shortcuts.firstIndex(of: item),
              store.shortcuts.indices.contains(i + offset) else { return }
        store.shortcuts.swapAt(i, i + offset)
    }
}

struct ShortcutTile: View {
    let item: AppShortcut
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(.regularMaterial).frame(width: 68, height: 68)
                    if let data = item.iconData, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 17))
                    } else {
                        Image(systemName: item.symbol)
                            .font(.system(size: 29, weight: .medium)).foregroundStyle(.tint)
                    }
                }
                Text(item.name).font(.caption).lineLimit(1).foregroundStyle(.primary)
            }.frame(maxWidth: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

struct ShortcutEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var url: String
    @State private var symbol: String
    @State private var iconData: Data?
    @State private var photo: PhotosPickerItem?
    private let originalID: UUID?
    let onSave: (AppShortcut) -> Void

    init(shortcut: AppShortcut?, onSave: @escaping (AppShortcut) -> Void) {
        _name = State(initialValue: shortcut?.name ?? "")
        _url = State(initialValue: shortcut?.url ?? "")
        _symbol = State(initialValue: shortcut?.symbol ?? "app.fill")
        _iconData = State(initialValue: shortcut?.iconData)
        originalID = shortcut?.id
        self.onSave = onSave
    }

    private let symbols = ["app.fill", "globe", "safari", "message.fill", "envelope.fill",
        "phone.fill", "music.note", "camera.fill", "photo.fill", "map.fill", "calendar",
        "folder.fill", "gear", "gamecontroller.fill"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Shortcut") {
                    TextField("App name", text: $name)
                    TextField("URL scheme or link", text: $url)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                }
                Section("Icon") {
                    HStack {
                        if let data = iconData, let image = UIImage(data: data) {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            Image(systemName: symbol).font(.largeTitle).frame(width: 48, height: 48)
                        }
                        PhotosPicker(selection: $photo, matching: .images) {
                            Text("Choose image from Photos")
                        }
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5)) {
                        ForEach(symbols, id: \.self) { value in
                            Button {
                                symbol = value; iconData = nil
                            } label: {
                                Image(systemName: value).font(.title2)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(symbol == value && iconData == nil ? Color.accentColor.opacity(0.2) : .clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }.buttonStyle(.plain)
                        }
                    }
                }
                Section {
                    Text("Enter an app URL scheme (e.g. music://) or a website link. The target app must support that scheme.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(originalID == nil ? "New Shortcut" : "Edit Shortcut")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(AppShortcut(id: originalID ?? UUID(),
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            url: url.trimmingCharacters(in: .whitespacesAndNewlines),
                            symbol: symbol, iconData: iconData))
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty ||
                              url.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onChange(of: photo) { _, selected in
                Task { iconData = try? await selected?.loadTransferable(type: Data.self) }
            }
        }
    }
}

#Preview { ContentView() }
