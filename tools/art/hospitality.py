"""Northpoint reception and diner. Local +Z is the front of each building."""
from math import cos, sin, tau
import bpy
from kit import Model, clear_objects, export, bake_occlusion
from lakeside import plaque
from overview import trim

SEA = "0c8384"
DARK = "104652"
RED = "e44434"
IVORY = "fff0ce"
GOLD = "ffaa25"
WOOD = "ab552b"
INK = "183248"


def text(m, root, word, x, y, z, width, height):
    # Bevelled lettering baked into the same mesh as the lanterns.
    curve = bpy.data.curves.new(word, "FONT")
    curve.font = bpy.data.fonts.load(str(root / "assets/fonts/OpenSans-ExtraBold.ttf"))
    curve.body, curve.align_x = word, "CENTER"
    curve.extrude, curve.bevel_depth = .034, .012
    curve.resolution_u, curve.bevel_resolution = 4, 1
    obj = bpy.data.objects.new(word, curve)
    bpy.context.collection.objects.link(obj)
    deps = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(deps))
    points = [v.co for v in mesh.vertices]
    def remap(index, size):
        lo, hi = min(p[index] for p in points), max(p[index] for p in points)
        return [(p[index] - (lo+hi)/2)*size/(hi-lo) for p in points]
    vertices = [(x+u,y+v,z+p.z) for u,v,p in zip(remap(0,width),remap(1,height),points)]
    m.add(vertices, [tuple(f.vertices) for f in mesh.polygons], "ffedb9", "Light")
    bpy.data.objects.remove(obj, do_unlink=True)
    bpy.data.meshes.remove(mesh)


def awning(m, x, y, z, w, n, depth):
    for i in range(n):
        lit, tint, shadow = ("ff5646","dc2925","961b1c") if not i%2 else ("fff9df",IVORY,"cc975e")
        vertices, colors, faces = [], [], []
        for j in range(7):
            u = (j-3)/3
            swell = (1-u*u)**.5
            edge = -.37*depth - w/n*.45*swell
            for a,b,c in [(0,0,tint),(.54,-.055,lit),(.91,-.175,lit),(1,-.25,tint),
                          (1,edge,tint),(.94,edge-.015,shadow),(.86,-.31,shadow),(0,-.14,shadow)]:
                h = b if b == edge or b == edge-.015 else b*depth
                vertices.append((x+(i-(n-1)/2+u*.5)*w/n,y+h+.014*swell,z+a*depth+.022*swell))
                colors.append(c)
        for j in range(6):
            for k in range(8):
                a, b = 8*j+k, 8*j+(k+1)%8
                faces.append((a,b,b+8,a+8))
        faces += [tuple(range(8)),tuple(reversed(range(48,56)))]
        m.add(vertices,faces,tint,smooth=True,vertex_colors=colors)


def planter(m,x,y,z,w,box=WOOD):
    m.box((x,y+.17,z),(w,.34,.387),box,.047)
    m.box((x,y+.31,z),(w+.11,.11,.44),box,.026)
    for i in range(7):
        a,b = x+w*(i-3)/7,y+.43+.034*cos(i*4)
        m.orb((a,b,z),(.177,.133,.206),"40772e",7,4)
        for j in [-1,1]:
            m.orb((a+.049*j,b,z+.114),(.074,.093,.149),"83a932",6,4,yaw=.65*j)
        if i%2:
            for j in range(6):
                m.orb((a+.084*cos(1.047*j),b+.125+.078*sin(1.047*j),z+.142),
                      (.076,.081,.088),"ff3939" if j%2 else "fc6344",6,4)
            m.orb((a,b+.134,z+.212),(.057,.066,.049),"ffb932",6,4)


def lantern(m,x,y,z):
    m.pipe([(x,y+.26,z-.18),(x,y+.34,z-.11),(x,y+.29,z),(x,y+.18,z)],.031,DARK)
    m.pipe([(x,y-.158,z),(x,y+.158,z)],[.104,.126],"ffcb54","Light",12)
    m.pipe([(x,y+.152,z),(x,y+.18,z),(x,y+.256,z)],[.154,.159,.05],DARK,"Paint",14)
    m.pipe([(x,y-.212,z),(x,y-.157,z)],[.049,.12],DARK)
    for s in [-1,1]:
        m.pipe([(x+s*.084,y-.163,z+.061),(x+s*.101,y+.176,z+.07)],.013,WOOD,sides=5)


def pavement(m,w,z):
    m.custom_box((0,.112,.44),(w,.224,2*(z-.44)),"c1967c",.36,.051)
    for i in range(5):
        for j in range(-int(w/1.26),int(w/1.26)):
            xx = (j+.5)*.615
            m.box((xx,.239,z-.293-i*.544),(.608,.044,.536),
                  ("eacaab","e6bca0","ecc3a9","e4b89d")[(j*5+i*3)%4],.012)


