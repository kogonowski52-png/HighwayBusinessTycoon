"""Northpoint parking terrace and wash. Coordinates local to each plot."""
from math import cos, sin, pi, tau

from kit import Model, clear_objects, export, bake_occlusion, ring_faces
from lakeside import plaque
from overview import trim

SEA = "0e959a"
LAGOON = "085a68"
CREAM = "ffebc5"
GOLD = "ffac14"
NAVY = "243655"
STEEL = "74819b"


def arch(m, x, y, z, width, height, radius, wall, depth, bevel, color, canopy=False):
    # A continuous folded section with radiused shoulders. For the pergola
    # join the two halves to form a hollow frame in the horizontal plane.
    verts, faces = [], []
    def line(inset):
        a = width/2 - radius
        r = radius - inset
        top = height - radius
        left = [(-a-r, 0)] if not canopy else []
        left += [(-a-r*cos(i*pi/20), top+r*sin(i*pi/20)) for i in range(11)]
        arc = left + [(-u, v) for u, v in reversed(left)]
        return arc + [(u, -v) for u, v in reversed(arc)] if canopy else arc
    b = bevel
    d = depth/2
    profile = [(b, -d), (wall-b, -d), (wall, -d+b), (wall, d-b),
               (wall-b, d), (b, d), (0, d-b), (0, -d+b)]
    for inset, w in profile:
        path = line(inset)
        for u, v in path:
            verts.append((x+u, y+w, z+v) if canopy else (x+u, y+v, z+w))
    n = len(path)
    for i in range(8):
        for j in range(n if canopy else n-1):
            a, c = n*i, n*((i+1)%8)
            k = (j+1) % n
            faces.append((a+j, a+k, c+k, c+j))
    if not canopy:
        faces.extend([tuple(n*i for i in range(8)), tuple(n*i-1 for i in range(8, 0, -1))])
    if canopy:
        faces = [f[::-1] for f in faces]
    m.add(verts, faces, color, "Paint", True)


def parking():
    m = Model()
    m.custom_box((0, .069, 0), (7.5, .138, 6.11),"c6a689", .42, .031)
    m.custom_box((0, .15, .07), (7.32, .048, 5.84),"595666", .32, .016)
    m.custom_box((0, .151, -2.27), (7.35, .052, 1.53),"d6b49b", .22, .016)
    for i in range(-5, 6):
        m.box((.63*i, .178, -2.29), (.017, .004, 1.42),"a28475", 0)
    for i in range(4):
        x = -2.775 + i*1.87
        m.box((x, .177, .498), (.095, .006, 3.985), CREAM, 0)
        if i == 3:
            break
        x += .935
        m.custom_box((x, .197, -1.36), (.99, .045, .244), NAVY, .055, .012)
        m.box((x, .259, -1.36), (.933, .139, .204), GOLD, .05,"Paint")
        for u in (-.351, .351):
            m.box((x+u, .328, -1.36), (.046, .008, .072), NAVY, 0)
        # Recessed lenses, flush with the road at the entrance.
        m.custom_box((x, .18, 2.44), (.56, .024, .313), NAVY, .154, .008)
    for side in (-1, 1):
        x = 3.268*side
        for y, h, r, color in [(.29, .25, .24, LAGOON), (.44, .082, .213, GOLD),
                               (1.42, 1.908, .137, CREAM), (2.36, .18, .173, LAGOON)]:
            m.pipe([(x, y-h/2, -2.404), (x, y+h/2, -2.404)], r, color,"Paint", 18)
        m.pipe([(x, 1.944, -2.402), (x-side*.099, 2.159, -2.402),
                (x-side*.39, 2.389, -2.402)], .085, CREAM, sides=10)
    arch(m, 0, 2.486, -2.392, 7.25, .81, .596, .292, .353, .067, SEA, True)
    arch(m, 0, 2.353, -2.392, 7.095, .736, .52, .153, .102, .029, GOLD, True)
    for j in range(-8, 9):
        m.box((j*.362, 2.524, -2.392), (.144, .163, 1.125), CREAM, .051,"Paint")
    # Roadside P in relief.
    for y, h, r, color in [(.205, .4, .164, NAVY), (.455, .1, .152, GOLD), (1.129, 1.33, .088, NAVY)]:
        m.pipe([(-3.65, y-h/2, 1.943), (-3.65, y+h/2, 1.943)], r, color,"Paint", 14)
    plaque(m, (-3.65, 1.76, 1.963), (1.068, 1.153, .203), CREAM, .198, .044)
    plaque(m, (-3.65, 1.76, 2.069), (.966, 1.043, .061),"143f79", .143, .019,"Paint")
    path = [(-.171, -.334), (-.171, .328), (.054, .328)]
    path += [(.055+.19*cos(a*pi/12), .135+.193*sin(a*pi/12)) for a in range(6, -7, -1)]
    path.append((-.17, -.058))
    m.pipe([(-3.65+u, 1.76+v, 2.111) for u, v in path], .068,"fff9eb", sides=10)
    # Ticket terminal, towards the footpath end (-.15,-1.53).
    terminal = len(m.parts)
    x = -.743
    m.custom_box((x, .247, -2.33), (.865, .152, .713),"ab651d", .127, .037)
    m.custom_box((x, .361, -2.33), (.855, .184, .692), GOLD, .142, .042,"Paint")
    m.custom_box((x, .938, -2.33), (.733, 1.12, .562), CREAM, .108, .042)
    plaque(m, (x, 1.589, -2.342), (.841, .398, .692), GOLD, .189, .056,"Paint")
    plaque(m, (x, 1.237, -2.03), (.553, .444, .108), NAVY, .073, .031)
    plaque(m, (x, .812, -2.037), (.384, .143, .087),"c59d76", .051, .022)
    m.box((x, .835, -1.988), (.264, .047, .034), NAVY, .008)
    # Bring the front edge of the screen within reach of the left hand.
    for part in m.parts[terminal:]:
        part.vertices = [(a, b, c+.17) for a, b, c in part.vertices]
    return m


