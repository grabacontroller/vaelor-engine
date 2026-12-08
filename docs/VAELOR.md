# Vaelor engine features

Vaelor is Godot 4.8 with a small, merge-friendly feature layer. Everything here
lives in `modules/`, `addons/`, or `templates/` — the core engine is untouched
apart from branding and build output names.

## 1. `vaelor_persist` module

Versioned save slots with SHA-256 checksums and atomic writes, plus a settings
store. Built into the engine; available as `VaelorSave` and `VaelorSettings`.

```gdscript
var save := VaelorSave.new()
save.save_slot(0, {"day": 3, "money": 120})
var data := save.load_slot(0)
```

See `modules/vaelor_persist/README.md`.

## 2. Project templates

`templates/racer`, `templates/citybuilder`, `templates/actionrpg`,
`templates/platformer`, and `templates/fps` are runnable starters. Create one with:

```powershell
powershell -File tools/new_vaelor_project.ps1 -Path C:\Projects\MyGame -Template racer
```

## 3. Performance overlay

`addons/vaelor_debug` adds an F3 overlay showing FPS, frame time, draw calls,
primitives, memory, and node count. Enable it per project in Project Settings →
Plugins.

## 4. CI export

`.github/actions/vaelor-export/action.yml` is a composite action that runs a
headless export. See `docs/ci-example.yml` for a workflow skeleton.

## 5. Release builds

```powershell
powershell -File tools/build_release.ps1              # optimized editor
powershell -File tools/build_release.ps1 -Templates   # + export templates
```

Passes `production=yes lto=thin d3d12=no` to SCons. Add `d3d12` support by
installing the SDK first (`python misc/scripts/install_d3d12_sdk_windows.py`).
