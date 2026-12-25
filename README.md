# Cozycore

A local-first Flutter Android app shaped like a cosy personal room.

## Current working foundation
- Five-section navigation: Aesthetics, Loveberry Room, Tinycrafts, Moonstars and Windowo.
- SQLite-backed notes and tasks; create, edit, search, pin, archive and delete notes; mark tasks complete.
- Document import copies the selected file into app-private storage.
- Tinycrafts builds a simple review session from sentences in the user's own notes. It does not use remote AI or invent source text.
- Photo import copies the selected image into app-private storage; captions persist locally.
- Theme, appearance and density preferences persist locally.
- Custom Cozycore vector icon source and GitHub Actions APK workflow.

## Build
The workflow generates the Android platform scaffold, creates a launcher PNG from the SVG icon, resolves Flutter packages, runs analysis and tests, then builds a release APK.

Download the `cozycore-android-apk` artifact from the successful Actions run.

## Privacy
No backend, cloud database, analytics or remote storage is configured. Notes and metadata use SQLite; imported files are kept in app-private storage. Uninstalling the app or losing device data can remove locally stored content. Export/backup is not implemented yet.

## Development status
This is the first functional foundation, not the completed full product specification. The in-app reader and annotations, scheduled reminders, biometric/PIN lock, rich-text editor, full quiz types and scoring, album/timeline tools, backup/restore, sound/haptics and full compact/balanced/special layout adaptations still need implementation and device testing.
