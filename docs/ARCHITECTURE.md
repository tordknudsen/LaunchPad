# LaunchPad architecture

## Main components

- `App/LaunchPadApp.swift`: SwiftUI app entry and root view.
- `Models/AppEntry.swift`: shortcut model (id, display name, URL scheme/link, icon reference, ordering).
- `Views/HomeView.swift`: main launcher grid.
- `Views/AppGridView.swift`: grid layout and shortcut interactions.
- `Views/AppEditorView.swift`: add/edit shortcut form.
- `Views/SettingsView.swift`: app preferences.
- `ViewModels/AppLibraryViewModel.swift`: shortcut collection state and actions.
- `Services/AppStorageService.swift`: local persistence.

## UX goals

Keep adding/removing shortcuts simple, make icon selection straightforward, and support drag reordering. Persist shortcut configuration on-device.

## iOS constraints

LaunchPad cannot browse all installed apps or obtain arbitrary installed app icons due to iOS sandbox restrictions. Users add shortcuts manually and provide an app URL scheme/universal link and an icon image.
