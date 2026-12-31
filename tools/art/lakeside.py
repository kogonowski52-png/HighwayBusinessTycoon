"""Northpoint's open kiosk and lakeside planting. All dimensions in metres."""
from math import cos, sin, tau, pi
from random import Random

from kit import Model, bake_occlusion, clear_objects, export, ring_faces
from architecture import generate as architecture
from pack_static_finishes import StaticModel


def plaque(m, center, size, color, radius, bevel, finish="Ceramic"):
    # Turn a bevelled footprint towards the player, keeping the winding.
    x, y, z = center
    w, h, d = size
    m.custom_box((0, 0, 0), (w, d, h), color, radius, bevel, finish)
    part = m.parts[-1]
    part.vertices = [(x + a, y - c, z + b) for a, b, c in part.vertices]


def canopy(m):
    # Sewn gores, rolled over the front spar, with a deeper centre scallop.
    for i in range(11):
        vertices, faces, colors = [], [], []
        base, lit, shade = (("fc4d12", "ff7418", "b12b09") if i % 2 == 0
                            else ("fff2ce", "fff9e2", "d59862"))
        for j in range(7):
            u = (j - 3) / 3
            swell = (1 - u*u)**.5
            edge = 2.54 - .128*swell
            x = (i - 5 + .5*u)*.665
            for z, y, tint in [(2.19, 3.13, shade), (2.65, 3.118, base),
                                (2.92, 3.068, lit), (3.083, 2.965, lit),
                                (3.173, 2.812, base), (3.175, edge+.073, base),
                                (3.13, edge, shade), (3.035, edge+.013, shade),
                                (2.955, 2.764, shade), (2.18, 2.862, shade)]:
                vertices.append((x, y - .044 + .019*swell, z+.046*swell))
                colors.append(tint)
        for j in range(6):
            for k in range(10):
                a, b = 10*j+k, 10*j+(k+1)%10
                faces.append((a, b, b+10, a+10))
        faces += [tuple(range(10)), tuple(reversed(range(60,70)))]
        m.add(vertices, faces, base, smooth=True, vertex_colors=colors)
    for pos, size, shade, radius, bevel in [
            ((0,3.54,2.52), (7.21,1.31,.56), "163936", .35, .117),
            ((0,3.58,2.69), (7.09,1.26,.42), "03978e", .325, .105),
            ((0,3.56,2.89), (6.99,1.167,.17), "ffb04e", .27, .066),
            ((0,3.56,2.962), (6.845,1.021,.148), "152e43", .202, .06)]:
        plaque(m,(pos[0],pos[1]+.212,pos[2]+.172),size,shade,radius,bevel)
    m.box((0,3.059,2.973),(6.319,.11,.41),"592d19",.042)
    for side in (-1,1):
        for j in range(3):
            m.orb((side*(2.43+.288*j),3.775,3.226),(.092,.092,.057),"ffcf72",9,5)


def groceries(m, side):
    # Separate recessed display. Tint receives sunlight, the shelf lamps and
    # a shared reflection across packages. The sash itself remains opaque.
    x = 2.15 * side
    m.box((x,1.54,1.509),(2.54,2.47,.15),"855132",0,"Tint")
    m.box((x,.412,2.17),(2.65,.32,.399),"ecbe83",.058)
    m.box((x,.568,2.26),(2.64,.13,.29),"20353a",.046)
    for dx in [-1.25, .31*side, 1.25]:
        m.box((x+dx,1.518,2.29),(.112,2.00,.172),"203038",.029)
    palette = ["ef9b36","d65733","aaba43","f2cd84","eb7d23","579451"]
    rows = ([(3,4,0),(2,1,1),(4,3,2)] if side == -1 else [(1,0,2),(4,1,5),(0,3,4)])
    for row, shades in enumerate(rows):
        y = .664 + .552*row
        m.box((x,y-.048,1.925),(2.48,.093,.825),"77402a",0,"Tint")
        m.box((x,y-.046,2.292),(2.46,.047,.061),"edb571",0,"Tint")
        m.box((x,y+.438,1.657),(2.45,.111,.063),"f9b252",0,"Tint")
        for j in range(8):
            dx = (j-3.5)*.298
            group = j//3
            index = shades[group]
            color = palette[index]
            h = (.28,.32,.37,.295,.33,.31)[index]
            px = x+dx
            if index in (1,2,4):
                # Squat jars with contrasting lids.
                m.pipe([(px,y,2.104),(px,y+h-.066,2.104),(px,y+h-.034,2.104)],
                       [.132,.132,.093],color,"Tint",8)
                m.pipe([(px,y+h-.037,2.104),(px,y+h,2.104)],.105,"f9c960","Tint",8)
            else:
                m.box((px,y+h*.5,2.102),(.248,h,.24),color,0,"Tint")
                m.box((px,y+h-.02,2.102),(.25,.047,.242),"fcce81",0,"Tint")
            if index != 2:
                m.box((px,y+.14,2.234),(.169,.071,.009),"ffe0a2",0,"Tint")


