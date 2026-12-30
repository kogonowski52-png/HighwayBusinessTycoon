"""North-only close-up assets. Run generate.py -- first_customer in Blender."""
from math import sin, cos, pi, tau, sqrt
from random import Random
from kit import Model, bake_occlusion, clear_objects, export, ring_faces

DARK, CREAM, BRIGHT = "273048", "fff0cf", "fffaff"


def signed(x, p):
    return abs(x)**p * (-1 if x < 0 else 1)


def loft(m, rings, color, finish="Ceramic", bone=None, colors=None):
    """Horizontal loops with separate edge rings controlling the profile."""
    verts = [point for ring in rings for point in ring]
    faces, smooth = ring_faces(len(rings[0]), len(rings), True)
    shades = [c for c in colors for _ in rings[0]] if colors else None
    m.add(verts, faces, color, finish, smooth, bone, shades)


def oval(x, y, z, a, b, power=.55, count=48):
    return [(x+a*signed(cos(t*tau/count), power), y,
             z+b*signed(sin(t*tau/count), power)) for t in range(count)]


def compact(m, lamps, car):
    """Two-door shape in the original Sprint envelope, nose along local +Z."""
    brake, left, right, head = lamps
    h, w, wheel = car.length/2, car.half_width, car.tire
    ivory = "ffec9d"
    # The wheel openings are part of the continuous body surface.
    sections = []
    for y, a, b in [(.192,.94,.922),(.215,.98,.957),(.263,1,.984),(.39,1,.993),
                     (.515,1,.988),(.641,.994,.978),(.723,.981,.956),
                     (.78,.96,.93),(.84,.924,.86),(.883,.862,.72),(.894,.76,.62)]:
        row=[]
        for x,_,z in oval(0,0,0,w*a,h*b,.36,112):
            dist=min(abs(z-p) for p in car.axles)
            cut=wheel + sqrt(max(0,(wheel+.046)**2-dist**2)) if dist<=wheel+.046 else .192
            elevation=y+max(0,cut-.192)*max(0,(.72-y)/.528)
            nose=max(0,z-.82)
            row.append((x,elevation-.23*nose*nose,z))
        sections.append(row)
    loft(m, sections, BRIGHT, "CoachPaint",
         colors=["938589","cca681","f6c691","fff5df"]+["ffffff"]*7)
    # A single curved glass canopy, with distinct seals on all four pillars.
    glazing=[(.813,.639,1.173,-.145),(.88,.637,1.16,-.15),(.986,.622,1.119,-.161),
             (1.20,.603,1.002,-.19),(1.39,.568,.866,-.198),
             (1.49,.527,.74,-.191),(1.536,.455,.659,-.2)]
    loft(m,[oval(0,y,z,x,b,.415,64) for y,x,b,z in glazing],DARK,"Tint",
         colors=["111931","172237","173651","285175","4986aa","a1d9e7","bbecfc"])
    loft(m,[oval(0,y,-.195,x,b,.53) for y,x,b in
         [(1.412,.538,.827),(1.45,.562,.813),(1.51,.534,.752),
          (1.572,.46,.66),(1.606,.33,.51),(1.618,.12,.17)]],"ffffff","CoachPaint")
    for s, signal in [(1,left),(-1,right)]:
        for fraction in [-.79,.766]:
            path = [(s*x*(1-abs(fraction)**(2/.415))**(.415/2),y,z+fraction*b)
                    for y,x,b,z in glazing[:-1]]
            m.pipe(path,.062,"ffffff","CoachPaint",12)
        m.pipe([(s*(x+.002),y,z-.239*b) for y,x,b,z in glazing[:-2]] + [(s*.534,1.437,-.39)],.036,DARK,"Rubber",10)
        m.pipe([(s*x,.858,z) for x,z in [(.574,-1.187),(.635,-.91),(.646,-.36),(.651,.47),(.61,.849)]],
               .023,"ffedc5","Metal")
        m.pipe([(s*(x+.009),y,z+.67*b) for y,x,b,z in glazing[1:5]],.013,"aed9e4","Tint",7)
        for axle in car.axles:
            # Raised fender lip. The inner black reveal clears the rotating tire.
            for rad,dx,r,c,mat in [(.329,.673,.026,"292036","Rubber"),(.368,.668,.036,"ffffff","CoachPaint")]:
                path=[]
                for j in range(25):
                    t=-.19 + j*(pi+.38)/24
                    z=axle+rad*cos(t)
                    path.append((s*(dx-.14*max(0,abs(z)-.99)),wheel+rad*sin(t),z))
                m.pipe(path,r,c,mat,9)
        m.pipe([(s*.673,.26,-.57),(s*.692,.231,0),(s*.673,.26,.57)],.027,ivory,"Metal",9)
        m.pipe([(s*.668,.82,-.445),(s*.694,.51,-.477),(s*.686,.324,-.438),
                (s*.69,.301,-.36),(s*.693,.301,.44)],.009,"a76623","Ceramic",6)
        m.orb((s*.689,.702,-.265),(.026,.046,.138),"ad671a",12,6)
        m.orb((s*.701,.713,-.265),(.034,.033,.116),CREAM,12,6,"Metal")
        m.pipe([(s*.593,.898,.636),(s*.735,.945,.596)],.042,DARK)
        m.orb((s*.761,.985,.594),(.113,.097,.083),"ffffff",16,9,"CoachPaint")
        m.orb((s*.767,.991,.556),(.099,.083,.061),DARK,14,8)
        # Recessed headlights and sidemarkers remain independent animated nodes.
        for r,z,c,mat in [(.19,1.339,"d87a23","Ceramic"),(.17,1.358,CREAM,"Metal"),
                           (.15,1.369,"eff3ff","Metal")]:
            m.orb((s*.445,.64,z+.034),(r,r,.095),c,20,11,mat,yaw=.33*s)
        head.orb((s*.452,.649,1.471),(.133,.134,.048),"fff7d2",20,10,"Light",yaw=.26*s)
        m.orb((s*.476,.344,1.422),(.076,.076,.056),CREAM,12,8)
        signal.orb((s*.612,.554,1.219),(.052,.064,.109),"ff880b",12,7)
        m.orb((s*.507,.676,-1.36),(.135,.139,.108),DARK,14,7)
        brake.orb((s*.518,.688,-1.405),(.107,.108,.085),"e72d33",14,8)
        signal.orb((s*.543,.554,-1.376),(.079,.042,.063),"ff9721",10,6)
    for s in (-1,1):
        m.orb((0,.365,s*1.471),(.421,.14,.084),"fad686",24,10,"Metal")
        m.orb((0,.368,s*1.49),(.372,.103,.08),"1b2334",24,10,"Rubber")
        m.pipe([(-.32,.37,s*1.550),(0,.37,s*1.571),(.32,.37,s*1.550)],.016,"47556b")
    m.pipe([(-.276,.61,1.492),(0,.61,1.53),(.276,.61,1.492)],.031,CREAM,"Metal")
    m.orb((0,.611,1.524),(.088,.09,.04),CREAM,16,8,"Metal")
    m.orb((0,.611,1.555),(.06,.062,.025),"174463",16,8)
    # Filler on the rear quarter, world (2.26, .76, 2.90) in the first bay.
    m.orb((.35,.76,-1.393),(.124,.127,.073),DARK,18,8)
    m.orb((.35,.76,-1.445),(.09,.091,.031),"bfc6c3",16,8,"Metal")
    m.orb((.35,.76,-1.469),(.059,.061,.022),"231d2b",16,8)


