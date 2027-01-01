"""Northpoint motor shops. Dimensions in metres, +Z faces the forecourt."""
from math import cos, sin, tau
from kit import Model, clear_objects, export, bake_occlusion, rgba
from hospitality import text, planter, awning, plaque

BLUE, NIGHT, BLACK = "203358", "132341", "212034"
MINT, SEA, AQUA = "09a79f", "006369", "71e3d3"
IVORY, WALL, BONE = "fff4d6", "ffd6a2", "d49c73"
RED, RUBY, GOLD = "f3372d", "b82026", "ffb109"
STEEL, CHROME = "a3b2cc", "fffaf2"


def axis(m, x, y, z, rad, depth, c, n=20, finish="Paint"):
    m.pipe([(x,y,z-depth*.5),(x,y,z+depth*.5)],rad,c,finish,n)


def tilt(part, x, y, a):
    part.vertices = [(x+(p-x)*cos(a)-(q-y)*sin(a),y+(p-x)*sin(a)+(q-y)*cos(a),z)
                     for p,q,z in part.vertices]


def ring(m, x, y, z, r, tube, c, n=24, start=0, end=tau, material="Paint"):
    m.pipe([(x+r*cos(a),y+r*sin(a),z) for a in
            [start+(end-start)*i/n for i in range(n+1)]],tube,c,material,9)


def lamp(m,x,y,z):
    m.pipe([(x,y-.08,z-.21),(x,y+.19,z-.19),(x,y+.27,z),
            (x,y+.25,z+.15),(x,y+.08,z+.23)],.039,BLUE,"Paint")
    m.pipe([(x,y+.123,z+.23),(x,y+.067,z+.23),(x,y-.071,z+.23),(x,y-.112,z+.23)],
           [.069,.115,.214,.218],BLUE,"Paint",16)
    m.orb((x,y-.11,z+.23),(.144,.109,.144),"ffcd51",14,7,"Light")


def forecourt(m,garage):
    h = .234 if garage else .109
    x,w = (1.524,4.62) if garage else (0,7.99)
    m.custom_box((x,h*.5,.48),(w,h,6.42),BONE,.31,.033)
    for i in range(6 if garage else 11):
        for j in range(8):
            m.box((x+w*((i+.5)/(6 if garage else 11)-.5),h-.012,-.91+j*.61),
                  (w/(6 if garage else 11)-.012,.03,.599),["d9b698","f4cfac","e9c09f"][(i+2*j)%3],0)
    if garage:
        # Keep the second lift at street elevation.
        m.custom_box((-2.106,-.038,1.08),(3.36,.074,5.67),"aa8776",.28,.017)
        m.box((-2.106,-.03,-1.34),(3.31,.53,2.44),BONE,.074)
    for u in ([1.65] if garage else [1.73,-1.74]):
        m.box((u,h+.002,1.31),(2.57,.013,4.26),"525365" if garage else "c3a390",0)
        for side in (-1,1):
            m.box((u+side*1.263,h+.009,1.31),(.051,.008,4.27),"ffbc25",0)
        for i in range(11):
            m.box((u+(i-5)*.216,h+.011,3.35),(.126,.01,.182),GOLD,0,yaw=.48)


def office(m,garage,z):
    x = -1.99 if garage else -2.89
    w = 3.58 if garage else 1.91
    m.custom_box((x,1.735,z-1.11),(w,3.12,2.22),WALL,.32,.052)
    m.custom_box((x,.439,z-1.11),(w+.04,.65,2.25),RED,.31,.043)
    m.custom_box((x,.79,z-1.11),(w+.093,.14,2.31),IVORY,.32,.03)
    if garage:
        for i in range(3):
            u=x-1.234+i*.526
            plaque(m,(u,1.729,z+.049),(.531,1.579,.102),SEA,.09,.019)
            plaque(m,(u,1.738,z+.098),(.426,1.427,.059),"ffa942",.069,.018,"Light")
            m.box((u,1.77,z+.141),(.51,.058,.044),SEA,.01)
        x+=.776
    for i,c in enumerate((IVORY, SEA, MINT)):
        plaque(m,(x,1.326,z+.039+i*.055),(1.485-.135*i,2.455-.11*i,.094),c,.293,.029,"Paint")
    for j in [-1,1]:
        for k in (-1,1):
            plaque(m,(x+j*.237,1.883+k*.224,z+.209),(.424,.393,.065),"ffc657",.071,.016,"Light")
    plaque(m,(x,.823,z+.201),(.937,.759,.057),SEA,.087,.018)
    m.pipe([(x+.289,1.26,z+.273),(x+.503,1.26,z+.273)],.043,GOLD)
    m.box((x,.15,z+.202),(1.516,.3,.543),BONE,.058)
    if garage:
        awning(m,x,2.987,z,1.87,5,.64)
    planter(m,-3.43,.10,z+.312,.591,IVORY)


