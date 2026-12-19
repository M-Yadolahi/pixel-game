# Pin City

Explore a motherboard across nine districts, from the CPU to the firewall. Walk up to the front of a building and press **E** to enter. The neon view adapts artwork from NEON-CIRCUIT. Press **V** to switch to the original 3D view.

![CPU district in the neon view](docs/cpu.png)

## Run the game

1. Install Godot 4.5.1 Standard.
2. Import `project.godot` in Godot and press **F5**.

On Windows, the optional batch launchers expect the portable executable at `.engine/Godot_v4.5.1-stable_win64.exe`. The engine is excluded from Git.

## Controls

| Key | Action |
| --- | --- |
| WASD or arrows | Move |
| Shift | Run |
| E | Enter or leave through a doorway |
| Escape | Close the map or leave a building |
| Mouse wheel | Zoom |
| M | District map |
| 1–9 | Travel to a district |
| B | Visit the board edge |
| V | Switch visual styles |
| F11 | Toggle fullscreen |

## Development

`world.gd` manages movement, streaming, collisions and the HUD. `hardware.gd` builds the hardware and room layouts. `neon.gd` draws the pixel-art view using the included `neon.png` atlas. The optional `neon-bake.js` drawing fragment depends on the original HTML canvas helpers. The game runs from the atlas alone.

With Godot on your PATH, run the map checks from the project directory.

```sh
godot --headless --path . --quit-after 10 -- --smoke
```

Look for the PASS message covering nine districts, room transitions and 1,521 approaches.
