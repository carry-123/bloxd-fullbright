# Bloxd Fullbright

Even brightness for [bloxd.io](https://bloxd.io): a shader pack that lifts dark corners and removes light pools, plus a Tampermonkey script for overall brightness.

## Contents

| Path | What it is |
| --- | --- |
| `pack/pack.wgsl` | Shader pack source (WGSL, API v5) |
| `pack/pack.json` | Pack manifest |
| `red-test/pack.wgsl` | Diagnostic pack: terrain red, models green |
| `bloxd-brightness-ctrl.user.js` | Tampermonkey script: Ctrl+Up, Ctrl+Down, Ctrl+0 |

Drop the `pack` folder into Settings -> Shader Pack in bloxd.io, or paste `pack/pack.wgsl`
and `pack/pack.json` into a folder of your own. The folder is the pack.

## Install

1. Tampermonkey -> new script -> paste `bloxd-brightness-ctrl.user.js`.
2. bloxd.io -> Settings -> Shader Pack -> drop the `pack` folder -> Apply.
3. The page reloads. Graphics must show "New WebGPU Renderer (Forced On by Shader Pack)".
   Without WebGPU the pack stays inactive and the world does not change.

If Settings says "Ready to use" but nothing changes, the browser has no WebGPU.
Enable `chrome://flags/#enable-unsafe-webgpu` and restart.

## How the pack works

The light hooks ignore the engine lighting entirely and rebuild the colour from
`surface.colour` (texture x tint x ambient occlusion), so torch pools, sky light and
fog never reach the image:

    colour = texture * DC_GAIN * (1 + DC_FACE * normal.y)
    then a soft highlight knee above DC_KNEE, capped at DC_CAP

Tuning constants at the top of `pack/pack.wgsl`:

| Constant | Meaning |
| --- | --- |
| `DC_GAIN` | overall brightness multiplier (1.10) |
| `DC_KNEE` | where highlights start to roll off |
| `DC_CAP` | brightest value anything can reach |
| `DC_FACE` | how much a face direction shades it |
| `DC_ALIVE` | extra brightness for players and mobs |

## Gotchas

* `BloxdLight` cannot be constructed directly. Every hook starts from
  `var out = bloxdDefaultLight(surface, light);` and rewrites `out.colour`.
* `BloxdSurface` has no `flags` field. To test for players and mobs use
  `light.flags.lifeform`.
* Do not normalise brightness to a constant and rebuild the hue from it: that erases
  texture detail and reads as flat plastic. Multiply the texture, then roll off highlights.
* Do not mix colour toward white for desaturation. It turns the scene grey.
* A pack with any compile error stays inactive, so a silent "no change" usually means
  an error or a missing WebGPU renderer.