def shell(m,garage):
    forecourt(m,garage)
    z = 1.12 if garage else -.29
    front = z+.23
    depth = z+2.72
    mid = z-depth*.5
    m.box((0,1.743,-2.278),(7.41,3.284,.409),"be8c6b",.116)
    m.box((0,.628,-2.047),(7.31,1.216,.099),"535065",.031)
    office(m,garage,z if not garage else -.077)
    x = 3.522
    m.custom_box((x,1.72,mid),(.61,3.281,depth-.37),WALL,.256,.034)
    for h,c,t in [(.404,RED,.752),(.792,IVORY,.151),(2.928,SEA if garage else RED,.297)]:
        m.custom_box((x,h,mid),(.651,t,depth-.329),c,.26,.037)
    for h,c,t,w in [(3.117,IVORY,.323,7.89),(3.46,BLUE if garage else RED,.521,7.96),
                     (3.722,NIGHT if garage else MINT,.173,7.841),(3.817,"465171" if garage else "85a5ad",.044,7.303)]:
        m.custom_box((0,h,mid),(w,t,depth+.46-(.41 if h>3.8 else 0)),c,.43,.054,"Paint")
    for i in range(-6,7):
        m.box((i*.533,3.857,mid),(.032,.032,depth-.17),BLUE if garage else STEEL,0)
    if garage:
        for u in (-.037,3.247):
            m.box((u,1.621,z-.228),(.286,2.82,.452),SEA,.047,"Paint")
            m.box((u,1.594,z+.018),(.112,2.769,.043),MINT,.01)
            m.box((u,.597,z+.044),(.209,.74,.056),BLACK,.012)
            for i in range(3):
                m.box((u,.391+i*.206,z+.08),(.226,.096,.018),GOLD,0)
                tilt(m.parts[-1],u,.391+i*.206,.69)
        for s in (-1,1):
            m.box((1.65+s*1.128,1.701,-.251),(.243,3.021,.336),SEA,.062,"Paint")
            m.box((1.65+s*1.128,1.7,-.053),(.068,2.947,.047),MINT,.01)
        for u in (-3.421,3.547):
            lamp(m,u,2.641,front)
        m.pipe([(-2.732,3.855,-1.214),(-2.732,4.126,-1.214),(.578,4.126,-1.214),(.578,3.856,-1.214)],.082,GOLD)
    else:
        start=len(m.parts)
        awning(m,.777,2.981,z-.1,5.99,13,.863)
        for p in m.parts[start:]:
            p.vertex_colors=[rgba(["344875","24345c","fff0ce","172745","fff0ce","1c315a","24345c","1e2954"][i%8]) for i in range(len(p.vertices))]
        for u in (-1.382,.74,2.891):
            lamp(m,u,4.144,front)
        planter(m,3.493,.114,z+.338,.617,IVORY)
    return front


def fascia(m,root,garage,z):
    x,y = (.25,3.472) if garage else (.752,3.483)
    w = 6.647 if garage else 6.196
    for j,c in enumerate([SEA if garage else RUBY, IVORY, RED if garage else BLUE]):
        plaque(m,(x,y,z+.08*j),(w-j*.158,1.306-j*.143,.216-j*.046),c,.418,.041,"Paint")
    text(m,root,"MILE 17 GARAGE" if garage else "REDLINE TYRES",x,y+.047,z+.268,
         4.938 if garage else 5.257,.542 if garage else .553)
    if garage:
        for s in [-1,1]:
            for i in range(3):
                plaque(m,(x+s*(2.791-.024*i),y+.192-.16*i,z+.274),(.426-i*.077,.102,.093),GOLD,.049,.022)
        for j,c in enumerate((SEA,IVORY,SEA)):
            axis(m,x,3.905,z+.043*j,.84-.07*j,.146,c,36)
        ring(m,x,4.168,z+.23,.256,.099,GOLD)
        for i in range(10):
            a=i*tau/10
            u,v=x+.354*cos(a),4.168+.354*sin(a)
            m.box((u,v,z+.238),(.139,.136,.123),GOLD,.021)
            tilt(m.parts[-1],u,v,a)
    else:
        plaque(m,(x,y-.342,z+.252),(4.97,.065,.044),RED,.032,.014)


