<div align="center">

<h1 align="center">EXIFUK</h1>

<br>
<br>
<img src="assets/icon-256.png" alt="EXIFUK logo" width="128" height="128">

<br><br>

<p align="center"><b>v1.1.0</b> · Written in <a href="https://github.com/anomalyco/blood">Blood</a> (<code>v0.0.28</code>).</p>
<br>
<img src="docs/blood-logo.svg" alt="Blood" width="110">

<br><br>

</div>

EXIFUK is a fast, native desktop inspector for **Fujifilm X-series JPEGs and
RAF raws**. See the photo, its RGB / luminance histogram and the full film recipe
at a glance, tweak standard EXIF fields inline on JPEGs, rate or annotate your
picks — and save without ever recompressing a single pixel: each save rewrites
only the EXIF segment and keeps the original image stream byte-for-byte
identical. RAF files open through their embedded high-resolution JPEG preview in
read-only EXIF mode (**Linux only for now** — the macOS and Windows builds do not
include RAF support yet).

<br>

![EXIFUK desktop window with a Fujifilm X-Pro3 JPEG](docs/screenshot.jpg)

<br>

## Features

- **60/40 dark desktop layout** built with the native Blood `ui` package.
  - Left pane (3/5): aspect-fit image preview, one-line exposure summary
    (camera, lens, focal length / 35 mm eq., aperture, shutter, ISO, film
    simulation) and a technical caption (filename, dimensions, megapixels, size).
  - Right pane (2/5): histogram, EXIF tabs, metadata sections and save actions.
- **Basic / Complete EXIF tabs**:
  - **Basic**: essential shooting fields (`Date Taken`, `Camera Make/Model`, lens,
    shutter, aperture, ISO, focal lengths, bias, artist, copyright).
  - **Complete**: every field in the catalog; tags present in the file are editable,
    missing tags are listed with `—` (read-only).
  - Inline editing with **Enter** (or `+`) to apply and **Esc** (or `x`) to cancel;
    clicking the label or value opens editing directly.
- **Extended EXIF coverage**: shutter, aperture, exposure program/mode, bias, ISO,
  metering, flash, focal length and 35 mm equivalent, max aperture, colour space,
  orientation, scene type, date/time taken/digitized/modified, timezone offset,
  artist, copyright, description, user comment, body and lens serials, EXIF width /
  height, and **GPS** (latitude, longitude, altitude) when present.
- **Fujifilm X MakerNote decoder** (`FUJIFILM` IFD):
  - **FUJIFILM X RECIPE**: Film Simulation, Dynamic Range / DR Setting / Auto DR /
    DR Priority, Grain Effect / Size, Color Chrome Effect / FX Blue, Highlight /
    Shadow Tone (including half-steps), White Balance + WB Shift, Sharpness,
    Saturation, Contrast, High ISO NR, Clarity. **Copy Recipe** copies only these
    recipe fields.
  - **FUJIFILM CAMERA**: Focus Mode, AF Mode, Focus Pixel, Image Stabilization,
    Shutter Type, Lens Modulation Optimizer, Shutter Count, Image Generation, Auto
    Bracketing, Flicker Reduction, Faces Detected, Quality, Serial Number.
- **RGB + luminance histogram** computed from the decoded RGBA8 pixels with 256
  bins, max-bucket normalized and black/white clipping counts; higher resolution
  than a 48-sample curve by using all 256 bins.
- **EXIF orientation applied on load**: rotated shots display upright while the
  original JPEG bytes stay untouched.
- **Fujifilm RAF reading (new in 1.2.0, Linux only for now)**: `.RAF` containers are parsed
  natively to extract the embedded JPEG preview; preview, histogram, standard
  EXIF, Fujifilm X Recipe, Fujifilm Camera, GPS, ratings and notes all work. EXIF
  fields are read-only and save actions are disabled for RAF files, so the
  original raw is never modified. macOS and Windows builds do not support RAF
  yet.
- **Rating bar below the photo**: `DEL` marks a photo to delete (blood red) and
  five blood-drop buttons rate it 1–5 with a light-yellow → royal-purple gradient.
  Hovering shows the hint (`Mark to delete`, `Above average, needs editing`,
  `Good, needs improvements`, `Great shot!`, `Awesome shot!!`, `Masterpiece`).
  Marks and the **Photographer's note** box (click to edit, Enter to save) persist
  in `~/.local/share/exifuk/ratings.json` without touching the image file.
- **Lossless save actions:**
  - **Save Copy** writes `<stem>_edited<ext>` next to the original.
  - **Overwrite Original** atomically replaces the original after a two-click
    confirmation (`Confirm Overwrite?`).
  - Both are enabled only when there are unsaved edits and always replace only the
    EXIF `APP1` payload.
