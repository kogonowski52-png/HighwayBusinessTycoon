"""Northpoint overlook. Scalloped whorls, aspen and permanent facade trim."""
from math import cos, sin, tau
from random import Random

from kit import Model, clear_objects, export, ring_faces


def fir(variant):
    m = Model()
    rng = Random(226 + variant)
    m.pipe([(0, 0, 0), (0, 1.58, 0)], [.185, .091], "975229", sides=6)
    count = [4, 5, 3][variant]
    # One fluted shell per tier. The narrow, high valleys expose the shaded
    # undersides, while the longer fingers have a sunlit lip.
    for j in range(count):
        u = j / (count - 1)
        n = 2 * (10 - j) if variant != 2 else 10
        spin = rng.uniform(0, tau)
        base = .56 + 2.56*u
        width = (1.36 - .831*u) * [1, .83, 1.05][variant]
        height = 1.92 - .48*u if variant != 2 else 2.21 - .66*u
        shades = [("314d2c", "517936", "86a542", "a7c753"),
                  ("3e6124", "618733", "95b441", "c4d859"),
                  ("516a25", "7c9f39", "b6c546", "ddeb73")][round(2*u)]
        points, colors = [], []
        lengths = [rng.uniform(.938, 1.099) for _ in range(n)]
        for t, f in [(0, .89), (.1, 1), (.48, .56), (1, .035)]:
            for i, length in enumerate(lengths):
                angle = spin + tau*i/n + .19*t
                r = width*f*length*(1 if i%2 else .799)
                h = base + height*t + (.99-t)*((0 if i%2 else .19) - (length-1)*1.31)
                points.append((r*cos(angle)+u*.079, h, r*sin(angle)))
                colors.append(shades[(0 if t == 0 else 1 if t < .2 else 3 if t < .6 else 2) if i%2 else (1 if t < .6 else 2)])
        faces, smooth = ring_faces(n, 4, True)
        m.add(points, faces, shades[1], smooth=smooth, vertex_colors=colors)
    return m


def aspen():
    m = Model()
    rng = Random(91)
    m.pipe([(0, 0, 0), (.1, 1.25, 0), (0, 2.59, -.05)], [.234, .15, .081], "944c25", sides=7)
    for i in range(5):
        a = i*tau/5
        m.pipe([(.08, 1.1 + i*.12, 0), (.44*cos(a), 1.87, .44*sin(a)),
                (1.25*cos(a), 2.4, 1.25*sin(a))], [.128, .099, .04], "84411e", sides=5)
    for i in range(14):
        a = i*2.39
        y = 2.35 + i*.114
        r = (1.03 - max(0, i-7)*.164)
        x, z = cos(a)*r, sin(a)*r
        m.orb((x,y,z),(.68,.655,.671),("b56f19","d39013","ecae24")[i//5],7,4,irregular=.39)
        for k in range(8):
            t = rng.uniform(0, tau)
            m.orb((x+.601*cos(t), y+rng.uniform(-.116,.479), z+.601*sin(t)),(.267,.264,.291),
                  ("de991b","e7ba32","efd458")[(i+k)%3],5,3,irregular=.34)
    return m


def dogrose():
    m = Model()
    for i in range(9):
        x,z = cos(i*2.4)*.68, sin(i*2.4)*.43
        y = .29 + .176*sin(2*i)
        m.orb((x,y,z),(.441,.406,.435),("62852a","89a83b","426830")[i%3],6,4,irregular=.3)
        for j in range(2):
            m.orb((x+.18*j,y+.38,z+.127*j),(.119,.115,.124),
                  "fff5c9" if i%2 else "ff93a3",5,3)
    return m


def terrace(m):
    # Sewn scallops around a curved front spar on the Juniper canopy.
    for i in range(13):
        red = i%2 == 0
        base, lit, shade = ("dc3022","ff5d38","93311b") if red else ("fff2ce","fffeef","ce8c54")
        vertices, faces, tints = [], [], []
        for j in range(5):
            u = (j-2)*.5
            v = (1-u*u)**.5
            x = -16.02 + (i-6+.5*u)*.548
            for z,y,tint in [(1.48,2.56,shade),(2.11,2.536,lit),(2.38,2.483,lit),
                             (2.59,2.31,base),(2.6,2.078-.101*v,base),(2.52,2.07-.101*v,shade),
                             (2.43,2.247,shade),(1.49,2.298,shade)]:
                vertices.append((x, y+.044*v, z+.055*v-8.58))
                tints.append(tint)
        for j in range(4):
            for k in range(8):
                a, b = 8*j+k, 8*j+(k+1)%8
                faces.append((a,b,b+8,a+8))
        faces += [tuple(range(8)),tuple(reversed(range(32,40)))]
        m.add(vertices,faces,base,smooth=True,vertex_colors=tints)


def trim():
    m = Model()
    terrace(m)
    for x in [-2.75, -.91, .93, 2.77]:
        x -= 16.54
        m.box((x,.188,-.56),(.145,.014,4.369),"fff7dd",0)
        m.box((x,.213,1.56),(.214,.061,.291),"f5a335",.022)
    for x in [-10.93,-7.76,-4.97]:
        m.box((x,2.55,-14.38),(1.736,.268,.354),"a34b29",.06)
        m.box((x,2.675,-14.38),(1.84,.12,.416),"f19850",.041)
        for j in range(7):
            xx = x+(j-3)*.233
            m.orb((xx,2.764,-14.31),(.213,.18,.245),"557325",6,4)
            m.orb((xx,2.91-.052*(j%3),-14.2),(.116,.149,.112),"ef3025" if j%2 else "ff9836",6,3)
    # Raised enamel surround on the wash tunnel, leaving the full lane clear.
    for inset, tint, diameter in [(0,"008889",.231),(.18,"ffe5ad",.091)]:
        path = [(-2.51,.27),(-2.51,2),(-2.42,2.302),(-2.22,2.475),(-2,2.51),
                (2,2.51),(2.22,2.475),(2.42,2.302),(2.51,2),(2.51,.27)]
        m.pipe([(11.47+x,y,-4.883+inset) for x,y in path],diameter,tint,sides=8)
    for x in [5.36,8.68,12.0]:
        m.box((x,1.321,-14.187),(.327,2.183,.245),"eea541",.072)
        for j in range(3):
            m.box((x,.481+j*.418,-14.048),(.306,.152,.052),"3a4845",.012)
    return m


def generate(root):
    clear_objects()
    for i, name in enumerate(("Silver", "Spire", "Hill")):
        fir(i).mesh(name)
    aspen().mesh("Aspen")
    dogrose().mesh("Dogrose")
    export(root/"assets/models/landscape/overview.glb")
    clear_objects()
    trim().mesh("Terrace")
    export(root/"assets/models/architecture/terrace.glb")
