# EXIFUK project instructions

`package.blood` + `.blood` files implementing **EXIFUK**, a native Blood desktop
inspector for Fujifilm X-series JPEGs.

## Commands

- `blood check` — type/ownership/service check.
- `blood test` — run all tests in run-once mode.
- `blood lint` — keep at 0 findings.
- `blood build` — produces `./exifuk` from `exifuk.main`.

## Language and style

- All code, identifiers, comments, UI strings, docs and tests are **US English**.
- Blood `v0.0.28`: `let` is mutable (never `let mut`), `priv` for hidden helpers,
  no `+` on `str` (use interpolation or `push`), no `if let` (use `is .Some(x)`),
  no block comments.
- Prefer small pure functions and typed data. Keep every `needs { ... }` boundary to
  the minimum: parsing and UI messages stay pure; filesystem, image decode and
  texture upload live in `loader.blood` and `ui/app.blood:run_gui`.
- Before adding a helper, check `blood pkg search` / `std` signatures with
  `blood show --docs` or `blood map --sig`; do not duplicate existing `std` helpers.
- Never add a new dependency without justification; the current deps are `image`,
  `ui`, `ui.app` and `ui.tokens`.

## Architecture rules

- `exif/model.blood` currently edits standard EXIF only. The **Fujifilm MakerNote
  is read-only**; preserve its bytes and offsets untouched. Keep `tiff_set_raw`
  append-only (inline for <= 4 bytes, appended otherwise) so untouched tags and
  MakerNotes never move.
- Histogram math lives in `histogram.blood`; canvas painting lives only in
  `ui/histogram_view.blood`.
- Saving must stay lossless: rebuild only the JPEG `APP1` EXIF segment via
  `jpeg_replace_exif`; never re-encode the image.
- Save Copy writes `<stem>_edited<ext>`; Overwrite Original uses atomic write.
- Every behavior change needs a test; parser/writer changes need a synthetic
  round-trip test. UI tests run headless (`ui.FakeShell` / `ui.Scene.step_with`).
- Linux live window rendering requires wgpu-native v29 in `/usr/local`; do not
  weaken the build or edit cached Blood packages to work around it.

## Files

- `main.blood` — CLI argument and service wiring.
- `loader.blood` — `load_image_file`, `load_file_safe`, `perform_save`,
  `start_pick_jpeg_file`/`finish_picker` (async GTK chooser via `zenity`).
- `exif/{jpeg,tiff,fuji,model}.blood` — parsing, patching, decoding, formatting.
- `ui/{theme,histogram_view,brand,metadata_view,rating,runtime,app}.blood` — palette, canvas, embedded logo, metadata list, rating bar/store, window loop, state/draw/messages.
- `assets/` — app icon SVG/PNGs and desktop entry files.
- `tests/fixtures/fuji_sample.jpg` — synthetic fixture used by the loader test.