def emblem(garage):
    m=Model()
    if garage:
        m.box((2.053,3.91,.54),(2.731,.164,.776),SEA,.071,"Paint")
        for u,h in ((1.317,.442),(2.58,.719)):
            m.box((u,3.939+h*.5,.54),(.213,h,.317),GOLD,.053)
        for i,c in enumerate(("8392ac","f5f2eb","c8cada")):
            plaque(m,(1.839,4.675,.595+i*.078),(2.864-i*.079,.553-i*.078,.238-.039*i),c,.249,.051,"Metal")
            tilt(m.parts[-1],1.839,4.675,.35)
        for zz,c,r in [(.586,"7986a4",.244),(.701,"fff8e4",.219),(.748,"ccd2df",.172)]:
            ring(m,3.005,5.086,zz,.546,r,c,28,.613,5.67,"Metal")
    else:
        x,y,z = -2.587,4.325,-.633
        axis(m,x,y,z,1.057,.699,BLACK,44)
        ring(m,x,y,z+.292,.823,.209,"322f3b",42)
        for i in range(26):
            a=tau*i/26
            for s in [-1,1]:
                u,v=x+1.068*cos(a),y+1.068*sin(a)
                m.box((u,v,z+s*.18),(.159,.211,.366),"302c37" if i%2 else "242531",.041,yaw=.29*s)
                tilt(m.parts[-1],u,v,a)
        axis(m,x,y,z+.386,.69,.128,STEEL,36,"Metal")
        axis(m,x,y,z+.443,.597,.028,NIGHT,36)
        ring(m,x,y,z+.461,.651,.044,"fff2de",36,material="Metal")
        for i in range(5):
            a=tau*i/5+.31
            u,v=x+.36*cos(a),y+.36*sin(a)
            plaque(m,(u,v,z+.483),(.535,.19,.139),"dddbdc",.067,.03,"Metal")
            tilt(m.parts[-1],u,v,a)
        axis(m,x,y,z+.514,.237,.146,"d2cecf",24,"Metal")
        for i in range(5):
            a=tau*i/5+.31
            axis(m,x+.156*cos(a),y+.156*sin(a),z+.597,.034,.045,BLUE,8)
    return m


def interior(garage):
    m=Model()
    m.box((1.33,2.795,-1.815),(3.018,.126,.177),"ffdd83",.053,"Light")
    if garage:
        # Lit pegboard, a matched set of open ends and a rolling cabinet.
        plaque(m,(1.631,1.941,-1.981),(2.97,1.421,.099),"413e49",.131,.024)
        for i in range(6):
            x=.463+i*.249
            y=1.621+i*.061
            m.pipe([(x,y,-1.852),(x,2.337,-1.852)],.028,STEEL,"Metal")
            ring(m,x,2.382,-1.852,.073,.023,CHROME,9,2.34,7.045)
            ring(m,x,y,-1.852,.056,.021,CHROME,10)
        for i in range(5):
            x=2.120+i*.166
            m.pipe([(x,1.693,-1.842),(x,2.18,-1.842)],.024,STEEL)
            m.pipe([(x,2.151,-1.845),(x,2.403,-1.845)],.051,GOLD if i<3 else RED)
        m.box((-.684,.914,-.679),(1.095,1.216,.651),RUBY,.066,"Paint")
        for i in range(5):
            m.box((-.684,.552+i*.196,-.353),(1.023,.174,.059),RED,.023,"Paint")
            m.box((-.684,.6+i*.196,-.314),(.923,.032,.039),STEEL,.008)
        for x in (-1.077,-.279):
            axis(m,x,.344,-.512,.123,.114,BLACK)
            axis(m,x,.344,-.437,.067,.042,STEEL)
    else:
        for x in (-1.745,.176):
            m.pipe([(x,.14,-1.115),(x,2.046,-1.115),(x,2.238,-1.328),(x,2.236,-1.756),(x,.15,-1.756)],.047,RED)
        for j in range(2):
            h=.294+.95*j
            m.box((-.784,h,-1.415),(2.02,.079,.788),RED,.029)
            for i in range(6):
                x=-1.569+i*.311
                m.pipe([(x-.14,h+.438,-1.472),(x+.14,h+.438,-1.472)],.402,BLACK,"Rubber",20)
                for k in [-.081,0,.081]:
                    m.pipe([(x+k-.024,h+.438,-1.472),(x+k+.024,h+.438,-1.472)],.412,"393543","Rubber",18)
        m.pipe([(.587,.581,-1.562),(.71,.581,-1.562),(1.739,.581,-1.562),(1.868,.581,-1.562)],
               [.211,.345,.345,.212],RED,"Paint",24)
        m.box((1.259,1.04,-1.556),(.807,.36,.414),BLUE,.049)
        for x in (.873,1.569):
            axis(m,x,.302,-1.303,.166,.167,BLACK)
        axis(m,1.577,1.193,-1.261,.135,.071,IVORY)
        for i in range(3):
            ring(m,2.551,1.789,-1.825+i*.072,.297,.032,GOLD)
    return m


