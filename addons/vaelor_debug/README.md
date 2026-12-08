# Vaelor Debug

Runtime performance overlay for Vaelor projects.

1. Copy `addons/vaelor_debug/` into your project.
2. Project → Project Settings → Plugins → enable **Vaelor Debug**.
3. Run the game and press **F3** to toggle the overlay.

It reports frames per second, frame time, draw calls, primitives, static memory,
and node count. It keeps running while the game is paused.

The plugin registers an autoload named `VaelorPerf`, so remove the plugin (or the
autoload) if you ship a build without the overlay.
