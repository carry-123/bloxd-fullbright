// Lift Light v20: less gain, and faces get their own weight back.
// Light hooks ignore engine lighting: colour is rebuilt from surface.colour
// (texture x tint x ambient occlusion), so torches, sky light and fog never
// reach the image. Gain, then a soft highlight knee.

const DC_GAIN: f32 = 1.10;     // texture multiplier
const DC_KNEE: f32 = 0.55;     // above this the highlight rolls off
const DC_CAP: f32 = 0.80;      // brightest anything can reach
const DC_FACE: f32 = 0.14;     // how much a face's direction weighs
const DC_ALIVE: f32 = 0.10;    // extra multiplier for players and mobs

fn dcTone(x: f32) -> f32 {
    if (x <= DC_KNEE) { return x; }
    let span = DC_CAP - DC_KNEE;
    return DC_KNEE + span * (1.0 - exp(-(x - DC_KNEE) / span));
}

fn dcPaint(colour: vec3f, normal: vec3f, gain: f32) -> vec3f {
    let face = 1.0 + DC_FACE * normal.y;
    let c = clamp(colour, vec3f(0.0), vec3f(1.0)) * gain * face;
    return vec3f(dcTone(c.r), dcTone(c.g), dcTone(c.b));
}

fn dcFlat(surface: BloxdSurface, light: BloxdLightIn) -> vec3f {
    return clamp(dcPaint(surface.colour, light.normal, DC_GAIN) + surface.emission, vec3f(0.0), vec3f(1.0));
}

fn dcLift(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight {
    var out = bloxdDefaultLight(surface, light);
    out.colour = dcFlat(surface, light);
    return out;
}

fn bloxdTerrainLight(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight { return dcLift(surface, light); }
fn bloxdLiquidLight(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight { return dcLift(surface, light); }

fn bloxdModelLight(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight {
    var out = bloxdDefaultLight(surface, light);
    if (light.flags.lifeform) {
        out.colour = clamp(dcPaint(surface.colour, light.normal, DC_GAIN + DC_ALIVE) + surface.emission, vec3f(0.0), vec3f(1.0));
    } else {
        out.colour = dcFlat(surface, light);
    }
    return out;
}