def diner(root):
    m = Model()
    pavement(m,7.92,3.54)
    m.box((0,1.58,-1.47),(7.22,2.7,1.52),"a34732",.165)
    m.box((0,.592,.44),(7.22,.71,1.79),"bb4933",.094)
    for side in (-1,1):
        m.box((side*3.376,1.614,-.18),(.483,2.71,2.99),"bd5035",.108)
        for j in range(13):
            m.box((side*3.376,.459+j*.196,1.316),(.439,.183,.066),
                  ("d46542","be4830","e17143")[j%3],.019)
        m.box((side*.81,1.595,1.376),(.268,2.66,.275),IVORY,.041)
        lantern(m,side*.818,1.918,1.686)
        a = side*2.045
        plaque(m,(a,1.766,1.301),(2.217,1.686,.093),"badcda",.073,.022,"Glass")
        for u in (-1,1):
            m.box((a+u*1.107,1.718,1.334),(.085,1.65,.134),SEA,.017)
        for h in (.965,2.199,2.6):
            m.box((a,h,1.345),(2.28,.071,.138),SEA,.017)
        m.box((a,.871,1.349),(2.46,.157,.252),IVORY,.033)
        planter(m,a,.26,1.603,1.61,SEA)
        for dx in (-.484,.49):
            xx = a+dx
            m.pipe([(xx,2.987,.666),(xx,2.023,.666)],.025,INK)
            m.pipe([(xx,1.922,.666),(xx,2.074,.666)],[.186,.071],"ffad28","Light",14)
            m.orb((xx,1.922,.666),(.158,.049,.158),"fff2ab",10,6,"Light")
    for x in (-2.82,-1.272):
        m.box((x,.662,.532),(.536,.432,1.171),RED,.109)
        for j in range(5):
            m.box((x,.993,.064+j*.23),(.287,.926,.268),"e26526",.112)
    m.box((-2.04,1.057,.565),(.936,.095,1.09),"f4a455",.033)
    m.box((2.02,.755,.267),(2.37,1,.627),WOOD,.062)
    m.box((2.02,1.299,.313),(2.39,.099,.751),"ffa556",.032)
    m.box((2.519,1.586,.185),(.65,.49,.42),"757681",.069,"Metal")
    m.box((2.519,1.532,.393),(.516,.205,.086),INK,.025)
    for i in range(3):
        m.pipe([(1.3+.16*i,1.322,.467),(1.3+.16*i,1.55,.467)],[.053,.066],IVORY)
    plaque(m,(0,1.409,1.337),(1.362,2.33,.142),DARK,.061,.018)
    plaque(m,(0,1.455,1.428),(1.19,2.122,.094),SEA,.049,.017,"Paint")
    for h,t in [(1.74,1.259),(.754,.489)]:
        plaque(m,(0,h,1.486),(1.016,t,.049),"365857",.049,.012)
        plaque(m,(0,h+.016,1.515),(.945,t-.082,.022),"40767b",.025,.006,"Paint")
    m.pipe([(.5,1.033,1.53),(.5,1.061,1.655),(.5,1.417,1.655),(.5,1.447,1.53)],.036,GOLD,"Metal")
    # Terrace furniture on the right, clear of the second pair.
    for x,r,h,tint in [(2.68,.527,.833,"e38844"),(2.031,.252,.498,RED),(3.36,.252,.498,RED)]:
        m.pipe([(x,.262,2.63),(x,.32,2.63),(x,.36,2.63),(x,h+.167,2.63)],
               [r*.7,r*.68,.066,.064],INK)
        m.pipe([(x,h+.16,2.63),(x,h+.236,2.63),(x,h+.26,2.63)],[r,r,r*.936],tint,"Paint",20)
    m.custom_box((0,2.775,-.244),(7.584,.321,4.0),SEA,.612,.07,"Paint")
    m.custom_box((0,3.012,-.244),(7.427,.263,3.817),IVORY,.614,.061)
    m.custom_box((0,3.123,-.244),(7.024,.119,3.424),RED,.453,.031)
    awning(m,0,2.779,1.428,6.958,15,.88)
    for w,h,z,tint in [(4.804,1.15,1.76,SEA),(4.62,.993,1.827,IVORY),(4.51,.904,1.894,INK)]:
        plaque(m,(0,3.251,z),(w,h,.148),tint,.431,.034,"Paint")
    text(m,root,"JUNIPER",0,3.237,1.99,3.822,.56)
    return m


