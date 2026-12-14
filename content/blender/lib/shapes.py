"""Primitivlər: yuvarlaq kənarlı qutu, kapsul, kürə, halqa. Hamısı kodla qurulur (.blend yoxdur)."""

import math

import bpy


def _finish(obj, mat, smooth=True):
    if mat is not None:
        obj.data.materials.append(mat)
    if smooth:
        obj.data.shade_smooth()
    return obj


def _bevel(obj, width, segments=6, angle=None):
    mod = obj.modifiers.new("bevel", "BEVEL")
    mod.width = width
    mod.segments = segments
    if angle is not None:
        mod.limit_method = "ANGLE"
        mod.angle_limit = math.radians(angle)
    mod.harden_normals = True
    return mod


def box(size, loc, mat, round_=0.04, rot=(0, 0, 0), name="box"):
    """Yuvarlaq kənarlı qutu. size = (x, y, z) tam ölçü."""
    bpy.ops.mesh.primitive_cube_add(location=loc, rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0] / 2, size[1] / 2, size[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    if round_ > 0:
        _bevel(obj, min(round_, min(size) / 2 - 1e-4))
    return _finish(obj, mat)


def sphere(radius, loc, mat, scale=(1, 1, 1), name="sphere"):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, location=loc, segments=64, ring_count=32)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    return _finish(obj, mat)


def capsule(radius_bottom, radius_top, height, loc, mat, rot=(0, 0, 0), round_=None, name="capsule"):
    """Kəsik konus, ucları yumru (bevel). round_ verilməsə — kiçik radiusun 0.95-i (tam kapsul)."""
    bpy.ops.mesh.primitive_cone_add(
        vertices=64, radius1=radius_bottom, radius2=radius_top, depth=height, location=loc, rotation=rot
    )
    obj = bpy.context.object
    obj.name = name
    r = round_ if round_ is not None else min(radius_bottom, radius_top, height / 2) * 0.95
    _bevel(obj, r, segments=10, angle=30)
    return _finish(obj, mat)


def cylinder(radius, height, loc, mat, rot=(0, 0, 0), round_=0.01, name="cyl"):
    bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=radius, depth=height, location=loc, rotation=rot)
    obj = bpy.context.object
    obj.name = name
    if round_ > 0:
        _bevel(obj, round_, segments=4, angle=30)
    return _finish(obj, mat)


def torus(major, minor, loc, mat, rot=(0, 0, 0), scale=(1, 1, 1), name="ring"):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major, minor_radius=minor, location=loc, rotation=rot,
        major_segments=64, minor_segments=16,
    )
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    return _finish(obj, mat)


def star8(radius, thickness, loc, mat, rot=(0, 0, 0), name="star"):
    """Səkkizguşəli ulduz (iki kvadrat) — yazısız bəzək."""
    parts = []
    for a in (0.0, math.pi / 4):
        s = radius * math.sqrt(2) / 2 * 2  # kvadratın tərəfi
        bpy.ops.mesh.primitive_cube_add(location=loc)
        o = bpy.context.object
        o.scale = (s / 2, s / 2, thickness / 2)
        o.rotation_euler = (rot[0], rot[1], rot[2] + a)
        parts.append(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    _bevel(obj, thickness * 0.3, segments=3)
    return _finish(obj, mat, smooth=False)


def _drop_verts(obj, drop):
    import bmesh

    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if drop(v.co)], context="VERTS")
    bm.to_mesh(obj.data)
    bm.free()


def shell(radius, loc, mat, drop, scale=(1, 1, 1), thickness=0.012, name="shell"):
    """Kürə, `drop(co)` doğru olan təpələr silinir (yerli koordinat) — papaq, örtük, açıq yer."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, location=loc, segments=64, ring_count=32)
    obj = bpy.context.object
    obj.name = name
    _drop_verts(obj, drop)
    obj.scale = scale
    if thickness:
        mod = obj.modifiers.new("solid", "SOLIDIFY")
        mod.thickness = thickness
    return _finish(obj, mat)


def dome(radius, loc, mat, cut=0.0, scale=(1, 1, 1), thickness=0.012, name="dome"):
    """Kürənin `cut`-dan (yerli z, radiusun payı) yuxarı hissəsi — papaq, saç."""
    return shell(radius, loc, mat, lambda co: co.z < cut * radius - 1e-6, scale, thickness, name)


def arc(major, minor, loc, mat, start=0.0, end=180.0, rot=(0, 0, 0), scale=(1, 1, 1), name="arc"):
    """Torusun [start, end] dərəcə arasındakı hissəsi (XY müstəvisində, +X-dən saat əqrəbinin əksinə)."""
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major, minor_radius=minor, location=loc, rotation=rot,
        major_segments=96, minor_segments=16,
    )
    obj = bpy.context.object
    obj.name = name

    def outside(co):
        a = math.degrees(math.atan2(co.y, co.x)) % 360
        s, e = start % 360, end % 360
        return not (s <= a <= e if s <= e else a >= s or a <= e)

    _drop_verts(obj, outside)
    obj.scale = scale
    return _finish(obj, mat)


def pyramid(base, height, loc, mat, rot=(0, 0, 0), name="roof"):
    """Dördbucaqlı piramida (dam)."""
    bpy.ops.mesh.primitive_cone_add(
        vertices=4, radius1=base / math.sqrt(2), radius2=0, depth=height, location=loc,
        rotation=(rot[0], rot[1], rot[2] + math.pi / 4),
    )
    obj = bpy.context.object
    obj.name = name
    _bevel(obj, 0.02, segments=3)
    return _finish(obj, mat, smooth=False)


def group(build, loc=(0, 0, 0), rot_z=0.0, scale=1.0, name="group"):
    """`build()`-in yaratdığı obyektləri bir boş obyektə bağla və birlikdə yerləşdir/döndər/böyüt."""
    scene = bpy.context.scene
    before = set(scene.objects)
    build()
    new = [o for o in scene.objects if o not in before]
    root = bpy.data.objects.new(name, None)
    scene.collection.objects.link(root)
    for o in new:
        if o.parent is None:
            o.parent = root
    root.location = loc
    root.rotation_euler = (0, 0, math.radians(rot_z))
    root.scale = (scale, scale, scale)
    bpy.context.view_layer.update()
    return root


def frame_edges(size, loc, mat, thickness=0.03, name="frame"):
    """Kubun yalnız kənarları (wireframe) — şüşə qutunun qızılı çərçivəsi."""
    bpy.ops.mesh.primitive_cube_add(location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = (size[0] / 2, size[1] / 2, size[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    mod = obj.modifiers.new("wire", "WIREFRAME")
    mod.thickness = thickness
    mod.use_even_offset = True
    mod.use_relative_offset = False
    obj.data.materials.append(mat)
    return obj
