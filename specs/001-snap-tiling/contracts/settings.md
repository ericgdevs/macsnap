# Contract: Settings

## Storage

- Local-only `UserDefaults`.
- Store only settings; do not store window titles or history.

## Keys

- `dragSnappingEnabled: Bool`
- `overlayPreviewEnabled: Bool`
- `snapSensitivity: Double`
- `maximizeRemovesFromGroup: Bool`
- `notifyOnRefusal: Bool`

## Defaults

- drag snapping: enabled
- overlay preview: enabled
- maximize removes from group: enabled
- notify on refusal: enabled
- snap sensitivity: conservative default (tuned during development)
