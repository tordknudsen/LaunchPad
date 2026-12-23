# LaunchPad

A customizable iOS app launcher built with SwiftUI.

## Setup

Clone this repository into `~/Documents/LaunchPad`, then create the iOS App project in Xcode inside this folder.

## Planned features

- Customizable app shortcut grid
- Add and remove shortcuts easily
- Import custom icons from Photos or Files
- Reorder shortcuts
- Persist the launcher layout locally
- Open apps using configured URL schemes or universal links

## Project structure

The native Xcode project will be created after cloning. Organize its Swift files into these groups/folders:

- `App/` — app entry point
- `Models/` — shortcut data models
- `Views/` — screens and reusable UI
- `ViewModels/` — UI state and app library logic
- `Services/` — persistence and shortcut handling
- `Utilities/` — shared helpers
- `Assets.xcassets/` — app and interface assets

Note: iOS does not allow apps to freely enumerate every installed app or retrieve all installed app icons. LaunchPad will use shortcuts configured by the user.