def gear(name):
    m=Model()
    if name=="shop_blind":
        m.box((1.63,1.616,1.118),(3.041,2.759,.128),BONE,.027)
        for i in range(16):
            m.box((1.63,.32+i*.17,1.192),(3.023,.153,.083),IVORY,.02)
        m.box((1.63,.295,1.21),(3.041,.091,.114),SEA,.012)
    elif name=="lift_table":
        for s in (-1,1):
            m.box((s*.639,0,0),(.466,.107,2.869),GOLD,.024,"Paint")
            for z in (-1.06,1.06):
                m.box((s*.639,.055,z),(.394,.023,.752),BLACK,.005)
        for z in [-.635,.635]:
            m.box((0,-.013,z),(1.34,.073,.114),GOLD,.018)
    elif name=="lift_frame":
        for s in (-1,1):
            m.box((s*.539,.036,0),(.308,.072,2.074),GOLD,.024,"Paint")
            for z in (-.87,.87):
                m.box((s*.539,.078,z),(.277,.088,.251),"f08d06",.014)
                axis(m,s*.539,.078,z+.131,.048,.045,BLUE,10)
            m.box((0,.042,s*.864),(1.046,.078,.147),"ec8714",.013)
    elif name=="scissor":
        for s in (-1,1):
            m.box((s*.539,0,0),(.137,.133,1),GOLD,.023)
    elif name=="shop_jack":
        m.box((0,.086,0),(.746,.113,.265),RED,.03)
        for z in (-.127,.127):
            for x in (-.266,.266):
                axis(m,x,.059,z,.064,.043,BLACK,10)
                axis(m,x,.059,z*1.194,.036,.035,STEEL,8)
        m.pipe([(-.254,.111,0),(-.582,.437,.264)],.029,BLACK)
    elif name=="jack_arm":
        m.box((0,0,0),(.195,.137,1),RED,.019)
    elif name=="tester":
        plaque(m,(0,0,0),(.448,.507,.064),BLACK,.075,.016)
        plaque(m,(0,.022,.035),(.384,.378,.02),"123348",.053,.008)
        axis(m,0,-.205,.039,.017,.007,IVORY,10)
        for i in range(4):
            m.box((-.137+i*.093,-.126,.049),(.069,.016,.009),AQUA,0)
    elif name=="passed":
        ring(m,0,.043,.063,.133,.018,"68ff16",24,material="Light")
        m.pipe([(-.084,.034,.064),(-.028,-.022,.064),(.082,.106,.064)],.024,"84ff25","Light")
    elif name=="impact":
        # Socket at the local origin, motor extending out along -X.
        for a,b,r,c in ((0,-.11,.043,STEEL),(-.088,-.165,.067,BLACK),
                        (-.149,-.369,.097,GOLD),(-.361,-.422,.089,BLUE)):
            m.pipe([(a,0,0),(b,0,0)],r,c,"Paint",14)
        m.pipe([(-.319,-.038,0),(-.346,-.227,0)],.049,BLACK)
        m.box((-.342,-.224,0),(.174,.089,.129),GOLD,.022)
        for i in range(3):
            m.box((-.3+i*.042,0,.096),(.021,.071,.011),NIGHT,.003)
    else:
        for x,r,c in ((-.09,.52,STEEL),(-.15,.314,BLUE),(-.19,.233,CHROME)):
            m.pipe([(x,0,0),(x+.083,0,0)],r,c,"Metal",20)
        for i in range(5):
            y,z=.274*cos(i*tau/5),.274*sin(i*tau/5)
            m.pipe([(-.229,y,z),(-.104,y,z)],.039,GOLD)
    return m


