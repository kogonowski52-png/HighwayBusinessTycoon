"""Northpoint's lit fascia and six local passenger cars. generate.py -- first_upgrade"""
from math import cos, sin, tau, sqrt

from kit import Model, clear_objects, export, bake_occlusion
from first_customer import oval, loft
from vehicles import CATALOG

JADE, DEEP, PEARL, GOLD = '008b80', '073647', 'fff3cc', 'ff9d16'


def marquee():
    m = Model()
    # Double-sided, bevelled medallion. The face is slightly proud of the canopy.
    def lens(x, y, z, radius, length, colour, lit=False, count=24):
        rings = [(-.55, .81), (-.44, .96), (-.18, 1), (.27, 1), (.44, .89), (.5, .76)]
        m.pipe([(x, y, z + a*length) for a, _ in rings],
               [radius*b for _, b in rings], colour, 'Light' if lit else 'Paint', count)

    # Swept wings with a gold lip, recessed lights and individual lenses.
    for side in (-1, 1):
        for shift, z, r, color in [(0, .04, .308, DEEP), (.015, .096, .277, GOLD),
                                    (.025, .134, .229, JADE)]:
            m.pipe([(side*x, shift+y, z) for x,y in
                    [(.16,0),(.93,-.016),(1.54,.014),(1.92,.063),(2.07,.15)]],
                   [r, r*.98, r*.92, r*.73, r*.32], color, 'Paint', 14)
        for j in range(3):
            x = side*(.79 + .411*j)
            y = .018 if j < 2 else .06
            lens(x, y, .327, .178, .12, DEEP, count=16)
            lens(x, y, .397, .149, .085, 'ffb537', count=16)
            lens(x, y, .432, .111, .078, 'fff7c3', True, 16)
            m.orb((x,y-.241,.101), (.147,.086,.165),'ffda6d',12,6,'Light')
        for h in (0, .145):
            m.pipe([(side*x, y-h, .112) for x,y in
                    [(.31,-.27),(.94,-.31),(1.46,-.226),(1.81,-.15)]],
                   [.077,.079,.062,.015], 'ffbd29', 'Paint', 9)
    lens(0,0,.115,.661,.409,DEEP,count=40)
    lens(0,0,.266,.603,.236,GOLD,count=40)
    lens(0,0,.367,.536,.098,PEARL,True,40)
    lens(0,0,.409,.473,.101,'0b5260',count=40)
    # A lit compass is visible both in daylight and in power saving mode.
    star = [(0,.471),(.115,.111),(.397,0),(.115,-.111),
            (0,-.471),(-.115,-.111),(-.397,0),(-.115,.111)]
    for i, a in enumerate(star):
        b = star[(i+1) % 8]
        m.add([(*a,.476),(*b,.476),(0,0,.60)],[(2,1,0)],
              ['fff896','ff8a08','ffbf10','ff6700'][i%4],'Light')
    m.mesh('Skyline')


