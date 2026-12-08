# Vaelor project templates

Starter projects that run immediately, with no external assets.

| Template | What it gives you |
| --- | --- |
| `racer` | Drivable car, chase camera, ring of track markers |
| `citybuilder` | Orthographic top-down camera, grid placement with the mouse |
| `actionrpg` | Hero movement, chasing enemies, Space to attack |

## Create a project

```powershell
powershell -File tools/new_vaelor_project.ps1 -Path C:\Projects\MyGame -Template racer -Name "My Game"
```

Then open the folder in Vaelor. Everything is generated procedurally in GDScript, so
there are no binary assets to import — replace the `MeshInstance3D` nodes with your
own models as you go.

Templates target Vaelor 4.8 and the Forward+ renderer.