def uniform(m,part,trim,face,name):
    garage = name.startswith("garage")
    second = name.endswith("2")
    suit = "293a61" if garage else "164651"
    cap = ("ffb600" if garage else RED) if not second else ("069690" if garage else "ff9512")
    palette={"13536a":cap,"19838c":cap,"12495c":BLUE,"24aba6":cap,"fc793c":suit,
             "324666":suit,"53739b":"53668b","167681":"693a26","be4227":"46658a"}
    for piece in m.parts:
        for key,color in palette.items():
            if piece.color==rgba(key):
                piece.color=rgba(color)
                break
        if piece.bone=="head":
            piece.vertices=[(x*.88,1.54+(y-1.54)*.873,z*.852) for x,y,z in piece.vertices]
        if piece.bone in ["arm_l","arm_r"]:
            piece.color=rgba(IVORY if garage else "367080")
        if piece.bone in ["hand_l","hand_r"] and not garage:
            piece.color=rgba("484452")
        if piece.bone in ["foot_l","foot_r"]:
            piece.color=rgba("84492c" if piece.color==rgba("693a26") else "462c26")
    if garage and not second:
        for i in range(-4,5):
            face((.067*i,1.578+.011*i*i,.303-.008*i*i),(.107,.099,.098),"632915")
    for s in [-1,1]:
        trim("spine",[(.184*s,1.466,.1),(.156*s,1.222,.217),(.179*s,1.053,.219)],.049,suit)
        part("spine",(.156*s,1.211,.259),(.031,.031,.015),GOLD)
    m.box((0,1.038,.232),(.228,.159,.044),"476381",.014,bone="spine")
    trim("pelvis",[(-.269,.946,.123),(-.291,.747,.133)],.038,STEEL)
    part("pelvis",(-.301,.744,.083),(.083,.127,.097),"673829")


def pack_tools(path):
    # Reuse the static surface packer. UV.x carries the enamel's highlight
    # strength instead of metalness on these opaque pieces. Keep lights separate.
    from pack_static_finishes import StaticModel
    class BayModel(StaticModel):
        def merged_surface(self, primitives):
            surface = super().merged_surface(primitives)
            self.doc["materials"][surface["material"]]["name"] = "BayEnamel"
            return surface

    model = BayModel(path)
    gloss = {"Ceramic": .08, "Paint": .55, "Metal": .91, "Rubber": 0.0}
    for mat in model.doc["materials"]:
        if mat["name"] in gloss:
            mat["pbrMetallicRoughness"]["metallicFactor"] = gloss[mat["name"]]
    model.pack()


def generate(root):
    from characters import north_driver
    folder=root/"assets/models"
    def save(name,m):
        clear_objects()
        bake_occlusion(m.mesh(name.title()),.46,.51)
        path = folder/"architecture"/(name+".glb")
        export(path)
        if name in ("redline_interior", "shop_jack", "impact", "wheel_hub",
                    "garage_interior", "lift_table", "lift_frame", "tester"):
            pack_tools(path)
    for garage,key in ((True,"garage"),(False,"redline")):
        m=Model()
        fascia(m,root,garage,shell(m,garage))
        save(key+"_north",m)
        save(key+"_interior",interior(garage))
        save(key+"_sign",emblem(garage))
        for suffix in ("1","2"):
            clear_objects()
            name=key+"_tech"+suffix
            north_driver(False,name)
            export(folder/"characters"/(name+".glb"))
    for name in ("shop_blind","lift_frame","lift_table","scissor","shop_jack","jack_arm","tester","passed","impact","wheel_hub"):
        save(name,gear(name))