def wash():
    m = Model()
    # Leave the east side flush with the forecourt for the offset second stop.
    m.custom_box((0, .127, -.413), (5.926, .255, 5.204),"828192", .28, .042)
    m.custom_box((0, .255, -.326), (4.669, .014, 4.87),"566679", .145, .005)
    m.box((0, .131, 2.578), (2.316, .056, 1.12),"797b8d", 0)
    part = m.parts[-1]
    part.vertices = [(x, y-(z-2.578)*.255, z) for x, y, z in part.vertices]
    for x in (-1.035, 1.035):
        m.box((x, .294, .012), (.087, .071, 3.53), GOLD, .024,"Paint")
    m.box((0, 1.58, -2.799), (5.462, 2.847, .234), LAGOON, .077)
    for side in (-1, 1):
        x = side*2.613
        m.box((x, 1.573, -.559), (.63, 2.765, 4.466), CREAM, .113)
        m.box((x, .663, -.594), (.655, .843, 4.443), SEA, .073,"Paint")
        m.box((x, 1.648, -.55), (.69, 1.228, 2.74), NAVY, .076)
        for i in range(3):
            for j in range(2):
                m.box((x, 1.389+j*.54, -1.39+i*.837), (.723, .467, .75),"456780", .041,"Tint")
        m.box((x, 2.619, -.55), (.741, .109, 4.557), GOLD, .034,"Paint")
        m.box((x, .34, 1.837), (.821, .537, .758), NAVY, .072,"Paint")
        for z in (-2.425, 1.363):
            m.pipe([(side*2.982, .29, z), (side*2.982, 2.601, z)], .064, NAVY,"Metal")
    m.custom_box((0, 2.922, -.476), (5.962, .584, 4.898), SEA, .376, .128,"Paint")
    for x in (-2.08, -1.31, -.54, .23, 1, 1.77):
        m.box((x, 3.215, -.569), (.037, .034, 4.092),"58bfbd", .014)
    arch(m, 0, .285, 1.751, 5.978, 2.947, .834, .671, .772, .103, SEA)
    arch(m, 0, .262, 2.116, 5.013, 2.484, .645, .176, .142, .039, GOLD)
    arch(m, 0, .26, 2.111, 4.802, 2.377, .559, .162, .213, .043, CREAM)
    # Intake with dark stacked louvres.
    m.custom_box((.32, 3.287, -1.775), (1.535, .156, 1.11), NAVY, .121, .043)
    plaque(m, (.32, 3.549, -1.791), (1.32, .51, .814), CREAM, .221, .067)
    for i in range(3):
        m.box((.32, 3.436+i*.085, -1.378), (1.013-i*.043, .049, .051), NAVY, .017)
    # Droplet enamel and tiny glints.
    plaque(m, (0, 3.011, 2.132), (1.323, 1.059, .294), GOLD, .354, .058,"Paint")
    plaque(m, (0, 3.011, 2.273), (1.147, .913, .119), CREAM, .31, .03)
    points = []
    for h, r in [(-.332, .025), (-.311, .123), (-.24, .207), (-.135, .24), (-.023, .21), (.152, .109), (.36, .009)]:
        points += [(r*cos(a*tau/24), 3.011+h, 2.342+.535*r*sin(a*tau/24)) for a in range(24)]
    m.add(points, ring_faces(24, 7, True)[0],"007be8","Paint", True)
    m.orb((-.112, 2.973, 2.441), (.045, .064, .021),"99faff", 10, 6)
    m.orb((-.059, 3.068, 2.42), (.023, .026, .014),"ffffff", 8, 5)
    # Cleaner headroom below the intake, preserving the rounded shoulders.
    for part in m.parts:
        part.vertices = [(x, y+.78*min(1, max(0, (y-.75)/1.2)), z) for x, y, z in part.vertices]
    for side in (-1, 1):
        m.box((1.473*side, 3.349, .699), (.704, .157, 2.447), NAVY, .051,"Metal")
    m.pipe([(-1.981, 3.131, 2.011), (1.981, 3.131, 2.011)], .046, NAVY,"Metal")
    for x in (-.701, 0, .701):
        m.pipe([(x, 3.135, 2.011), (x, 2.855, 2.011)], [.046, .097], STEEL,"Metal", 14)
        m.pipe([(x, 2.92, 2.011), (x, 2.869, 2.011)], .099, GOLD,"Paint", 14)
    # Lenses and the second spray bar. No structure in the reversing lane.
    for x in (-2.686, 2.686):
        plaque(m, (x, 1.736, 2.142), (.333, .618, .191), NAVY, .154, .037)
    m.box((0, .028, 3.22), (2.914, .033, .345),"18253e", .012)
    for i in range(-19, 20):
        m.box((i*.074, .05, 3.22), (.031, .012, .324), STEEL, 0)
    m.pipe([(3.139, .032, 3.637), (3.139, 2.187, 3.637)], .106, SEA,"Paint", 14)
    m.pipe([(3.139, .032, 3.637), (3.139, .327, 3.637)], .172, NAVY,"Metal")
    m.pipe([(3.139, 2.142, 3.015), (3.139, 2.142, 4.263)], .073, STEEL,"Metal")
    for z in (3.067, 3.637, 4.207):
        m.pipe([(3.139, 2.142, z), (2.982, 2.142, z)], [.068, .097], GOLD,"Paint", 12)
    return m