def saloon(car):
    # Keep each original wheelbase, shoulder, extent and lamp nodes.
    m = Model()
    h, w, shoulder = car.length*.5, car.half_width, car.shoulder+.08
    wagon = car.kind in ('wagon', 'suv')
    roof = car.roof+.238
    tyres = car.tire
    sections = [(.204,.90,.93),(.26,.967,.971),(.38,.998,.995),
                (shoulder-.245,1,1),(shoulder-.128,.99,.982),
                (shoulder,.959,.933),(shoulder+.056,.888,.821)]
    body = []
    for y, dx, dz in sections:
        ring = []
        for x, _, z in oval(0, y, 0, w*dx, h*dz, .399, 80):
            distance = min(abs(z-axle) for axle in car.axles)
            arch = tyres + sqrt(max(0, (tyres+.037)**2-distance**2)) if distance <= tyres+.037 else .204
            ring.append((x, y + max(0, arch-.204)*max(0, (shoulder-y)/(shoulder-.204)), z))
        body.append(ring)
    loft(m, body, 'ffffff', 'CoachPaint', colors=['90725a','cda580','fff4ea']+['ffffff']*4)
    # The outer cap is shared with the attachment point in vehicle_manager.gd.
    for z, r, color in [(h-.043,.12,DEEP),(h+.007,.089,PEARL),(h+.036,.055,DEEP)]:
        m.orb((.35,.70,-z),(r,r,.057 if r>.1 else .029),color,14,7,'Metal')

    center = (car.cabin_rear+car.cabin_front)*.5
    half = (car.cabin_front-car.cabin_rear)*.5
    glass = [(shoulder-.01,w*.936,half+.14,center),
             (shoulder+.131,w*.907,half+.065,center),
             (roof-.151,w*.839,half-.117,center-.093),
             (roof-.05,w*.795,half-.274,center-.155)]
    loft(m,[oval(0,y,z,x,b,.403,40) for y,x,b,z in glass],'233349','Tint')
    loft(m,[oval(0,y,center-.141,x*w,half-b,.53,40) for y,x,b in
            [(roof-.152,.836,.108),(roof-.065,.842,.128),(roof,.775,.176),
             (roof+.043,.69,.299),(roof+.069,.49,.5)]],
         PEARL if car.key=='pine' else 'ffffff','Paint' if car.key=='pine' else 'CoachPaint')
    if car.key=='pine':
        for z in [-.94, -.44, .06, .48]:
            m.pipe([(-w*.54,roof+.071,z),(w*.54,roof+.071,z)],.032,DEEP,'Metal',8)
        m.box((0,.397,h-.021),(1.29,.223,.201),DEEP,.078,'Metal')
    if car.key=='coast':
        for side in (-1,1):
            m.box((side*w,.593,0),(.051,.199,1.35),'bf682a',.023,'Paint')
            m.pipe([(side*(w+.025),.642,z) for z in (-.62,.62)],.019,PEARL,'Metal',8)
    for s in (-1,1):
        for f in (-.77,-.085,.76):
            m.pipe([(s*x*.955,y,z+b*f) for y,x,b,z in glass], .065,
                   'ffffff' if f != -.085 else DEEP,'CoachPaint' if f != -.085 else 'Metal',9)
        m.pipe([(s*w*.942,shoulder,z) for z in [center-half,center+half]],.028,PEARL,'Metal',8)
        m.orb((w*s,shoulder+.055,car.cabin_front-.215),(.142,.116,.094),'ffffff',12,6,'CoachPaint')
        if wagon:
            m.pipe([(w*s*.54,roof+.043,z) for z in [center-half+.31,center+half-.59]],
                   .039,DEEP,'Metal',8)
        for axle in car.axles:
            for offset, colour, material in [(.012,'1f2030','Metal'),(.066,'ffffff','CoachPaint')]:
                m.pipe([(s*w*.992,tyres+(tyres+offset)*sin(i*tau/32),axle+(tyres+offset)*cos(i*tau/32))
                        for i in range(17)],.042,colour,material,8)
        for z in (center-.84, center+.05):
            m.orb((s*w*.998,shoulder-.112,z),(.035,.035,.113),PEARL,8,4,'Metal')
        m.orb((s*w*.599,shoulder-.216,h*.971),(.2,.183,.111),PEARL,14,7,'Metal')
    m.box((0,.375,h-.035),(.85,.198,.159),DEEP,.071,'Metal')
    m.box((0,.257,h-.01),(1.214,.073,.147),PEARL,.035,'Metal')
    bake_occlusion(m.mesh('Chassis'),.28,.32)
    for name in ['Headlamps','BrakeLamps','IndicatorLeft','IndicatorRight']:
        lamps = Model()
        for s in [-1,1]:
            if name == 'Headlamps':
                lamps.orb((s*w*.599,shoulder-.216,h*.971+.066),(.148,.135,.071),'fff4b1',12,6,'Light')
            elif name == 'BrakeLamps':
                lamps.orb((s*w*.626,shoulder-.216,-h*.968),(.159,.113,.113),'e6220e',12,6,'Light')
            elif (name == 'IndicatorLeft') == (s == 1):
                for end in (-1,1):
                    lamps.orb((s*w*.814,shoulder-.286,h*.91*end),(.076,.056,.086),GOLD,8,5,'Light')
        lamps.mesh(name)


def generate(root):
    folder = root/'assets/models'
    clear_objects()
    marquee()
    export(folder/'architecture/north_marquee.glb')
    for car in CATALOG:
        if car.key in ('regency','trail','meridian','crest','pine','coast'):
            clear_objects()
            saloon(car)
            export(folder/'vehicles'/(car.key+'_north.glb'))
