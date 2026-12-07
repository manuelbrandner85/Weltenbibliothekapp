"""F1: mathematically exact sacred geometry built as B-rep solids in FreeCAD.

usage: freecadcmd tools/freecad/sacred_geometry.py   (OUT_DIR env, default ./out)
Writes one STL per figure; tools/blender/sacred_turntables.py adds materials
and renders the turntables used by the app.

All coordinates are exact closed forms (golden ratio etc.), normalised so the
circumradius is 1 -- the solids are true platonic solids, not approximations.
"""
import itertools
import math
import os

import FreeCAD as App
import Mesh
import MeshPart
import Part

OUT = os.environ.get("OUT_DIR", "out")
PHI = (1 + 5 ** 0.5) / 2
V = App.Vector


def normalise(pts):
    r = max(p.Length for p in pts)
    return [p * (1.0 / r) for p in pts]


def hull_faces(pts):
    """Faces of a convex polyhedron: every plane through >=3 vertices that
    has all other vertices on one side. Fine for <= 20 vertices."""
    faces = []
    seen = set()
    n = len(pts)
    for i, j, k in itertools.combinations(range(n), 3):
        a, b, c = pts[i], pts[j], pts[k]
        nrm = (b - a).cross(c - a)
        if nrm.Length < 1e-9:
            continue
        nrm.normalize()
        d = [nrm.dot(p - a) for p in pts]
        if all(x <= 1e-7 for x in d):
            pass
        elif all(x >= -1e-7 for x in d):
            nrm = nrm * -1
        else:
            continue
        on = tuple(sorted(m for m in range(n) if abs(nrm.dot(pts[m] - a)) < 1e-7))
        if on in seen:
            continue
        seen.add(on)
        # order the face's vertices around its centroid
        cen = sum((pts[m] for m in on), V()) * (1.0 / len(on))
        u = (pts[on[0]] - cen)
        u.normalize()
        w = nrm.cross(u)
        ordered = sorted(on, key=lambda m: math.atan2((pts[m] - cen).dot(w), (pts[m] - cen).dot(u)))
        faces.append([pts[m] for m in ordered])
    return faces


def polyhedron(pts):
    faces = [Part.Face(Part.makePolygon(f + [f[0]])) for f in hull_faces(pts)]
    solid = Part.Solid(Part.Shell(faces))
    if solid.Volume < 0:
        solid.reverse()
    return solid


def platonic():
    s = {}
    s["tetrahedron"] = normalise([V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)])
    s["cube"] = normalise([V(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])
    s["octahedron"] = normalise([V(1, 0, 0), V(-1, 0, 0), V(0, 1, 0), V(0, -1, 0), V(0, 0, 1), V(0, 0, -1)])
    ico = []
    for a in (-1, 1):
        for b in (-PHI, PHI):
            ico += [V(0, a, b), V(a, b, 0), V(b, 0, a)]
    s["icosahedron"] = normalise(ico)
    dod = [V(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    for a in (-1 / PHI, 1 / PHI):
        for b in (-PHI, PHI):
            dod += [V(0, a, b), V(a, b, 0), V(b, 0, a)]
    s["dodecahedron"] = normalise(dod)
    return {k: polyhedron(v) for k, v in s.items()}


def merkaba():
    """Star tetrahedron: two interpenetrating regular tetrahedra."""
    up = normalise([V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)])
    down = [p * -1 for p in up]
    return polyhedron(up).fuse(polyhedron(down)).removeSplitter()


def rod(a, b, r):
    d = b - a
    return Part.makeCylinder(r, d.Length, a, d)


def metatron():
    """Metatron's cube: 13 circle centres of the Fruit of Life, every pair
    joined by a straight line (78 lines), spheres at the nodes."""
    pts = [V(0, 0, 0)]
    for ring in (1, 2):
        for i in range(6):
            a = math.radians(90 + 60 * i)
            pts.append(V(ring * math.cos(a), 0, ring * math.sin(a)))
    pts = [p * 0.5 for p in pts]
    parts = [rod(a, b, 0.008) for a, b in itertools.combinations(pts, 2)]
    parts += [Part.makeSphere(0.045, p) for p in pts]
    # the 13 circles themselves (thin tori in the figure plane)
    for p in pts:
        t = Part.makeTorus(0.25, 0.006, p, V(0, 1, 0))
        parts.append(t)
    return Part.makeCompound(parts)


def flower_of_life():
    """19 equal circles on a hexagonal lattice, bounded by an outer circle."""
    r = 0.25
    centres = set()
    for q in range(-2, 3):
        for s in range(-2, 3):
            if abs(q + s) <= 2:
                x = r * (q + s / 2)
                z = r * s * math.sqrt(3) / 2
                centres.add((round(x, 9), round(z, 9)))
    parts = [Part.makeTorus(r, 0.007, V(x, 0, z), V(0, 1, 0)) for x, z in centres]
    parts.append(Part.makeTorus(3 * r, 0.012, V(0, 0, 0), V(0, 1, 0)))
    return Part.makeCompound(parts)


def export(name, shape, deflection=0.002):
    os.makedirs(OUT, exist_ok=True)
    mesh = MeshPart.meshFromShape(Shape=shape, LinearDeflection=deflection,
                                  AngularDeflection=math.radians(8), Relative=False)
    path = os.path.join(OUT, f"{name}.stl")
    mesh.write(path)
    print(f"{name}: {mesh.CountFacets} facets -> {path}")


for name, solid in platonic().items():
    # sanity: a platonic solid has equal edges
    lens = {round(e.Length, 6) for e in solid.Edges}
    assert len(lens) == 1, (name, lens)
    export(name, solid)
export("merkaba", merkaba())
export("metatron", metatron(), deflection=0.003)
export("flower_of_life", flower_of_life(), deflection=0.003)