def cup():
    m = Model()
    for points,color in [([(3.17,.699),(3.32,.699)],SEA),
                         ([(3.31,.506),(4.701,.745)],"d63820"),
                         ([(3.63,.589),(4.18,.682)],IVORY),
                         ([(4.63,.765),(4.71,.815),(4.862,.787),(4.88,.689),
                           (5.045,.65),(5.09,.609),(5.09,.543),(5.026,.498)],IVORY)]:
        m.pipe([(-2.282,y,.39) for y,_ in points],[r for _,r in points],color,"Paint",32)
    m.orb((-1.942,5.041,.371),(.084,.014,.167),WOOD)
    return m


def motel(root):
    m = Model()
    pavement(m,10.78,3.54)
    m.box((-.43,2.4,-1.167),(8.945,4.27,2.388),"be7750",.127)
    # Recessed lobby with an open, uninterrupted service counter.
    m.box((-1.03,1.396,.042),(6.33,2.26,.205),"713620",.042)
    for i in range(10):
        m.box((-4+i*.624,1.532,.176),(.042,1.812,.21),WOOD,.009)
    for i in range(5):
        m.box((-1.067,.947+i*.337,.193),(6.136,.045,.244),"d37d3c",.007)
    for x,w in [(-4.536,.736),(3.054,1.967)]:
        m.box((x,1.357,.708),(w,2.245,1.422),"f6bf8c",.099)
    m.box((-1.015,.681,1.93),(6.21,.909,.212),WOOD,.035)
    for i in range(34):
        m.box((-3.979+i*.18,.689,2.038),(.172,.791,.04),("c66329","d87839","db7733")[i%3],.008)
    for y in (.344,1.117):
        m.box((-1.015,y,2.046),(6.185,.106,.133),"8c4128",.022)
    m.box((-1.015,1.183,1.968),(6.32,.109,.491),"ec9549",.039,"Paint")
    for x in (-4.375,2.392):
        lantern(m,x,1.864,1.694)
        planter(m,x,.261,2.34,.66)
    m.pipe([(-3.856,1.235,1.916),(-3.856,1.78,1.916)],[.078,.043],GOLD)
    m.pipe([(-3.856,1.562,1.916),(-3.856,1.854,1.916)],[.209,.151],"ffce60","Light")
    m.box((-.43,3.644,.609),(8.95,2.049,1.556),"ffcd9d",.074)
    m.custom_box((-.43,2.572,1.325),(9.075,.212,2.007),DARK,.174,.046,"Paint")
    m.custom_box((-.43,2.662,1.325),(9.09,.099,1.964),IVORY,.156,.033)
    for i in range(4):
        x = -4.707+i*2.849
        m.box((x,3.646,2.172),(.222,1.989,.231),IVORY,.039)
        for h in (2.792,3.492,4.484):
            m.box((x,h,2.172),(.302,.163,.288),"ffe4b9",.029)
        if i==3:
            break
        for y in (2.831,3.478):
            m.box((x+1.398,y,2.172),(2.764,.086,.099),DARK,.015)
        for j in range(12):
            m.box((x+.185+.222*j,3.153,2.172),(.039,.658,.063),DARK,.007)
        planter(m,x+1.404,2.929,2.312,1.159)
        awning(m,x+1.395,4.526,1.416,2.365,9,.631)
        lantern(m,x+.27,3.855,1.626)
        door = x+2.057
        plaque(m,(door,3.494,1.423),(.765,1.622,.155),DARK,.052,.017)
        for y in (3.093,3.843):
            plaque(m,(door,y,1.505),(.604,.626,.04),"175769",.039,.014)
        m.orb((door-.249,3.455,1.577),(.06,.069,.056),GOLD,9,6)
    for i,(x,y) in enumerate([(-3.768,3.696),(-.919,3.696),(1.93,3.696),(3.199,1.521)]):
        plaque(m,(x,y,1.423),(1.052,1.181,.144),DARK,.048,.019)
        for j in range(7):
            color = ("785986","7d76a3") if i%2 else ("cc6939","ec934c")
            m.box((x+(j-3)*.125,y,1.505),(.132,1.004,.047),color[j%2],.01)
        if not i%2:
            m.pipe([(x,y-.38,1.566),(x,y-.036,1.566)],.023,WOOD)
            m.pipe([(x,y-.176,1.566),(x,y+.009,1.566)],[.152,.1],"ffba46","Light")
        m.box((x,y+.133,1.539),(.976,.05,.083),DARK,.008)
        m.box((x,y-.579,1.51),(1.087,.073,.207),IVORY,.014)
    for y,w,d,h,tint in [(4.562,9.299,4.745,.179,IVORY),(4.771,9.533,5.057,.325,"087780"),
                         (4.943,9.061,4.55,.069,"367e88")]:
        m.custom_box((-.395,y,-.089),(w,h,d),tint,.411,.059,"Paint")
    # Open stringers, contrasting nosings and turned newels.
    for i in range(12):
        y,z = .347+i*.207,3.085-i*.248
        m.box((4.531,y,z),(1.163,.223,.267),"c58661",.036)
        m.box((4.531,y+.099,z+.067),(1.17,.064,.186),"ffe1b1",.016)
        if i%2==0:
            for x in [3.994,5.071]:
                m.box((x,y+.418,z),(.078,.838,.081),DARK,.016)
    for x in (3.994,5.071):
        for h in (0,.917):
            m.pipe([(x,.316+h,3.185),(x,2.651+h,.35)],.065,SEA,"Paint")
        m.orb((x,1.275,3.132),(.101,.107,.099),GOLD)
    for w,h,z,tint in [(2.421,1.501,2.354,"a22123"),(2.31,1.385,2.474,"ffbc48"),(2.211,1.28,2.502,"d73222")]:
        plaque(m,(3.81,3.958,z),(w,h,.148),tint,.37,.036,"Paint")
    m.pipe([(3.228,4.221,2.609),(3.49,4.446,2.609),(3.663,4.292,2.609),
            (3.875,4.481,2.609),(4.171,4.249,2.609),(4.301,4.365,2.609)],.036,GOLD,"Light")
    text(m,root,"MOTEL",3.81,3.817,2.594,1.899,.533)
    return m