- **Fast navigation**: open with `exifuk <path>`, the yellow **Open** button (native
  GTK chooser via `zenity`), **Ctrl+V** with a copied image path/`file://` URI, or
  **Open With → EXIFUK** in Flea (`assets/install-desktop-entry.sh`). Browse sibling
  JPEGs and RAFs with **← / →** or the `<` `>` buttons.
- **Keyboard shortcuts**: `Ctrl+O` open, `Ctrl+S` Save Copy, `Ctrl+V` paste path,
  `←`/`→` previous/next photo, `1`–`5` rate, `0` clear mark, `Enter`/`Esc` apply /
  cancel inline edits. Editing fields suspend the single-key shortcuts.
- **Iris + blood-drop app icon** (`assets/`): amber lens aperture dripping a small
  blood drop, shown as the in-app logo thumbnail and available as PNG/SVG app icons
  plus desktop entry/install script.

## Version 1.2.0

- Package version: `1.2.0` (`package.blood`).
- Built with Blood `0.0.28` and the official `image`, `ui`, `ui.app` and `ui.tokens`
  packages (all `.Blood` dependencies declared in `package.blood`).

## Download & platforms

Download the latest binaries from the
[GitHub Releases](https://github.com/ruriak/exifuk/releases) page:

- **Linux x86-64** (Wayland/X11, `wgpu-native`): `exifuk-linux-x86_64.tar.gz` —
  primary target, tested locally.
- **macOS arm64**: `exifuk-macos-arm64.zip` (`EXIFUK.app`, native AppKit + Metal
  backend from the Blood `ui` package). **Built by GitHub Actions but not yet
  tested by a human on a Mac** — please report issues.
- **Windows x86-64**: `exifuk-windows-x86_64.zip` (`exifuk.exe`, native Direct3D 12
  / Win32 backend, experimental in Blood `0.0.28`). **Built by GitHub Actions but
  not yet tested by a human on Windows** — please report issues.

The file picker uses the native dialog per OS (`zenity` on Linux, `osascript` on
macOS, PowerShell `OpenFileDialog` on Windows). The rating/notes store lives in
`~/.local/share/exifuk/` on Linux, `~/Library/Application Support/EXIFUK/` on
macOS and `%LOCALAPPDATA%\EXIFUK\` on Windows. Pushing a `v*` tag runs
`.github/workflows/release.yml`, which builds and attaches Linux, macOS and
Windows artifacts to the GitHub Release.

## Requirements

- Blood `0.0.28` with the `image`, `ui`, `ui.app` and `ui.tokens` packages (all
  `.Blood` dependencies are declared in `package.blood`).
- `zenity` on `PATH` for the **Open** file chooser on Linux (already installed on
  Omarchy); the dialog offers a Fujifilm (JPEG/RAF) filter plus an All files filter and starts in
  the current photo's folder, `~/Pictures`, or `$HOME`. Without `zenity` only the
  **Open** button fails; path, `Ctrl+V` and Open With still work.
- Linux x86-64 for the desktop window (macOS/other hosts follow the `ui` package
  requirements).
- On Linux, opening a live window needs **wgpu-native v29** headers and library in
  a system path that the `ui` package searches:
  - headers: `/usr/local/include/webgpu/{webgpu.h,wgpu.h}`
  - library: `/usr/local/lib/libwgpu_native.so`
  - runtime libraries already on Arch/Omarchy: Wayland/X11, xkbcommon, fontconfig,
    freetype, harfbuzz, libpng, glib, expat, zlib, etc.
- Installed size: binary ~2.7 MB + `libwgpu_native.so` ~8.9 MB + icons/desktop
  files ~0.2 MB → **~12 MB total**.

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

Optional desktop integration (launcher, taskbar icon and **Open With** handler for
`image/jpeg` and `image/x-fuji-raf` in Flea and other file managers):

```sh
./assets/install-desktop-entry.sh
```

`tests/fixtures/fuji_sample.jpg` is a small synthetic 64x48 Fujifilm X-T5 JPEG with
standard EXIF and a Fujifilm MakerNote, generated for the test suite.

## Using the inspector

1. Launch with a path (`./exifuk photo.jpg` or `./exifuk capture.RAF`), click
   **Open** to browse with the native GTK chooser, press **Ctrl+V** to open an
   image path copied from the file manager, or right-click a JPEG/RAF in Flea and
   choose **Open With → EXIFUK**.
2. The left pane shows the image, exposure summary, technical caption, the
   **DEL / 1–5 blood-drop rating bar** and the **Photographer's note** box.
3. The right pane shows the **HISTOGRAM** (switch between **RGB** overlays and
   **Luma**) and the metadata list:
   - **STANDARD EXIF**: choose **Basic** or **Complete**. Click the field
     label/value text or `Edit` to edit; press **Enter** (or `+`) to apply, **Esc**
     (or `x`) to cancel. Editing accepts the shown value or a forgiving form:
     - text fields: plain text;
     - ISO / EXIF width / height / 35 mm equivalent: integer;
     - shutter speed: fraction or seconds (`1/250`, `1/250 s`, `0.004`);
     - aperture: `f/2.8` or `2.8`;
     - focal length: `35 mm` or `35`;
     - exposure bias: `-0.3 EV` or `-0.3`;
     - enum fields: number or label (`Aperture Priority`, `Multi-Segment`,
       `sRGB`, `No Flash`, `Manual`, `Auto`, ...);
     - orientation: number `1`–`8` or label (`Horizontal (normal)`, `Rotate 90 CW`, ...).
   - **FUJIFILM X RECIPE**: decoded read-only recipe fields with **Copy Recipe**.
   - **FUJIFILM CAMERA**: read-only device metadata from the MakerNote.
   - **GPS**: read-only latitude, longitude and altitude; the section always appears
     in **Complete** (showing `No GPS location data in this file.` when absent) and
     in **Basic** only when valid coordinates exist.
4. Press **Save Copy** for a non-destructive `_edited` copy, or **Overwrite
   Original** (two clicks to confirm) to replace the source atomically. The status
   line reports the result.

## Project layout

```text
exifuk/
├── package.blood            # Package manifest (v1.2.0) and .Blood dependencies
├── main.blood               # Entry point: CLI path argument + window loop
├── loader.blood             # Filesystem, image decode + orientation, histogram,
│                            #   save boundary, async file picker, clipboard paths
├── histogram.blood          # 256-bin RGB + luminance histogram
├── exif/
│   ├── jpeg.blood           # JPEG segment scanning and APP1 replacement
│   ├── raf.blood            # Fujifilm RAF header + embedded JPEG extraction
│   ├── tiff.blood           # TIFF endian reader, IFD walker, in-place patcher
│   ├── fuji.blood           # Read-only Fujifilm MakerNote decoder
│   ├── model.blood          # EXIF/GPS field catalog, formatting, parsing, save bytes
│   └── exif_tests.blood     # Synthetic Fuji JPEG round-trip + GPS/MakerNote tests
├── ui/
│   ├── theme.blood          # Dark palette helpers
│   ├── histogram_view.blood # Canvas RGB / Luma curve painter (256 bins bucketed)
│   ├── brand.blood          # Embedded iris + blood-drop logo thumbnail
│   ├── metadata_view.blood  # Basic/Complete tabs, recipe/camera/GPS sections
│   ├── rating.blood         # Blood-drop rating bar, notes and JSON library store
│   ├── runtime.blood        # Window loop: picker polling, load/upload/save/clipboard
│   ├── app.blood            # AppState, Msg, draw, on_msg, shortcuts
│   └── app_tests.blood      # Headless draw / input / state tests
├── assets/                  # App icons, .desktop entry, install-desktop-entry.sh
├── docs/                    # GitHub Pages landing page + screenshot + icon
└── tests/fixtures/
    └── fuji_sample.jpg      # Synthetic Fujifilm fixture (64x48)
```

All source, comments, identifiers, UI text, tests and documentation are in
**US English**.

## Tests

`blood test` runs **53 tests** covering:

- JPEG `APP1` discovery and byte-exact replacement;
- Fujifilm RAF header validation, embedded JPEG extraction and malformed-container
  rejection; RAF loading through the loader and read-only UI behavior;
- parsing a synthetic Fujifilm JPEG (standard EXIF, GPS IFD, MakerNote recipe and
  camera tags, half-step tone curves, Auto DR, Focus Pixel, Image Stabilization);
- patching ASCII/numeric/enum fields and surviving a save/reload round-trip;
- rejecting malformed TIFF headers and zero-denominator GPS placeholders;
- histogram binning, normalization and clipping counters;
- EXIF orientation transforms, sibling navigation and clipboard path parsing;
- headless `ui` drawing of the inspector, Basic/Complete tabs, missing fields,
  dividers, dirty badge, rating bar, photographer note, GPS section and logo;
- scene input routing (`Open` button, text-click editing, Enter/Esc, rating/notes);
- end-to-end load, field edit, `Save Copy`, reload and Fujifilm recipe verification
  against `tests/fixtures/fuji_sample.jpg`.

## Known limitations

- **Standard EXIF fields only are editable, and only for JPEGs.** Fujifilm RAF
  support is currently Linux only; RAF files open in read-only EXIF mode (preview, histogram, metadata, ratings and
  notes work; Save Copy/Overwrite and inline editing are disabled). The Fujifilm
  MakerNote, GPS section and the rating/notes store are read-only w.r.t. the
  JPEG; MakerNote bytes are preserved untouched when standard fields are saved.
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
  Use **Ctrl+V** with the copied image path (or `Open`) until `pkg/ui` exposes it.
- Blood is pre-alpha; syntax and package APIs track `v0.0.28`.