def roller():
    m = Model()
    m.pipe([(0, -.912, 0), (0, 1.49, 0)], .122, STEEL,"Metal", 14)
    for h in (-.901, .951):
        m.pipe([(0, h-.065, 0), (0, h+.065, 0)], .244, NAVY,"Metal", 16)
    # Layered bias-cut cloth with a fluted hem, separate bands keep their
    # silhouette when rotating in opposite directions.
    n = 64
    for layer in range(8):
        points = []
        for r, y in [(.189, -.144), (.483, -.167), (.61, -.119), (.595, -.048), (.417, .104), (.21, .17)]:
            for j in range(n):
                a = tau*j/n
                pleat = sin(a*16)
                radius = r*(1+.064*pleat+.026*cos(3*a))
                angle = a+y*.69+layer*.34
                height = -.749+layer*.217+y+.094*sin(a+layer*.72)+pleat*.022
                points.append((radius*cos(angle), height, radius*sin(angle)))
        m.add(points, ring_faces(n, 6, True)[0], ("274ab5","66c9ff","212f8d","4595f4")[layer%4],"Ceramic", True)
    for part in m.parts:
        part.vertices = [(x, y*1.21, z) for x, y, z in part.vertices]
    return m


def generate(root):
    for name, model in [("terrace", trim()), ("parking_north", parking()), ("wash_north", wash()), ("wash_silk", roller())]:
        clear_objects()
        obj = model.mesh(name.title())
        if name.endswith("_north"):
            bake_occlusion(obj, .54, .39)
        export(root/"assets/models/architecture"/(name+".glb"))