def hub():
    m=Model()
    m.pipe([(x,0,0) for x in [-.36,-.35,-.3,-.24,-.16,.16,.24,.3,.35,.36]],
           [.68,.815,.939,.98,1,1,.98,.939,.815,.68],"302636","Rubber",36)
    for s in (-1,1):
        m.pipe([(s*x,0,0) for x in [.32,.366,.383,.412,.426,.435]],
               [.75,.732,.701,.676,.6,.48],"ede6ce","Metal",32)
        m.pipe([(s*.433,0,0),(s*.447,0,0)],.482,"685444","Rubber",28)
        m.orb((s*.446,0,0),(.129,.405,.405),"dce0dd",16,8,"Metal")
        for i in range(6):
            a=i*pi/3
            m.orb((s*.46,.538*cos(a),.538*sin(a)),(.04,.063,.063),"584f51",6,4)
    return m


def generate(root):
    from vehicles import CATALOG, create_car_model
    from characters import north_driver
    from northpoint import generate as station
    output=root/"assets/models"
    clear_objects()
    create_car_model(next(c for c in CATALOG if c.key=="sprint"), north_close=True)
    export(output/"vehicles/sprint_north.glb")
    clear_objects()
    hub().mesh("Wheel")
    export(output/"vehicles/wheel_north.glb")
    clear_objects()
    north_driver()
    export(output/"characters/driver_north.glb")
    clear_objects()
    bake_occlusion(booth().mesh("Cabinet"),.23,.25)
    export(output/"architecture/north_booth.glb")
    station(root)
    garden(output)


