# vaelor_persist

Engine module providing versioned save slots and settings persistence.

## VaelorSave

```gdscript
var save := VaelorSave.new()
save.base_dir = "user://saves"   # default
save.slot_count = 4              # default
save.checksum_enabled = true     # default

var err: int = save.save_slot(0, {"money": 120, "day": 3})
if err != OK:
    push_error("save failed: %d" % err)

var data := save.load_slot(0)    # {} on failure
if data.is_empty():
    print("could not load: %d" % save.get_last_error())

print(save.has_slot(0))          # true
print(save.list_slots())         # [0]
print(save.slot_path(0))         # user://saves/slot_00.vsave
save.delete_slot(0)
```

### Format

Each slot is a small text file:

```
VAELOR1
<sha256 of the JSON body, or ->
{"day": 3, "money": 120}
```

Writes go to `slot_XX.vsave.tmp` and are renamed into place, so a crash or full
disk cannot leave a half-written save. A checksum mismatch on load returns an
empty dictionary and sets `last_error` to `ERR_FILE_CORRUPT`.

`last_error` values are standard Godot `Error` codes (`OK`, `ERR_FILE_NOT_FOUND`,
`ERR_FILE_CORRUPT`, `ERR_PARSE_ERROR`, `ERR_INVALID_PARAMETER`, ...).

## VaelorSettings

```gdscript
var settings := VaelorSettings.new()
settings.set_value("audio", "master", 0.8)
settings.set_value("video", "fullscreen", true)
settings.save()

var master := float(settings.get_value("audio", "master", 1.0))
print(settings.get_sections())   # ["audio", "video"]
```

Backed by `ConfigFile`, so it is human-readable and safe to edit by hand.

## Notes

- Both classes work in the editor and in exports.
- The module is part of the engine build; no addon installation is needed.
- Save data is not encrypted. For tamper resistance use `FileAccessEncrypted`
  with a key you derive yourself, or keep checksums enabled to detect edits.
