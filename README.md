# Fast Notes
Fast Notes is a cross-platform note-taking app for iOS and macOS, engineered for a fast, frictionless, and friendly experience.

## Vision
The goal is to create an indispensable learning companion that feels powerful but playful, transforming static notes into an integrated study environment. The core of the experience is built on near real-time, seamless synchronization between a user's Apple devices .


## Current Features (MVP)
This initial version focuses on the core functionality required for a robust note-taking and syncing experience.

- iCloud Sync: Notes, including drawings and text, are automatically synced across a user's devices using a private CloudKit container.

- PencilKit Drawing on iOS: A full-featured, low-latency drawing canvas is available on iOS, allowing for natural handwriting and drawing with an Apple Pencil or finger.

- Drawing Sync and View on macOS: Drawings created on an iPhone or iPad appear almost instantly on the Mac version. The Mac app provides a high-fidelity, read-only view of the canvas to ensure a consistent experience.

- Efficient Data Model: To ensure fast and lightweight syncs, drawings are broken down into their individual strokes. This means only small changes are sent over the network, rather than the entire drawing, which is crucial for performance.

- Push Notifications: The app is configured to handle push notifications on both iOS and macOS, which is essential for CloudKit's real-time sync updates.

- Basic Note Management: Users can create, view, and delete notes in a simple list view.

## Tech Stack
- UI Framework: SwiftUI

- Application Logic: Swift

- Local Persistence: Core Data

- Cloud Sync Engine: NSPersistentCloudKitContainer

- Drawing: PencilKit
