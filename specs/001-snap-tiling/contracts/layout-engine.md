# Contract: Layout Engine

**Goal**: Pure, deterministic mapping from state → frames.

## Inputs

- `displayVisibleFrame: CGRect`
- `groupWindowIds: [CGWindowID]` (ordered)
- `snapIntent: SnapIntent` (`left | right | topMaximize`)
- `settings: SettingsSnapshot` (only values that affect geometry, like margins)

## Output

- `result: LayoutResult`
  - `framesByWindowId: [CGWindowID: CGRect]`
  - `didChange: Bool` (false for strict no-op)

## Invariants

- Deterministic: same inputs produce identical output.
- For group size:
  - 1: frame is left or right region fill, or visible-frame fill for maximize.
  - 2: two equal columns (50/50).
  - 3: three equal columns.
  - 4: 2x2 grid.
- For >4: `didChange=false` and output MUST NOT request any window frame changes.

## Notes

- Window ordering is provided by `GroupManager` as an ordered list.
- Layout math MUST be integer/pixel-stable to avoid 1px gaps/overlaps.
