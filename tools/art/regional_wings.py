"""Marquee caps for the eleven regional fuel buildings. Run generate.py -- regional_wings."""
from math import cos, pi, sin
from kit import Model, clear_objects, bake_occlusion, export
from station_designs import shell
from northpoint import crest

# width, face depth, enamel, fascia, luminous trim, arch amplitude, profile cycles
SPECS = {
    "desert": (10.4, 3.28, "069585","fff0d6","ffa441", .32, 1.28),
    "valley": (9.3, 2.32, "4dbb83","f5e5ad","ffb74f", .47, 1.06),
    "alpine": (9.2, 2.30, "edfaff","0b888e","ffda84", .52, .94),
    "ocean": (9.5, 2.31, "63d8da","fff7cd","ff8471", -.25, 1.75),
    "metro": (9.6, 2.37, "1149bc","11244c","27eaff", -.38, 1.45),
    "tropical": (9.7, 2.78, "00ae65","ffca56","fff7b1", .42, 1.55),
    "route66": (11.0, 2.83, "ff3523","8ee6f2","ffb231", -.32, 1.48),
    "harbor": (9.4, 2.78, "008db6","ffe3bf","ff802c", .14, 1.10),
    "luxury": (11.5, 2.98, "063a4c","ffa913","ffea87", .25, 1.54),
    "japan": (10.6, 3.04, "151840","fc433e","ffbdea", .40, 1.76),
    "wilderness": (10.4, 3.02, "00635b","c0743c","ffbc59", .55, 1.04),
}


def generate(root):
    for region,(w,z,top,face,light,rise,cycles) in SPECS.items():
        clear_objects()
        m = Model()
        def curve(u,v):
            y = rise*cos(pi*u*cycles)
            if region == "alpine":
                y = .68 - 1.02*abs(u)
            if region == "metro":
                y = .15 - .73*abs(abs(u)-.56)
            if region == "japan":
                y += .48*abs(u)**6
            return .48+y-.075*v*v
        shell(m,w,2*z,curve,top,face,.50)
        def edge(u):
            return 1-.22*max(0,(abs(u)-.83)/.17)**2
        for depth, radius, color, finish in [(.02,.062,top,"Paint"),(.47,.055,light,"Light")]:
            m.pipe([(u*w/2, curve(u,edge(u))-depth, z*edge(u)+.04)
                    for u in [j/24 for j in range(-24,25)]], radius,color,finish,8)
        crest(m,0,curve(0,1)-.23,z+.13,.59)
        if region in ("harbor","wilderness","valley","route66"):
            for j in range(-5,6):
                u = j*.16
                m.pipe([(u*w/2,curve(u,v)+.025,z*v) for v in [-.94,0,.94]], .044,face,"Metal",6)
        if region in ("luxury","japan","ocean","tropical"):
            for sign in (-1,1):
                for i in range(9):
                    u = sign*(.34+i*.063)
                    m.orb((u*w/2, curve(u,1)-.24, z+.04),(.069,.069,.061),light,8,5,"Light")
        bake_occlusion(m.mesh("Marquee"), .52)
        folder = "desert" if region == "desert" else "regions"
        export(root/"assets/models"/folder/(region+"_marquee.glb"))
