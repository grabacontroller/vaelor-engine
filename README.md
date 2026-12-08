# Vaelor Engine

**Vaelor Engine** is a fork of [Godot Engine](https://godotengine.org), the free and
open-source game engine. It keeps Godot's MIT licence, project format, and GDScript
tooling, and rebrands the editor and export templates under the Vaelor name.

- Version: 4.8 (upstream `master` at the time of forking)
- Language: C++ / GDScript
- Licence: MIT (see [`LICENSE.txt`](LICENSE.txt))

## What's changed from upstream

- Editor, Project Manager, and window titles now read "Vaelor Engine".
- New Vaelor icon, boot splash, and title-bar logo.
- Everything else — engine code, modules, GDScript, project format — is unmodified
  Godot 4.8.

## Building

Vaelor Engine is built exactly like Godot. On Windows, with Visual Studio 2022
(C++ workload), Python 3.10+, and SCons 4.4+:

```
scons platform=windows dev_build=yes
```

The binary is written to `bin\`. See the
[official build documentation](https://docs.godotengine.org/en/latest/engine_details/development/compiling/index.html)
for other platforms and options.

## Licence and attribution

Vaelor Engine is a modified distribution of Godot Engine.

```
Copyright (c) 2014-present Godot Engine contributors (see AUTHORS.md).
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
```

Godot Engine is distributed under the MIT licence. The full copyright notice and
permission notice are reproduced in [`LICENSE.txt`](LICENSE.txt) and must be kept in
any redistribution of this software or of binaries built from it. Third-party
components and their licences are listed in [`COPYRIGHT.txt`](COPYRIGHT.txt).

The name "Vaelor Engine" and the Vaelor logo are this fork's own branding. This fork
is **not affiliated with or endorsed by the Godot Foundation**. "Godot" and the Godot
logo are trademarks of the Godot Foundation; they are used here only to describe the
origin of this code.