def entrance(m):
    for x in (-.875,0,.875):
        m.box((x,1.425,2.277),(.121,2.31,.19),"1d3039",.028)
    for y in (.337,2.54):
        m.box((0,y,2.277),(1.88,.123,.19),"26303b",.025)
    m.box((0,1.4,.51),(1.98,2.36,.1),"edab56",0,"Tint")
    m.box((0,.284,1.476),(1.9,.036,1.76),"efb669",0,"Tint")
    for row in range(2):
        m.box((0,.93+row*.46,.74),(1.72,.085,.38),"954d22",0,"Tint")
        for i in range(7):
            m.box(((i-3)*.214,1.10+row*.46,.75),(.188,.26,.24),
                  ("ed8932","ffd074","cc532a")[(i//2+row)%3],0,"Tint")
    for x in (-.91,.91):
        m.box((x,1.39,1.317),(.15,2.2,1.72),"9f6237",0,"Tint")
        m.box((x*.65,1.02,1.3),(.55,.068,1.38),"70412e",0,"Tint")
        m.box((x*.7,.64,1.293),(.45,.71,1.3),"bb7837",0,"Tint")
        for j in range(4):
            m.box((x*.526,1.214,.79+.298*j),(.19,.328,.21),
                  ("e88331","fec64f","bc4b2a","e9b65b")[j],0,"Tint")
        m.box((x*.149,1.29,2.35),(.088,.56,.091),"513421",.03)
        m.pipe([(x*.149,1.09,2.35),(x*.149,1.11,2.453),
                (x*.149,1.482,2.453),(x*.149,1.512,2.35)],.038,"ffd16d",sides=8)
    m.box((0,.203,2.97),(2.22,.147,1.03),"ffdaa0",.066)
    m.custom_box((0,.299,3.04),(1.705,.05,.763),"3b3030",.089,.018)
    for i in range(8):
        m.box((0,.327,2.785+.07*i),(1.46,.008,.021),"68504a",0)


def produce(m):
    # Slatted double crate and terracotta bowl either side of the door.
    x, z = -1.99, 3.033
    m.box((x,.398,z),(1.19,.452,.682),"683119",.044)
    for j in range(3):
        m.box((x,.246+.149*j,z+.341),(1.27,.13,.051),("a65520","c07532","e8a24a")[j],.012)
    for dx in [-.615,0,.615]:
        m.box((x+dx,.444,z),(.066,.54,.79),"ffc364",.017)
    for i in range(4):
        for j in range(2):
            h = .668+.056*(1-j)
            px, pz = x+(i-1.5)*.295, z+(j-.5)*.32
            m.orb((px,h,pz),(.149,.15,.167),("df3822","fb5617","adca24","7da52a")[i],9,6)
            m.pipe([(px,h+.12,pz),(px+.031,h+.209,pz)],.018,"53452a",sides=5)
    x, z = 2.81, 2.99
    m.pipe([(x,.14,z),(x,.42,z),(x,.51,z)],[.41,.532,.54],"b56029",sides=16)
    m.pipe([(x,.433,z),(x,.508,z)],.579,"ffba67",sides=16)
    for j in range(9):
        a = j*tau/9
        px,pz = x+.39*sin(a),z+.34*cos(a)
        h = .68+.077*cos(3*a)
        m.orb((px,h-.056,pz),(.258,.232,.264),("628721","38642e","8ca725")[j%3],7,5)
        for k in range(5):
            m.orb((px+.085*sin(tau*k/5),h+.184+.059*cos(tau*k/5),pz+.105),
                  (.058,.062,.047),"fff6d5",5,4)
        m.orb((px,h+.184,pz+.149),(.06,.06,.044),"ffaf12",6,4)


def shopfront():
    m = Model()
    for side in (-1,1):
        groceries(m,side)
    entrance(m)
    produce(m)
    canopy(m)
    bake_occlusion(m.mesh("Storefront"),.34,.46)


def generate(root):
    architecture(root, ["market", "motel", "workshop"])
    for name in ("market", "motel", "workshop"):
        StaticModel(root/f'assets/models/architecture/{name}.glb').pack()
    clear_objects()
    shopfront()
    export(root/'assets/models/architecture/market_front.glb')
    clear_objects()
    maple(True).mesh("October")
    maple(False).mesh("Linden")
    spruce().mesh("Spruce")
    spruce(True).mesh("Skyline")
    sedges().mesh("Sedges")
    daisies().mesh("Daisies")
    stones().mesh("Granite")
    export(root/'assets/models/landscape/lakeside.glb')
    clear_objects()
    bake_occlusion(walk().mesh("Promenade"), .48, .55)
    export(root/'assets/models/landscape/promenade.glb')


def bough(m, at, direction, width, drop, length, palette):
    # A branch slopes down and out from the trunk. Widen it at the
    # shoulder and turn the ends up slightly to catch the sun.
    vertices, tints = [], []
    x,y,z = at
    dx,dz = cos(direction),sin(direction)
    # Closed, tapered ten-vertex hull. Paint the light-facing crest and
    # underside separately, without duplicating whole rings at both ends.
    for t, r in [(.37,1),(.796,.831)]:
        for i in range(4):
            angle = tau*i/4
            u,v = cos(angle)*r*width, sin(angle)*r*width
            vertices.append((x+length*t*dx-u*dz, y-drop*t+v+.14*drop*sin(t*pi), z+length*t*dz+u*dx))
            tints.append(palette[(1,2,1,0)[i]])
    vertices.extend([(x,y,z), (x+dx*length,y-drop,z+dz*length)])
    tints.extend([palette[0],palette[1]])
    faces, _ = ring_faces(4,2)
    for i in range(4):
        k = (i+1)%4
        faces.extend([(8,i,k),(9,4+k,4+i)])
    m.add(vertices,faces,palette[1],smooth=True,vertex_colors=tints)


def spruce(far=False):
    m = Model()
    if not far:
        m.pipe([(0,0,0),(0,1.94,0)],[.174,.093],"683921",sides=7)
    shades = [("122e29","29582e","588333"),("153626","36622a","779929"),
              ("204323","457527","83ac37"),("325628","709b29","a7c836"),
              ("496d24","94b638","d1de4d")]
    for j in range(3 if far else 5):
        h = (.14+j*.956 if far else .49+j*.603)
        r = (1.34-j*.252 if far else 1.03-j*.154)
        height = 2.26 if far else 1.48-j*.079
        palette = shades[j]
        n = 8 if far else 14
        points, colors = [], []
        for u, f, shade in [(0,1,0),(.29,.83,1),(1,.044,2)]:
            for k in range(n):
                a = tau*k/n+j*1.67
                rad = r*f*(1 if k%2 else .754)
                points.append((cos(a)*rad,h+height*u+(.18 if k%2==0 and u==0 else 0),sin(a)*rad))
                colors.append(palette[shade])
        faces, smooth = ring_faces(n,3,True)
        m.add(points,faces,palette[1],smooth=smooth,vertex_colors=colors)
        if not far:
            for i in range(10):
                a = i*tau/10+j*1.66
                bough(m,(0,h+height*.773,0),a,.265-.024*j,height*(.716+.102*sin(i*7)),r*(1.07+.123*sin(i*4.32)),palette)
    return m


def maple(autumn):
    m = Model()
    rng = Random(2471 if autumn else 644)
    m.pipe([(0,0,0),(.058,.21,0),(-.035,1.35,.04),(.154,3,0)],[.396,.214,.18,.091],"74402a",sides=9)
    for j in range(6):
        x,z = cos(tau*j/6),sin(tau*j/6)
        m.pipe([(.54*x,.022,.54*z),(.152*x,.218,.152*z),(.09*x,.682,.096*z)],
               [.036,.121,.079],"834426",sides=5)
        m.pipe([(0,1.18+.12*(j%3),0),(.391*x,1.68,.388*z),(.96*x,2.13,.97*z)],
               [.157,.12,.064],"67321c",sides=6)
    shades = ([("813817","bf510d","f99519"),("a94309","d77115","ffba24"),("b75508","ee9215","ffdf58")]
              if autumn else [("1b3819","386325","649222"),("2b5128","598622","91b82a"),("436322","7ea320","ccda33")])
    for layer,count in enumerate((7,5,2)):
        for j in range(count):
            a = tau*j/count+layer*1.447
            x = cos(a)*(1.13-.443*layer)
            z = sin(a)*(.92-.298*layer)
            y = 2.27+.565*layer+rng.uniform(-.21,.206)
            palette = shades[layer]
            m.orb((x,y,z),(.613,.54,.613),palette[1],7,4,irregular=.23)
            for k in range(13):
                h = .419 + .113*(k%3)
                bough(m,(x,y+h,z),k*tau/13+a,.172,rng.uniform(.275,.868),rng.uniform(.58,.853),palette)
    return m


def sedges():
    m = Model()
    rng = Random(609)
    for i in range(22):
        a = i*2.39
        x,z = cos(a),sin(a)
        h = rng.uniform(.449,1.05)
        vertices = []
        for t,r in [(0,.061),(.55,.056),(1,.004)]:
            d = .19+t*t*.27+.15*cos(i)
            vertices.extend([(x*d+r*z,t*h,z*d-r*x),(x*d-r*z,t*h,z*d+r*x)])
        m.add(vertices,[(0,1,3,2),(2,3,5,4)],"688c26",vertex_colors=["154130","214c2c","4b8220","749c1d","eed441","a2c137"])
    for x,z,h in [(-.22,.11,.853),(0,.047,1.165),(.161,-.05,.963)]:
        m.pipe([(x*.57,0,z),(x,h,z)],.023,"83992c",sides=5)
        m.pipe([(x,h-.168,z),(x,h-.14,z),(x,h+.116,z),(x,h+.158,z)],
               [.02,.053,.048,.009],"f29023",sides=7)
    return m


def stones():
    m = Model()
    for x,y,z,r,shade in [(0,.047,0,.62,"9a928b"),(.61,.04,.217,.34,"bab4a3"),(-.403,.02,.375,.235,"d4b992")]:
        m.orb((x,y,z),(r,.646*r,.738*r),shade,8,5,irregular=.294)
    return m


def daisies():
    m = Model()
    for j in range(7):
        a = j*tau/7
        bough(m,(0,.47,0),a,.123,.36,.404,("173e23","568527","abc530"))
    for x,y,z in [(-.21,.46,.068),(.04,.578,0),(.177,.387,.18)]:
        for j in range(6):
            a = j*tau/6
            dx,dy = .144*cos(a),.144*sin(a)
            m.add([(x,y,z), (x+.53*dx-.356*dy,y+.486*dy+.249*dx,z-.31*dy),
                   (x+dx,y+.806*dy,z-.56*dy),(x+.54*dx+.367*dy,y+.46*dy-.26*dx,z-.29*dy)],
                  [(0,1,2,3)],"fffbe5")
        m.orb((x,y+.018,z+.039),(.062,.065,.059),"ffad1b",6,4)
    return m


def walk():
    m = Model()
    # Broad stone landing and dropped crossing, all in one opaque surface.
    for x,w,z,d in [(-6.13,8.805,-1.62,2.185),(-1.22,2.56,-1.542,1.86),
                    (2.611,6.96,-1.66,2.09)]:
        m.custom_box((x,.052,z),(w,.196,d),"c29b77",.476,.046)
        m.custom_box((x,.143,z),(w-.084,.063,d-.088),"d6b187",.446,.021)
    for j in range(18):
        x = -9.681+j*.88
        if -7.01 < x < -5.191:
            continue
        m.box((x,.093,-.57),(.868,.178,.254),"e4c49b" if j%3 else "d3af86",.031)
    m.custom_box((-6.15,.079,-.47),(2.419,.154,.851),"eac99b",.156,.027)
    for x in (-7.371,-4.88):
        m.box((x,.113,-.516),(.184,.193,.63),"ffe1b7",.039)
    return m
