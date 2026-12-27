fn bloxdTerrainLight(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight {
    var out = bloxdDefaultLight(surface, light);
    out.colour = vec3f(1.0, 0.0, 0.0);
    return out;
}

fn bloxdModelLight(surface: BloxdSurface, light: BloxdLightIn) -> BloxdLight {
    var out = bloxdDefaultLight(surface, light);
    out.colour = vec3f(0.0, 1.0, 0.0);
    return out;
}
