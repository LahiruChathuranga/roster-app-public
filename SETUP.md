# Shift Tracker — Setup

A SwiftUI, iOS-only app for recording shift work and keeping shift-related photos/documents. Everything is stored on-device (no accounts, no network).

Forked from the private "RosterApp" project (built for personal use) as the base for a public App Store release.

## What's included

A ready-to-open Xcode project (`ShiftTracker.xcodeproj`, generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `project.yml` — regenerate anytime with `xcodegen generate` after adding/removing files):

```
ShiftTracker.xcodeproj          open this in Xcode
project.yml                     XcodeGen spec (source of truth for project settings)
ShiftTracker/
  ShiftTrackerApp.swift          entry point
  Models/
    ShiftType.swift              AM / PM / FD / ND / SD / OFF — codes, labels, colors
    Attachment.swift             photo/document metadata
  Stores/
    DutyStore.swift              saves duty records to Documents/duty_records.json
    GalleryStore.swift           saves photos/docs to Documents/Attachments/
  Views/
    RootTabView.swift            3 tabs: Calendar, Summary, Gallery
    CalendarView.swift           month grid, tap a date to set its shift
    ShiftPickerSheet.swift       shift picker sheet
    SummaryView.swift            per-shift counts for the selected month
    GalleryView.swift            add/view photos & documents by date
    DocumentPicker.swift         wraps UIDocumentPickerViewController
```

## Opening it

1. Double-click `ShiftTracker.xcodeproj` (or open it from Xcode).
2. Select target **ShiftTracker** → **Signing & Capabilities** → set your Team (required to run on a physical iPhone; not needed for the simulator).
3. Minimum deployment target is already set to **iOS 16.0** (required for the photo picker used in Gallery).
4. Pick a simulator or device and press **Run** (▶).

No extra packages, no manual Info.plist changes needed — the photo picker (`PhotosPicker`) and document picker used here don't require photo-library access.

## Using it

- **Calendar tab** — tap any date, pick AM / PM / FD / ND / SD / OFF (or Clear). The month grid shows each day's code in its color.
- **Summary tab** — swipe months with the arrows; see a count per shift type plus total marked days.
- **Gallery tab** — pick a date, then "Add Photo" or "Add Document" to attach a roster printout, memo, etc. to that date. Everything is grouped by date below; swipe left on an item to delete it.

## Customizing shift codes later

Edit `Models/ShiftType.swift` — add/remove `case`s, change `label`, or change `color`. Everything else (calendar, picker, summary) updates automatically.

## Before public release

- [ ] Replace app icon with a distinct design (not shared with the private app)
- [ ] Write a privacy policy (required for App Store listing even for on-device-only apps)
- [ ] Decide on monetization (free, one-time purchase, subscription)
- [ ] Set `DEVELOPMENT_TEAM` in `project.yml` for your Apple Developer account
- [ ] Add App Store screenshots and metadata
