# EXIFUK

A small, native desktop inspector for **Fujifilm X-series JPEGs**, written in
[Blood](https://github.com/anomalyco/blood) (`v0.0.28`).

EXIFUK shows the photo on the left 3/5 of the window and a dark inspector strip on
the right 2/5 with a live RGB / luminance histogram and the camera metadata. Standard
EXIF fields can be edited inline by clicking the field text (label or value) or the
small pencil button next to it; the Fujifilm X recipe decoded from the MakerNote is
shown read-only. Saving rewrites
only the JPEG `APP1` (EXIF) segment, so the compressed image stream is never
re-encoded and stays bit-for-bit identical.

![EXIFUK desktop window with a Fujifilm X-Pro3 JPEG](docs/screenshot.jpg)

## Features

- **60/40 dark desktop layout** built with the native Blood `ui` package.
  - Left pane (3/5): aspect-fit image preview, one-line exposure summary
    (camera, lens, focal length, aperture, shutter, ISO, film simulation) and a
    technical caption with filename, dimensions, megapixels and file size.
  - Right pane (2/5): histogram, editable standard EXIF, read-only Fujifilm X recipe,
    and save actions.
- **Iris + blood-drop app icon** (`assets/`): amber lens aperture dripping a small
  blood drop, shown as the in-app logo thumbnail and available as PNG/SVG app icons.
  Run `assets/install-desktop-entry.sh` to add the desktop entry and taskbar icon
  and register **EXIFUK** under **Open With** for `image/jpeg` files in file
  managers such as Flea.
- **Pure-Blood JPEG + TIFF/EXIF engine** (`exif/`):
  - Locates the EXIF `APP1` segment in a JPEG.
  - Reads little- and big-endian TIFF headers, IFD0 and ExifIFD.
  - Edits existing standard tags in place: values of four bytes or less stay inline;
    longer values are appended to the TIFF block. IFD entries, untouched tags and
    MakerNotes keep their original offsets.
  - Supports ASCII, `SHORT`, `LONG`, unsigned/signed rationals and the enum-style
    fields (exposure program, metering, flash, color space).
- **Read-only Fujifilm X MakerNote decoder** (`FUJIFILM` IFD): Film Simulation,
  Dynamic Range, DR setting, Grain Effect / Size, Color Chrome Effect / FX Blue,
  Highlight / Shadow Tone, White Balance, Sharpness, Saturation, Contrast, Focus
  Mode, AF Mode, Shutter Type, Lens Modulation Optimizer and Quality.
- **RGB + luminance histogram** computed from the decoded RGBA8 pixels with 256
  bins, max-bucket normalized and black/white clipping counts.
- **Inline editing:** click the pencil (`✎`) next to a standard field, edit the
  value in the text field, then apply (`+`) or cancel (`x`). Edited fields are
  highlighted; invalid input reports an error in the status line.
- **Lossless save actions:**
  - **Save Copy** writes `<stem>_edited<ext>` next to the original.
  - **Overwrite Original** atomically replaces the original path.
  - Both are enabled only when there are unsaved edits and always replace only the
    EXIF `APP1` payload.
- **Open a file** with `exifuk <path>` from the command line, click the yellow
  **Open** button to browse folders and JPEGs with the native GTK file chooser
  (`zenity`), or press **Ctrl+V** in the window to open a JPEG path copied from
  the file manager (plain path or `file://` URI). The top-bar path field shows the current file; edit it and press
  Enter to load a typed path directly.

## Requirements

- Blood `0.0.28` with the `image`, `ui`, `ui.app` and `ui.tokens` packages (all
  `.Blood` dependencies are declared in `package.blood`).
- `zenity` on `PATH` for the **Open** file chooser on Linux (already installed on
  Omarchy); the dialog offers a JPEG filter plus an All files filter and starts in
  the current photo's folder, `~/Pictures`, or `$HOME`.
- Linux x86-64 for the desktop window (macOS/other hosts follow the `ui` package
  requirements).
- On Linux, opening a live window needs **wgpu-native v29** headers and library in
  a system path that the `ui` package searches:
  - headers: `/usr/local/include/webgpu/{webgpu.h,wgpu.h}`
  - library: `/usr/local/lib/libwgpu_native.so`

  Because `ui` is consumed as an external `.Blood` package, Blood's FFI confinement
  rejects includes outside the package/system roots, so pointing `BLOOD_CC` at a
  `~/.local` wgpu-native prefix is not sufficient for external projects. Install the
  official `wgpu-linux-x86_64-release.zip` from
  <https://github.com/gfx-rs/wgpu-native/releases> into `/usr/local` (root
  required) for live rendering. Without the renderer, `blood build` still succeeds
  with the headless stub and `./exifuk` exits with code `2` after printing the
  renderer hint; all unit and headless UI tests still run.

## Build, test and run

```sh
blood check
blood test
blood lint
blood build
./exifuk tests/fixtures/fuji_sample.jpg
```

`tests/fixtures/fuji_sample.jpg` is a small synthetic 64x48 Fujifilm X-T5 JPEG with
standard EXIF plus a Fujifilm MakerNote, generated for the test suite.

## Using the inspector

1. Launch with a path (`./exifuk photo.jpg`) or click **Open** to browse to a JPEG
   in the file chooser. You can also type a path into the top bar and press Enter.