def meal():
    m = Model()
    m.custom_box((0,.019,0),(.823,.057,.559),INK,.183,.017,"Paint")
    m.custom_box((0,.053,0),(.765,.027,.497),RED,.166,.008)
    for y,r,h,color in [(.109,.172,.044,"ef8726"),(.145,.195,.024,"64ab28"),(.183,.179,.045,"753221"),
                        (.219,.162,.024,RED),(.273,.181,.078,"ffad35")]:
        m.orb((-.129,y,0),(r,h,r),color,18,8)
    m.box((-.129,.21,0),(.318,.019,.313),"ffda35",.006,yaw=.536)
    for i in range(11):
        m.orb((-.129+.108*cos(i*2.4),.343-.012*cos(i*4.8),.112*sin(i*2.4)),(.016,.01,.01),IVORY,6,4)
        m.pipe([(.186+.053*cos(i*2),.186,.066*sin(i*2)),(.186+.104*cos(i*2),.389+.047*sin(i*4),.112*sin(i*2))],
               .023,"ffcc27",sides=6)
    m.pipe([(.186,.062,0),(.186,.251,0)],[.092,.128],"ee2619","Paint")
    m.orb((.186,.163,.118),(.051,.05,.012),GOLD)
    return m


def key():
    m = Model()
    m.pipe([(.071*cos(i*tau/20),.071*sin(i*tau/20),0) for i in range(21)],.018,GOLD,"Metal")
    m.pipe([(-.038,-.049,0),(-.142,-.281,0)],.024,GOLD,"Metal")
    for h in (-.201,-.25):
        m.pipe([(.44*h,h,0),(.44*h-.071,h+.014,0)],.021,GOLD)
    plaque(m,(.061,-.224,0),(.182,.327,.072),"13ded0",.087,.024,"Paint")
    m.orb((.061,-.226,.042),(.054,.054,.013),IVORY,12,6)
    return m


def luggage():
    m = Model()
    plaque(m,(0,.322,0),(.476,.545,.31),"ff940c",.092,.051,"Paint")
    for i in range(-2,3):
        m.box((i*.077,.322,.155),(.041,.408,.022),"ffcb39",.008)
    for x in [-.134,.134]:
        for z in [-.086,.086]:
            m.orb((x,.063,z),(.055,.062,.047),INK,10,6)
        m.pipe([(x,.574,0),(x,.871,0)],.019,"dfdce3","Metal")
    m.box((0,.867,0),(.326,.068,.07),INK,.022)
    return m


def generate(root):
    from hosts import cast
    from courtyard import parking
    # Camera cutaway for the restaurant only. Preserve the exact paving.
    apron = parking()
    apron.parts = [p for p in apron.parts if max(v[1] for v in p.vertices) < .35]
    directory = root / "assets/models"
    for name,model in [("terrace",trim()),("juniper_foreground",apron),("restaurant_north",diner(root)),("motel_north",motel(root)),
                       ("juniper_cup",cup()),("meal",meal()),("key_fob",key()),("suitcase",luggage())]:
        clear_objects()
        bake_occlusion(model.mesh(name.title()),.53,.52)
        export(directory / "architecture" / (name+".glb"))
    cast(directory)
