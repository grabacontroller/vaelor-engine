# Vaelor project templates

Starter projects that run immediately, with no external assets.

| Template | What it gives you |
| --- | --- |
| `racer` | Drivable car, chase camera, ring of track markers |
| `citybuilder` | Orthographic top-down camera, grid placement with the mouse |
| `actionrpg` | Hero movement, chasing enemies, Space to attack |
| `platformer` | 2D character controller, gravity, jumping, platform course |
| `fps` | First-person controller, mouse look, jumping, shootable targets |

## Create a project

```powershell
powershell -File tools/new_vaelor_project.ps1 -Path C:\Projects\MyGame -Template platformer -Name "My Game"
```

Or pick one from the **Templates** button in the Vaelor Project Manager.

Then open the folder in Vaelor. Everything is generated procedurally in GDScript, so
there are no binary assets to import — replace the generated nodes with your own
models as you go.

Templates target Vaelor 4.8. The 3D templates use Forward+, the platformer uses the
Compatibility renderer.