2. The left pane shows the image; the right strip shows the **HISTOGRAM** (switch
   between **RGB** overlays and **Luma**) and the metadata list.
3. Expand the scrollable list:
   - **STANDARD EXIF**: switch between the **Basic** tab (essential shooting fields)
     and the **Complete** tab (every known tag, missing ones shown as `—`, read-only).
     Click the field label/value text or its pencil button to edit;
     press **Enter** (or the `+` button) to apply the change, or `x` to cancel.
     Editing accepts the shown value or a forgiving form:
     - text fields: plain text;
     - ISO / EXIF width / height: integer;
     - shutter speed: fraction or seconds (`1/250`, `1/250 s`, `0.004`);
     - aperture: `f/2.8` or `2.8`;
     - focal length: `35 mm` or `35`;
     - exposure bias: `-0.3 EV` or `-0.3`;
     - enum fields: number or label (`Aperture Priority`, `Multi-Segment`,
       `sRGB`, `No Flash`, ...).
   - **FUJIFILM X RECIPE**: decoded read-only recipe fields (film simulation,
     tone, grain, color chrome, WB, clarity, etc.); **Copy Recipe** copies only
     these recipe fields.
   - **FUJIFILM CAMERA**: read-only device metadata from the MakerNote (focus
     mode, focus pixel, image stabilization, shutter type, shutter count,
     quality, serial number, etc.).
   - **GPS**: read-only latitude, longitude and altitude section when the JPEG
     carries a GPS IFD.
   - **Rating bar** under the photo: `DEL` marks the photo to delete (blood red) and
     five blood-drop buttons rate it 1–5 with a light-yellow → royal-purple
     gradient; hover shows the hint (`Mark to delete`, `Above average, needs
     editing`, `Good, needs improvements`, `Great shot!`, `Awesome shot!!`,
     `Masterpiece`). Marks are saved in `~/.local/share/exifuk/ratings.json`
     without touching the JPEG; keys `1`–`5` rate and `0` clears.
   - **Photographer's note** box below the rating bar: click to edit, Enter to
     save (Esc to cancel); saved in the same local JSON store without touching
     the JPEG.
4. Press **Save Copy** for a non-destructive `_edited` copy, or **Overwrite
   Original** to replace the source atomically. The status line reports the result.

## Project layout

```text
exifuk/
├── package.blood            # Package manifest and .Blood dependencies
├── main.blood               # Entry point: CLI path argument + window loop
├── loader.blood             # Filesystem, image decode, histogram, save boundary
├── histogram.blood          # 256-bin RGB + luminance histogram
├── exif/
│   ├── jpeg.blood           # JPEG segment scanning and APP1 replacement
│   ├── tiff.blood           # TIFF endian reader, IFD walker, in-place patcher
│   ├── fuji.blood           # Read-only Fujifilm MakerNote decoder
│   ├── model.blood          # EXIF field catalog, formatting, parsing, save bytes
│   └── exif_tests.blood     # Synthetic Fuji JPEG round-trip tests
├── ui/
│   ├── theme.blood          # Dark palette helpers
│   ├── histogram_view.blood # Canvas RGB / Luma curve painter
│   ├── app.blood            # AppState, Msg, draw, on_msg, low-level window loop
│   └── app_tests.blood      # Headless draw / input tests
└── tests/fixtures/
    └── fuji_sample.jpg      # Synthetic Fujifilm fixture (64x48)
```

All source, comments, identifiers, UI text, tests and documentation are in
**US English**.

## Tests

`blood test` runs 11 tests covering:

- JPEG `APP1` discovery and byte-exact replacement;
- parsing a synthetic Fujifilm JPEG (standard EXIF + MakerNote recipe);
- patching ASCII and numeric fields and surviving a save/reload round-trip;
- histogram binning, normalization and clipping counters;
- headless `ui` drawing of the populated inspector in edit mode;
- scene input routing (`Open` button) and message handling;
- end-to-end load, field edit, `Save Copy`, reload and Fujifilm recipe verification
  against `tests/fixtures/fuji_sample.jpg`.

## Known limitations

- **Standard EXIF fields only are editable.** The Fujifilm MakerNote is decoded
  read-only; its bytes are preserved untouched when standard fields are saved.
- Tags not already present in the file are not added, and no tag is deleted.
- Editing replaces the existing tag's value and keeps its type (rationals are
  normalized/reduced). Unusual numeric inputs are rejected with a status message.
- The accepted JPEG EXIF payload must fit the 16-bit APP1 length (65,535 bytes);
  appending many large values eventually fails with a clear error.
- Image decoding uses the `image` package defaults (32 million pixels, 4096 chunks).
- The file chooser is provided by `zenity` (the `ui` package has no Linux file-dialog
  bindings); it is spawned asynchronously and polled, so the EXIFUK window stays
  responsive while the dialog is open, even on slow or large folders.
- Native Drag & Drop from the file manager is not available yet: the Blood `ui`
  Wayland backend has an empty drop handler and no file-drop event in its ABI.
  Use **Ctrl+V** with the copied JPEG path (or `Open`) until `pkg/ui` exposes it.
- Blood is pre-alpha; syntax and package APIs track `v0.0.28`.
