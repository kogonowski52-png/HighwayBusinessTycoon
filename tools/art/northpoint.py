"""Northpoint enamel forecourt. blender -b -t 2 -P tools/art/generate.py -- northpoint"""
from math import cos, sin, pi
from kit import Model, clear_objects, bake_occlusion, export
from station_designs import shell
from architecture import planter

TEAL, SEA, IVORY, GOLD, ORANGE = "008f83", "005858", "fff0cf", "ffb331", "ff671c"
NAVY, LIT = "112843", "ffec9e"
NAMES = ["canopy_worn", "canopy_rehab", "canopy_service", "canopy_cantilever", "canopy_ridge"]


def crest(m, x, y, z, r):
    # Faceted compass and swept-back double wings, with a bright pinstripe.
    def face(points, color, dz):
        verts = [(x + a*r, y + b*r, z + d*r) for a,b,d in points]
        indices = tuple(range(len(verts)))
        a,b,c = verts[:3]
        if (b[0]-a[0])*(c[1]-a[1]) < (b[1]-a[1])*(c[0]-a[0]):
            indices = tuple(reversed(indices))
        m.add(verts, [indices], color, dz)
    corners = [(0,1.14),(.24,.23),(.86,0),(.24,-.21),(0,-1.05),(-.24,-.21),(-.86,0),(-.24,.23)]
    for i, (a,b) in enumerate(corners):
        c,d = corners[(i+1)%8]
        face([(a*1.14,b*1.14,0),(c*1.14,d*1.14,0),(0,0,.03)], IVORY, "Light")
        face([(a,b,.034),(c,d,.034),(0,0,.25)], [ORANGE,"ffc51b","ff7215","eb3108"][i%4],"Paint")
    for s in (-1, 1):
        for j in range(2):
            h = .32 - j*.39
            face([(s*.35,h,.005),(s*(2.25-j*.6),h+.12,.005),
                  (s*(1.82-j*.6),h-.17,.005),(s*.69,h-.22,.005)],ORANGE,"Paint")


def canopy(i):
    m = Model()
    w = [5.45,6.6,7.8,9.7,11.3][i]
    d = 2.45 + .30*i
    h = 3.96 + .19*i
    def roof(u,v):
        curve = -.684*u*u if i < 2 else -.27*cos(1.38*pi*u) - .06*u*u
        return h + curve - .08*v*v
    # Continuous sculpted edge with a pearl lip under the enamel skin.
    for extra, height, thickness, top, edge in [
            (-.13,-.58,.075,"b47b50","cc8951"),
            (.01,-.525,.07,IVORY,ORANGE if i>=2 else "ecbe87"),
            (.05,-.16,.386,IVORY,"ffe8c7"),
            (.025,-.103,.076,"fff8e4","fff8e4"),
            (-.055,0,.115,"007e77","035a5d")]:
        shell(m,w+extra,d+extra,lambda u,v: roof(u,v)+height,top,edge,thickness)
    for s in [-1,1]:
        x = s*(w*.5-.86)
        # A pair of planted end caps stays inside the island, clear of the service lane.
        planter(m, x+s*.49, -.48, .90, IVORY)
        for k in range(3):
            m.orb((x+s*(.30+.17*k),.61,-.32),(.11,.105,.10),
                  ("ffb321","fff5e0","ff6320")[k],8,5)
        m.box((x,.16,-.44),(.94,.32,.88),IVORY,.15)
        m.box((x,1.46,-.44),(.44,2.55,.49),TEAL,.14,"Paint")
        m.pipe([(x,1.8,-.44),(x,2.38,-.44),(x+s*.2,h-.95,-.44),
                (x+s*.47,roof(.91,0)-.51,-.44)],.246,TEAL,"Paint",14)
        m.box((x,1.52,-.19),(.19,1.86,.05),SEA,.02)
        m.box((x,1.52,-.16),(.074,1.40,.028),LIT,.012,"Light")
        for y in [.31,.45]:
            m.box((x,y,-.44),(.62,.085,.67),GOLD,.04,"Metal")
        for a in ([.31] if i<3 else [.19,.33]):
            xx = s*w*a
            yy = roof(2*a,.59)-.69
            m.orb((xx,yy-.041,.29*d),(.61,.143,.53),GOLD,16,6)
            m.orb((xx,yy-.087,.29*d),(.49,.142,.46),LIT,16,6,"Light")
        for band in [0,1]:
            if band and i<2:
                continue
            stripe = []
            for t in range(49):
                u = t/24-1
                v = 1-.22*max(0,(abs(u)-.83)/.17)**2
                stripe.append((u*w*.5, roof(u,v)-(.566 if band else .116),s*(v*d*.5+.026)))
            m.pipe(stripe,.046 if band else .035, "ffad2e" if band else "fff4d2",
                   "Light" if i>=3 else "Paint",8)
    crest(m,0,roof(0,1)-.335,d*.5+.084,.308+.046*i)
    if i == 4:
        for j in range(-5,6):
            def at(k,v,dy):
                u = (j+k)*.15
                return (u*w*.5,roof(u,v)+dy,v*d*.5)
            m.add([at(-.47,-.74,.06),at(-.47,.74,.06),at(.47,.74,.06),at(.47,-.74,.06)],
                  [(0,1,2,3)],"194782" if j%2 else "2465a2","Paint")
            for v in [-.74,-.37,0,.37,.74]:
                m.pipe([at(-.47,v,.075),at(.47,v,.075)],.013,"98d9eb","Metal",5)
    return m


