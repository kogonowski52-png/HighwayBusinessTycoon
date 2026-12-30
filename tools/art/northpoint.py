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
    h = 3.92 + .20*i
    def roof(u,v):
        curve = -.62*u*u if i < 2 else -.27*cos(1.38*pi*u) - .06*u*u
        return h + curve - .08*v*v
    for extra, height, thickness, top, edge in [
            (-.08,-.57,.14,"e17020",ORANGE if i>=2 else "dda560"),
            (.03,-.08,.51,IVORY,IVORY),
            (-.03,0,.09,TEAL,TEAL)]:
        shell(m,w+extra,d+extra,lambda u,v: roof(u,v)+height,top,edge,thickness)
    for s in [-1,1]:
        x = s*(w*.5-.86)
        # A pair of planted end caps stays inside the island, clear of the service lane.
        planter(m, x+s*.49, -.48, .90, IVORY)
        for k in range(3):
            m.orb((x+s*(.30+.17*k),.61,-.32),(.11,.105,.10),
                  ("ffb321","fff5e0","ff6320")[k],8,5)
        m.box((x,.16,-.44),(.94,.32,.88),IVORY,.15)
        m.box((x,1.46,-.44),(.49,2.55,.57),TEAL,.14,"Paint")
        m.pipe([(x,1.8,-.44),(x,2.38,-.44),(x+s*.2,h-.95,-.44),
                (x+s*.47,roof(.91,0)-.51,-.44)],.246,TEAL,"Paint",14)
        m.box((x,1.52,-.145),(.19,1.86,.05),SEA,.02)
        m.box((x,1.52,-.12),(.074,1.40,.028),LIT,.012,"Light")
        for y in [.31,.45]:
            m.box((x,y,-.44),(.62,.085,.67),GOLD,.04,"Metal")
        for a in ([.31] if i<3 else [.19,.33]):
            xx = s*w*a
            yy = roof(2*a,.59)-.71
            m.orb((xx,yy,.29*d),(.62,.14,.53),GOLD,16,6)
            m.orb((xx,yy-.045,.29*d),(.46,.13,.42),LIT,16,6,"Light")
        for band in [0,1]:
            if band and i<2:
                continue
            stripe = []
            for t in range(49):
                u = t/24-1
                v = 1-.22*max(0,(abs(u)-.83)/.17)**2
                stripe.append((u*w*.5, roof(u,v)-(.545 if band else .061),s*(v*d*.5+.026)))
            m.pipe(stripe,.046 if band else .035, "ffad2e" if band else "fff4d2",
                   "Light" if i>=3 else "Paint",8)
    crest(m,0,roof(0,1)-.33,d*.5+.10,.47+.046*i)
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
    m.box((0,.1,0),(2.14,.20,1.37),IVORY,.17)
    m.box((0,.23,0),(1.34,.18,.89),SEA,.068)
    m.box((0,1.21,0),(1.03,1.92,.8),ORANGE,.19,"Paint")
    m.box((0,2.15,0),(1.09,.21,.87),IVORY,.095)
    m.box((0,2.32,0),(1.04,.27,.8),"ff6b0d",.125,"Paint")
    m.box((0,1.64,.391),(.88,.64,.105),IVORY,.05)
    m.box((0,1.68,.452),(.712,.41,.035),NAVY,.01)
    for x in [-.24,-.12,0,.12,.24]:
        m.box((x,1.76,.478),(.071,.12,.018),"86ffce",.008,"Light")
    m.box((0,.87,.396),(.68,.77,.07),IVORY,.032)
    crest(m,0,.92,.445,.146)
    m.pipe([(.54,1.12,.15),(.56,1.49,.15),(.63,1.61,.15)],.08,NAVY,"Metal")
    m.pipe([(-.46,1.7,0),(-.65,1.53,0),(-.77,.54,.07),(-.69,.39,.2),
            (-.58,.44,.28),(-.56,1.19,.25)],.047,NAVY,"Ceramic")
    m.box((-.56,1.31,.26),(.14,.41,.18),GOLD if classic else TEAL,.06,"Paint")
    if not classic:
        for s in (-1,1):
            m.box((s*.48,1.15,.28),(.063,1.60,.14),GOLD,.025,"Metal")
    return m


def generate(root):
    for i,name in enumerate(NAMES + ["pump_vintage","pump_north"]):
        clear_objects()
        m = canopy(i) if i<5 else pump(i==5)
        bake_occlusion(m.mesh(name.capitalize()),.75)
        export(root/"assets/models/architecture"/(name+".glb"))