def garden(output):
    """Layered whorls on a single pine mesh, plus two low planting modules."""
    rng=Random(415)
    clear_objects()
    m=Model()
    m.pipe([(0,0,0),(0,.5,0),(.05,2,0)],[.115,.091,.03],"854827")
    for level in range(5):
        h=.36+level*.38
        r=.87-level*.123
        layers=[]
        for dy,wide in [(0,.68),(.07,1),(.17,.95),(.41,.70),(.75,.28),(.93,.018)]:
            row=[]
            for j in range(40):
                t=j*tau/40
                wave=cos(8*t+level*1.9)
                size=r*wide*(1+.1*wave+.045*sin(t*3))
                y=h+dy-(.085*wave+.045*sin(3*t))*wide
                row.append((size*cos(t)+.018*level,y,size*sin(t)))
            layers.append(row)
        loft(m,layers,"357855",colors=["123e38","21734a","449139","6cb83a","93c948","abda58"])
    m.mesh("Fir")
    export(output/"landscape/north_fir.glb")
    clear_objects()
    m=Model()
    for i in range(9):
        x,z=rng.uniform(-.52,.52),rng.uniform(-.245,.245)
        radius=rng.uniform(.15,.295)
        m.orb((x,.115,z),(radius,radius*1.1,radius),rng.choice(["398544","539f36","7ebc39"]),8,5,irregular=.19)
    for i in range(17):
        a,b=rng.uniform(-.52,.52),rng.uniform(-.27,.27)
        m.orb((a,.302,b),(.066,.14,.08),rng.choice(["99cc3a","60ad39","498633"]),5,3,yaw=a*8)
    m.mesh("Thicket")
    export(output/"landscape/north_heath.glb")
    clear_objects()
    m=Model()
    for j in range(5):
        x,z=.19*cos(j*2.7),.135*sin(j*2.7)
        y=rng.uniform(.125,.24)
        m.orb((x,.085,z),(.165,.133,.154),"559a39",7,4,irregular=.13)
        tint=CREAM if j%3 else "ff9432"
        for k in range(5):
            t=k*tau/5
            m.orb((x+.055*cos(t),y+.066+.015*sin(t),z+.055*sin(t)),(.044,.045,.045),tint,5,3)
        m.orb((x,y+.093,z+.017),(.036,.039,.037),"ffc323",5,3)
    m.mesh("Flower")
    export(output/"landscape/north_blossom.glb")


def booth():
    """Back wall of the first shelter. A display case, not an operating market."""
    m=Model()
    jade, deep, sand = "087f7a","134456","ffe2ad"
    m.custom_box((0,.135,0),(2.28,.27,1.53),"54596a",.19,.049)
    m.custom_box((0,1.395,0),(2.13,2.4,1.44),sand,.187,.055)
    for i in range(3):
        m.custom_box((0,.33+i*.123,0),(2.158,.095,1.475),"d6985b",.16,.015)
    m.custom_box((0,2.534,0),(2.37,.216,1.713),CREAM,.23,.058)
    m.custom_box((0,2.677,0),(2.285,.139,1.655),jade,.22,.043)
    m.box((0,1.51,.713),(1.83,1.43,.125),jade,.06)
    m.box((0,1.51,.758),(1.654,1.287,.073),deep,.034)
    m.box((-1.056,1.5,0),(.098,1.42,1.188),jade,.04)
    m.box((-1.092,1.5,0),(.054,1.267,1.022),deep,.021)
    for j in range(3):
        y=.951+j*.393
        m.box((0,y+.151,.798),(1.56,.339,.016),["a2502e","d27e30","ffac43"][j],.004)
        m.box((-1.126,y+.15,0),(.018,.335,.952),"df7a32",.006)
        for i in range(7):
            h=.119+.032*((i+j)%3)
            c=["fff3b7","ff9637","a8d7ce","fff7dc"][(i+2*j)%4]
            m.box((-.69+i*.222,y+h*.5,.833),(.14,h,.062),c,.018)
        m.box((0,y,.82),(1.647,.036,.13),"875028",.012)
        m.box((-1.135,y,0),(.061,.036,1.014),sand,.011)
        m.box((0,y+.311,.83),(1.568,.042,.034),"ffce74",.008,"Light")
    m.box((0,1.511,.868),(.061,1.294,.054),deep,.014)
    m.box((0,.836,.798),(1.895,.108,.26),jade,.024)
    m.box((-1.14,1.51,0),(.036,1.282,.06),deep,.008)
    return m
