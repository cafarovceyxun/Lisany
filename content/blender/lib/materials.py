"""Materiallar: mat «oyuncaq/gil» səth, parlaq top, şüşə, qızılı metal."""

import bpy

from .palette import lin

_cache: dict[str, bpy.types.Material] = {}


def _principled(name: str) -> tuple[bpy.types.Material, bpy.types.Node]:
    mat = bpy.data.materials.new(name)
    if hasattr(mat, "use_nodes"):
        try:
            mat.use_nodes = True
        except Exception:
            pass
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    return mat, bsdf


def _set(bsdf, name: str, value) -> None:
    if name in bsdf.inputs:
        bsdf.inputs[name].default_value = value


def matte(hex_: str, rough: float = 0.55, coat: float = 0.0) -> bpy.types.Material:
    key = f"matte{hex_}{rough}{coat}"
    if key in _cache:
        return _cache[key]
    mat, bsdf = _principled(key)
    _set(bsdf, "Base Color", lin(hex_))
    _set(bsdf, "Roughness", rough)
    _set(bsdf, "Coat Weight", coat)
    _set(bsdf, "Coat Roughness", 0.25)
    _cache[key] = mat
    return mat


def metal(hex_: str, rough: float = 0.3) -> bpy.types.Material:
    key = f"metal{hex_}{rough}"
    if key in _cache:
        return _cache[key]
    mat, bsdf = _principled(key)
    _set(bsdf, "Base Color", lin(hex_))
    _set(bsdf, "Metallic", 1.0)
    _set(bsdf, "Roughness", rough)
    _cache[key] = mat
    return mat


def glass(hex_: str, alpha: float = 0.16) -> bpy.types.Material:
    """Şəffaf qutu. Eevee-də refraksiya əvəzinə alfa: içindəki aydın görünsün."""
    key = f"glass{hex_}{alpha}"
    if key in _cache:
        return _cache[key]
    mat, bsdf = _principled(key)
    _set(bsdf, "Base Color", lin(hex_))
    _set(bsdf, "Roughness", 0.08)
    _set(bsdf, "Alpha", alpha)
    _set(bsdf, "Coat Weight", 0.15)
    if hasattr(mat, "surface_render_method"):
        mat.surface_render_method = "BLENDED"
    if hasattr(mat, "use_transparent_shadow"):
        mat.use_transparent_shadow = True
    _cache[key] = mat
    return mat


def shadow_catcher(lit_level: float, strength: float) -> bpy.types.Material:
    """Yalnız kölgəni göstərən döşəmə (Eevee-də Shader to RGB ilə).

    Döşəmə işıqlı yerdə şəffafdır, kölgədə qara + alfa. `lit_level` — tam işıqlı ağ döşəmənin
    parlaqlığı (səhnənin işığına görə ölçülüb, `stage.py`), `strength` — ən tünd kölgənin alfası.
    """
    mat = bpy.data.materials.new("shadow_catcher")
    if hasattr(mat, "use_nodes"):
        try:
            mat.use_nodes = True
        except Exception:
            pass
    nt = mat.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Color"].default_value = (1, 1, 1, 1)
    to_rgb = nt.nodes.new("ShaderNodeShaderToRGB")
    bw = nt.nodes.new("ShaderNodeRGBToBW")
    rng = nt.nodes.new("ShaderNodeMapRange")
    rng.clamp = True
    rng.inputs["From Min"].default_value = 0.0
    rng.inputs["From Max"].default_value = lit_level
    rng.inputs["To Min"].default_value = strength
    rng.inputs["To Max"].default_value = 0.0
    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    dark = nt.nodes.new("ShaderNodeEmission")
    dark.inputs["Color"].default_value = (0, 0, 0, 1)
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(diff.outputs[0], to_rgb.inputs[0])
    nt.links.new(to_rgb.outputs["Color"], bw.inputs[0])
    nt.links.new(bw.outputs[0], rng.inputs["Value"])
    nt.links.new(rng.outputs[0], mix.inputs["Fac"])
    nt.links.new(transp.outputs[0], mix.inputs[1])
    nt.links.new(dark.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    if hasattr(mat, "surface_render_method"):
        mat.surface_render_method = "BLENDED"
    return mat
