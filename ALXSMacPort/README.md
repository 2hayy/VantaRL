# macOS port scaffold

This directory is the macOS-side port workspace for an ALXS-style Rocket League cosmetic manager.

## Platform split

- Native macOS UI: SwiftUI.
- File/package engine: Rust library behind a narrow FFI boundary (to share the upstream UPK logic rather than reimplement it).
- Game installation access: local files only, with backups and reversible writes.

## Current blocker

The upstream app targets Windows Epic Rocket League. Its package editing engine and Windows-specific install/launch layer must be separated before this can be a working macOS port. GeForce NOW does not expose the remote Rocket League installation files to a Mac client, so local file modifications cannot affect a GFN session.

## Next implementation steps

1. Port platform paths, install detection, and safe backup/restore to macOS.
2. Build the Rust UPK engine for Apple Silicon and expose it to Swift.
3. Add item catalog and cosmetic swap UI only after the engine can read the user's own local game packages.
4. Test against a supported local installation; do not claim GFN support.