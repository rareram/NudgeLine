# NudgeLine `.nudgepet` Format Specification (v1)

NudgeLine uses a single, sandbox-safe JSON bundle (`.nudgepet`) for custom mascots so users can import, fine-tune, and share pets with friends without touching raw PNG folders.

## Quick Overview (3 Steps)

1. Generate a `.nudgepet` file using your preferred AI assistant or script following the v1 JSON schema below.
2. Open **NudgeLine > Settings > Appearance > Add Custom Pet** and drop the `.nudgepet` file into the editor.
3. Fine-tune the pet name, treat emoji, speech sound, accessory position (with live Santa Hat preview), hide offsets, and FPS, then click **Save** (or **Export `.nudgepet`** to share).

---

## `.nudgepet` v1 JSON Schema

```json
{
  "schemaVersion": 1,
  "name": "My Puppy",
  "fps": 12,
  "leftHideOffset": -23.0,
  "rightHideOffset": 6.0,
  "accessories": {
    "enabled": true,
    "hat": { "x": -1.5, "y": 2.0 },
    "eyes": { "x": 0.0, "y": 0.0 },
    "paw": { "x": 0.0, "y": 0.0 },
    "itemOffsets": {
      "rubberDuck": { "x": 0.0, "y": 4.0 }
    }
  },
  "headTrack4x": [
    { "dx": 0.0, "dy": 0.0, "ccwDeg": 0.0 }
  ],
  "snackEmoji": "🦴",
  "sound": "Woof",
  "framesBase64": [
    "iVBORw0KGgoAAAANSUhEUgAA..."
  ]
}
```

### Field Reference

| Field | Required | Type | Range / Default | Description |
| --- | --- | --- | --- | --- |
| `schemaVersion` | Yes | `Int` | `1` | Must be `1`. |
| `name` | Yes | `String` | Max 40 chars | Display name in Settings. |
| `fps` | Yes | `Double` | `1.0 ~ 60.0` (recommended `8~16`) | Playback speed in frames per second. |
| `framesBase64` | Yes | `[String]` | `1 ~ 30` frames | Base64-encoded transparent PNGs (`160x232` @4x recommended). |
| `leftHideOffset` | No | `Double` | `-60.0 ~ 60.0` (default `-23.0`) | Horizontal hide offset for tail-peek motion. |
| `rightHideOffset` | No | `Double` | `-60.0 ~ 60.0` (default `6.0`) | Horizontal hide offset for head-peek motion. |
| `accessories` | No | `Object` | `{ enabled: true, hat, eyes, paw, itemOffsets }` | Optional 3-slot accessory sockets (`hat`, `eyes`, `paw` in `-40.0 ~ 40.0`), optional per-item fine offsets (`itemOffsets`, e.g. `rubberDuck`, `miniSnowman`), and global toggle (`enabled: false` disables accessories for this pet). |
| `headTrack4x` | No | `[{ dx, dy, ccwDeg }]` | Up to 30 entries | Optional per-frame head motion for synced seasonal accessories. |
| `snackEmoji` | No | `String` | Max 4 chars (default `🐾`) | Emoji shown for Reminders when Pet Treats marker style is active. |
| `sound` | No | `String` | Max 20 chars (default `""`) | Second-line pet sound inside speech bubbles. |

---

## Canvas & Asset Guidelines

- **Recommended Canvas Size**: `160 x 232 px` (@4x, rendered at `40 x 58 pt` on vertical bars and `35 x 50 pt` on the bottom bar).
- **Orientation**: Facing right, gripping the left bezel edge (`x = 0`). NudgeLine automatically mirrors the pet when placed on the right edge.
- **Grip Anchor**: Front paws anchored around `y = 26.7%` from the top (`~62 px` on a `232 px` canvas) so hide rotations pivot cleanly around the paws.
- **Transparent Background**: RGBA PNG with clean alpha edges.

---

## Security & Validation Limits

Every imported `.nudgepet` file passes a 5-stage local validation gate inside the macOS sandbox:

1. **File size limit**: Rejects files larger than `10 MB` before decoding.
2. **Pure JSON decoding**: No executable code, scripts, or archive extraction (eliminates Zip Slip / Zip Bomb risks).
3. **Frame count cap**: Accepts `1` to `30` frames only.
4. **PNG header & pixel re-encoding**: Verifies PNG magic bytes and maximum `1024 x 1024` resolution, then re-encodes each frame to strip hidden metadata or trailing payloads.
5. **Metadata sanitization**: Strips control characters and clamps all numeric ranges.