def pump(classic):
    m = Model()
    from first_customer import loft, oval
    m.custom_box((0,.091,0),(1.59,.182,1.17),IVORY,.39,.048)
    m.custom_box((0,.183,0),(1.17,.118,.98),NAVY,.29,.035)
    rings=[(.205,.516,.407),(.242,.544,.423),(.345,.552,.431),
           (1.922,.531,.42),(2.18,.52,.409),(2.302,.48,.384),
           (2.413,.391,.324),(2.47,.263,.219),(2.492,.094,.093)]
    loft(m,[oval(0,y,0,x,z,.49) for y,x,z in rings],ORANGE,"Paint",
         colors=["be4113","d9571c","ec5512","ff7921","ff7616","ff8931","ff9c36","ffb862","ffb862"])
    for y,x,z,t,c in [(.29,.564,.45,.089,"323442"),(.369,.558,.438,.038,"ffb938"),
                       (1.96,.545,.436,.075,IVORY),(2.075,.542,.433,.056,GOLD)]:
        m.custom_box((0,y,0),(x*2,t,z*2),c,.256,.013)
    # The progress bar is attached separately and updated by the economy.
    m.box((0,1.621,.423),(.813,.546,.118),IVORY,.056)
    m.box((0,1.634,.49),(.715,.404,.048),NAVY,.021)
    for i in range(9):
        m.box(((i-4)*.068,1.734,.521),(.028,.066 if i%2 else .111,.019),"91ebc9",.007,"Light")
    m.box((0,.914,.423),(.65,.665,.079),IVORY,.039)
    crest(m,0,.943,.469,.136)
    if not classic:
        for side in (-1,1):
            m.pipe([(side*.414,.393,.354),(side*.414,1.909,.354)],.04,TEAL,"Paint")
    m.pipe([(.426,1.12,.15),(.559,1.12,.15),(.586,1.12,.15)],[.131,.116,.085],NAVY,"Metal",14)
    m.pipe([(-.46,1.7,0),(-.643,1.545,0),(-.741,.65,.07),(-.714,.469,.152),
            (-.61,.425,.24),(-.526,.53,.275),(-.523,1.24,.275)],.045,NAVY,"Ceramic")
    m.box((-.553,1.298,.287),(.172,.374,.192),GOLD if classic else TEAL,.065,"Paint")
    m.pipe([(-.559,1.4,.285),(-.559,1.507,.291),(-.469,1.596,.24)],.044,"deded4","Metal")
    return m


def generate(root):
    for i,name in enumerate(NAMES + ["pump_vintage","pump_north"]):
        clear_objects()
        m = canopy(i) if i<5 else pump(i==5)
        bake_occlusion(m.mesh(name.capitalize()),.75)
        export(root/"assets/models/architecture"/(name+".glb"))
