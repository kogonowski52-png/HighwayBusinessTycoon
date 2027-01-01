"""Eight original uniforms and a shared low-cost articulated skeleton."""
from dataclasses import dataclass
from math import cos, sin, tau

import bpy
from kit import Model, bake_occlusion, clear_objects, export, orientation, ring_faces


@dataclass(frozen=True)
class Outfit:
    key: str
    skin: str
    hair: str
    top: str
    inset: str
    pants: str
    hat: str = ""
    apron: str = ""
    reflective: bool = False
    hair_style: str = ""
    accessory: str = ""


ROLES = [
    Outfit("customer", "de9c74", "694632", "d8a259", "f2d9a4", "647b56", hair_style="bob"),
    Outfit("driver", "b87956", "493d2f", "ff721e", "fff0ca", "ec5817", "008479"),
    Outfit("cashier", "b47857", "47332a", "6ea99a", "d2e0be", "4c6259", apron="346e64", hair_style="bun", accessory="earrings"),
    Outfit("mechanic", "d09975", "69442d", "446b74", "e6bb68", "344b54", "305260", reflective=True),
    Outfit("attendant", "7f503b", "343034", "008a81", "ffdc76", "18345a", "ef6c20", reflective=True),
    Outfit("wash_worker", "ddb194", "78543b", "739fa9", "e2cfab", "354f58", "e7bb7b", apron="3a7f82"),
    Outfit("server", "a16950", "4b362c", "f1e0ba", "8a5440", "526860", apron="b7644c", hair_style="curl"),
    Outfit("manager", "deab88", "716054", "746b83", "f2deb1", "465363"),
]


DIRECTORS = [
    Outfit("ada", "c89974", "804e39", "517b92", "f3d29c", "4c5d71"),
    Outfit("iga", "945f48", "453735", "ab605b", "f7d7a7", "704d59", hat="b96860"),
    Outfit("maks", "c58b65", "373c3a", "677c59", "d8deb4", "374f52"),
    Outfit("mira", "daa780", "563b36", "a88745", "f4d1a8", "626067", hat="a17a57"),
    Outfit("leon", "aa7359", "564945", "715b80", "e7ccaf", "445766"),
]

NEW_DIRECTORS = [
    Outfit("nina", "bd8664", "4d322c", "ad684a", "f1c771", "705756", hair_style="bob", accessory="earrings"),
    Outfit("tom", "aa785b", "2e3535", "4b8484", "bce4d1", "42535d", hat="557c8a", accessory="glasses"),
    Outfit("zofia", "dba587", "7d503f", "7d6497", "f5cfa7", "4e5272", hair_style="curl", accessory="earrings"),
    Outfit("arun", "9b624a", "2f3330", "a47849", "eedb9b", "514554", hair_style="fade", accessory="beard"),
    Outfit("lena", "bd7c60", "50362b", "96605d", "f5d6a7", "455f5d", hair_style="bun", accessory="earrings"),
    Outfit("ben", "deb694", "8e6951", "61767b", "eda65e", "414b51", hat="c08350", accessory="beard"),
    Outfit("olu", "86523d", "2b3030", "40756e", "bce3ad", "474c56", hair_style="fade", accessory="glasses"),
    Outfit("alina", "d6a984", "523f4d", "6f626e", "edcc80", "505365", hair_style="bob", accessory="glasses"),
    Outfit("vera", "cc9877", "a7927c", "586e9a", "efac77", "454c63", hair_style="bun", accessory="earrings"),
    Outfit("jo", "ad7551", "442f3c", "a35c65", "edc481", "45435a", hair_style="wrap", accessory="glasses"),
]

CLEANER = Outfit("cleaner", "af7b56", "543b33", "618275", "efd78d", "4b6064", "989858", apron="486b64", reflective=True)

SUPPORT = {
    "pelvis": ((0, .968, 0), None),
    "spine": ((0, 1.055, 0), "pelvis"),
    "head": ((0, 1.55, .01), "spine"),
}
for suffix, side in (("l", 1), ("r", -1)):
    SUPPORT.update({
        f"arm_{suffix}": ((side * .252, 1.39, .00), "spine"),
        f"elbow_{suffix}": ((side * .309, 1.179, .015), f"arm_{suffix}"),
        f"hand_{suffix}": ((side * .321, .989, .045), f"elbow_{suffix}"),
        f"leg_{suffix}": ((side * .133, .965, 0), "pelvis"),
        f"knee_{suffix}": ((side * .145, .523, .030), f"leg_{suffix}"),
        f"foot_{suffix}": ((side * .153, .169, .006), f"knee_{suffix}"),
    })


def create_rig():
    armature = bpy.data.armatures.new("Biped")
    rig = bpy.data.objects.new("Biped", armature)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (pivot, parent) in SUPPORT.items():
        bone = armature.edit_bones.new(name)
        bone.head = orientation(pivot)
        bone.tail = orientation((pivot[0], pivot[1] + .12, pivot[2]))
        if parent:
            bone.parent = armature.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig


def body_profile(model, levels, tint, bone, count=16):
    points = []
    for y, width, depth, front in levels:
        for i in range(count):
            a = i * tau / count
            points.append((cos(a)*width, y, front + sin(a)*depth))
    faces, flags = ring_faces(count, len(levels), caps=True)
    model.add(points, faces, tint, smooth=flags, bone=bone)


def field_uniform(model, role):
    ink = "38505a" if role.key != "server" else "7a5346"
    if role.key in ("cashier", "server", "wash_worker", "attendant", "mechanic", "driver", "cleaner"):
        # Two-color ID badge, reusable piping and closure details bonded to the torso.
        model.box((.126,1.353,.166),(.123,.090,.038), ink, .023,"Paint",bone="spine")
        model.box((.139,1.356,.189),(.060,.034,.008),"e6c987",.005,"Paint",bone="spine")
        model.orb((.093,1.352,.193),(.015,.019,.009),"dba981",8,5,bone="spine")
        for side in [-1,1]:
            model.pipe([(side*.121,1.445,.090),(side*.198,1.416,.134),
                        (side*.235,1.369,.107)],.013,role.inset,bone="spine",sides=6)
    if role.key == "mechanic":
        for j in range(3):
            at = -.169+j*.043
            model.pipe([(at,1.103,.190),(at,1.212+.019*(j%2),.189)],.015,"abb8a9","Metal",7,bone="spine")
        model.box((-.121,1.122,.181),(.156,.104,.052),"ad7549",.014,bone="spine")
    if role.key in ("manager", "driver", "customer"):
        shade = "e3ae68" if role.key == "customer" else role.inset
        model.pipe([(-.125,1.476,.058),(-.068,1.380,.168),(0,1.337,.190),
                    (.068,1.380,.168),(.125,1.476,.058)],.025,shade,bone="spine",sides=7)
        model.box((0,1.29,.193),(.077,.111,.029),ink,.014,"Paint",bone="spine")
        model.box((0,1.29,.211),(.053,.067,.006),"bed7c6",.007,"Paint",bone="spine")


def actor(role):
    model = Model()
    shirt, lining = role.top, role.inset
    skin, hair = role.skin, role.hair
    pants = role.pants
    shoes, eye, whites = "293f43", "293434", "efe1c7"

    model.orb((0, .998, 0), (.222, .154, .119), pants, 13, 8, bone="pelvis")
    model.box((0, 1.012, .006), (.408, .091, .23), shoes, .045, "Rubber", bone="pelvis")
    volume = 1.07 if role.key in ("mechanic","driver","manager") else .91 if role.apron else 1.0
    body_profile(model, [(y,x*volume,z,front) for y,x,z,front in [
        (1.00,.186,.119,-.006),(1.051,.198,.132,.005),(1.13,.205,.125,.007),
        (1.25,.221,.150,.004),(1.373,.252,.146,-.005),(1.43,.225,.123,-.009),
        (1.490,.122,.075,.013)]],shirt,"spine")
    model.orb((0, 1.481, .015), (.096, .101, .093), skin, 12, 8, bone="head")
    for side in [-1, 1]:
        model.box((side * .093, 1.458, .103), (.111, .085, .084), lining, .032, "Paint",
                  yaw=side * -.20, bone="spine")
    model.box((.001, 1.260, .163), (.020, .304, .021), lining, .009, bone="spine")
    model.box((.119, 1.341, .163), (.088, .058, .030), lining, .016, "Paint", bone="spine")
    for i in range(3):
        model.orb((.001, 1.18 + i * .083, .178), (.012, .012, .009), shoes, 8, 5, bone="spine")
    if role.apron:
        model.custom_box((0, 1.19, .142), (.333, .42, .075), role.apron, .037, .022)
        model.parts[-1].bone = "spine"
        model.box((0, 1.083, .186), (.183, .122, .028), role.apron, .014, "Paint", bone="spine")
        model.box((0, 1.128, .205), (.171, .018, .019), lining, .008, bone="spine")
        for side in [-1, 1]:
            model.pipe([(side * .122, 1.357, .182), (side * .115, 1.462, .033),
                        (side * .122, 1.388, -.103)], .021, role.apron, bone="spine", sides=7)
    if role.key == "manager" or role in DIRECTORS + NEW_DIRECTORS:
        for side in [-1, 1]:
            model.pipe([(side * .076, 1.461, .126), (side * .099, 1.368, .173),
                        (side * .056, 1.267, .177)], .027, lining, bone="spine", sides=8)
    if role.reflective:
        for side in [-1, 1]:
            model.box((side * .151, 1.277, .141), (.050, .329, .034), lining, .009,
                      "Paint", yaw=side * .2, bone="spine")

    if role.key in ("customer", "driver"):
        # A rounded day pack with a separate gusset and the straps over the shoulders.
        model.custom_box((-.042, 1.29, -.192), (.325, .362, .168), "546c64" if role.key == "driver" else "ba8150", .125, .047)
        model.parts[-1].bone = "spine"
        model.box((-.045, 1.19, -.282), (.24, .168, .058), "849682" if role.key == "driver" else "d5a564", .061, bone="spine")
        for side in [-1, 1]:
            model.pipe([(side * .155, 1.100, -.099), (side * .195, 1.33, .144),
                        (side * .173, 1.474, .017), (side * .139, 1.426, -.222)],
                       .027, "4a6359", "Rubber", sides=8, bone="spine")
    if role.key in ("mechanic", "attendant", "wash_worker"):
        model.box((.183, 1.042, .173), (.14, .152, .108), "5b655a", .025, "Rubber", bone="pelvis")
        model.box((.183, 1.115, .204), (.125, .047, .049), lining, .014, bone="pelvis")
        model.box((-.13, 1.27, .185), (.13, .108, .065), shirt, .018, bone="spine")
        model.box((-.13, 1.301, .221), (.114, .031, .023), lining, .009, "Paint", bone="spine")

    jaw = .15 if role.apron or role.hair_style in ("bob","bun") else .174
    body_profile(model, [(1.51,.082,.080,.053),(1.55,jaw*.86,.111,.059),
        (1.611,jaw,.128,.058),(1.683,.193,.155,.039),(1.737,.200,.143,.028),
        (1.795,.193,.126,.013),(1.867,.166,.113,.004),(1.907,.071,.061,.0)], skin,"head",20)
    model.orb((0, 1.689, .178), (.053, .047, .058), skin, 12, 8, bone="head")
    model.pipe([(-.054, 1.616, .176), (-.026, 1.607, .189), (.023, 1.606, .190), (.058, 1.621, .172)],
               .011, "845047" if role.skin != "7f503b" else "603f31", bone="head", sides=7)
    for side in [-1, 1]:
        model.orb((side * .185, 1.667, .022), (.047, .070, .047), skin, 11, 7, bone="head")
        model.orb((side * .208, 1.666, .053), (.021, .031, .017), "9d6451", 9, 6, bone="head")
        model.orb((side * .081, 1.723, .165), (.049, .032, .025), whites, 11, 7, bone="head")
        model.orb((side * .076, 1.722, .186), (.024, .027, .013), eye, 10, 7, "Paint", bone="head")
        model.orb((side * .074 + .007, 1.732, .197), (.008, .008, .005), whites, 8, 5, bone="head")
        model.pipe([(side * .044, 1.737, .187), (side * .081, 1.751, .187),
                    (side * .120, 1.737, .176)], .007, hair, bone="head", sides=6)
        model.pipe([(side * .039, 1.772, .170), (side * .084, 1.782, .166),
                    (side * .127, 1.768, .146)], .011, hair, bone="head", sides=7)
    model.orb((-.006, 1.736, -.048), (.198, .129 if role.hat else .195, .149), hair,
              17, 11, bone="head", irregular=.045)
    if not role.hat and role.hair_style not in ("fade", "wrap"):
        model.orb((0, 1.848, .034), (.179, .100, .130), hair, 16, 9, bone="head", irregular=.07)
        for x, y, width, angle in [(-.078, 1.828, .122, .52), (.068, 1.850, .092, -.34)]:
            model.orb((x, y, .075), (width, .090, .112), hair, 13, 8,
                      bone="head", yaw=angle, irregular=.075)
    if role.key in ("customer", "cashier", "server", "ada", "iga"):
        model.orb((.123, 1.708, -.103), (.117, .149, .129), hair, 13, 9, bone="head", irregular=.12)
        model.orb((.144, 1.580, -.121), (.077, .083, .078), hair, 12, 8, bone="head")
    if role.hair_style == "bob":
        for side in [-1, 1]:
            model.orb((side * .176, 1.683, -.032), (.085, .168, .125), hair, 14, 10, bone="head", yaw=side * .34)
    if role.hair_style == "curl":
        for i, (x, height) in enumerate([(-.147, 1.85), (-.081, 1.925), (.011, 1.953), (.098, 1.929), (.16, 1.86)]):
            model.orb((x, height, .015 - .012 * i), (.103, .087, .115), hair, 13, 8, bone="head", irregular=.12)
    if role.hair_style == "bun":
        model.orb((-.03, 1.962, -.090), (.117, .103, .121), hair, 15, 9, bone="head", irregular=.08)
        model.orb((-.028, 1.913, -.093), (.124, .031, .120), lining, 12, 7, bone="head")
    if role.hair_style == "fade":
        model.orb((0, 1.868, .029), (.174, .060, .132), hair, 15, 9, bone="head", irregular=.052)
    if role.hair_style == "wrap":
        model.orb((-.039, 1.854, -.008), (.220, .105, .187), lining, 17, 10, bone="head", yaw=.22)
        model.orb((.116, 1.923, -.034), (.110, .095, .100), shirt, 14, 9, bone="head", irregular=.065)
    if role.accessory == "earrings":
        for side in [-1, 1]:
            model.orb((side * .198, 1.646, .087), (.024, .023, .022), lining, 10, 7, "Metal", bone="head")
    if role.hat:
        model.orb((0, 1.851, -.011), (.222, .126, .187), role.hat, 17, 10, bone="head")
        if role.key == "wash_worker":
            model.orb((0, 1.952, -.024), (.059, .057, .056), lining, 12, 7, bone="head")
            model.orb((0, 1.825, -.008), (.225, .043, .184), lining, 17, 8, bone="head")
        else:
            model.orb((0, 1.821, .162), (.176, .021, .112), role.hat, 15, 8, bone="head")
            model.box((0, 1.882, .177), (.089, .051, .018), lining, .010, "Paint", bone="head")
    if role.key in ("manager", "ada", "maks", "leon") or role.accessory == "glasses":
        for side in [-1, 1]:
            x = side * .084
            rim = [(x + dx, 1.729 + dy, .204) for dx, dy in [(-.056, -.026), (.056, -.026),
                    (.064, .013), (.049, .032), (-.049, .032), (-.064, .013), (-.056, -.026)]]
            model.pipe(rim, .009, hair, sides=7, bone="head")
            model.pipe([(x + side * .057, 1.740, .199), (side * .201, 1.748, .056)],
                       .009, hair, sides=7, bone="head")
        model.box((0, 1.728, .195), (.059, .019, .026), hair, .005, "Metal", bone="head")
    if role.key == "mechanic" or role.accessory == "beard":
        model.orb((0, 1.58, .089), (.134, .066, .101), hair, 13, 8, bone="head")

    field_uniform(model, role)
    for suffix, side in (("l", 1), ("r", -1)):
        arm, elbow, hand = (f"{part}_{suffix}" for part in ("arm", "elbow", "hand"))
        leg, knee, foot = (f"{part}_{suffix}" for part in ("leg", "knee", "foot"))
        model.orb((side * .258, 1.382, .001), (.101, .108, .102), shirt, 12, 8, bone=arm)
        model.pipe([(side * .254, 1.385, 0), (side * .285, 1.285, .013),
                    (side * .309, 1.189, .02)], [.095, .082, .072], shirt, bone=arm, sides=11)
        model.orb((side * .310, 1.180, .015), (.074, .076, .071), shirt, 12, 8, bone=elbow)
        cover = shirt if role.key in ("driver", "mechanic", "wash_worker", "manager") else skin
        model.pipe([(side * .310, 1.181, .017), (side * .319, 1.115, .032),
                    (side * .321, 1.008, .047)], [.070, .062, .049], cover, bone=elbow, sides=11)
        if cover == shirt:
            model.pipe([(side * .320, 1.041, .041), (side * .322, 1.014, .044)],
                       .056, lining, sides=10, bone=elbow)
        hand_color = "405951" if role.key in ("mechanic", "wash_worker") else skin
        model.orb((side * .325, .976, .064), (.060, .080, .052), hand_color, 12, 8, bone=hand)
        model.orb((side * .287, .990, .101), (.031, .043, .026), hand_color, 10, 7, bone=hand)
        model.pipe([(side * .134, .946, 0), (side * .143, .73, .026),
                    (side * .145, .528, .030)], [.111, .089, .073], pants, bone=leg, sides=13)
        model.orb((side * .146, .52, .029), (.076, .093, .074), pants, 12, 8, bone=knee)
        model.pipe([(side * .145, .53, .029), (side * .154, .353, .008),
                    (side * .152, .161, .007)], [.073, .078, .055], pants, bone=knee, sides=12)
        if role.reflective:
            model.pipe([(side * .151, .312, .008), (side * .152, .358, .011)],
                       .079, lining, bone=knee, sides=12)
        model.box((side * .153, .120, .076), (.193, .194, .289), shoes, .075, "Rubber", bone=foot)
        model.box((side * .153, .042, .075), (.202, .075, .302), "c0ae90", .031, "Rubber", bone=foot)
        model.box((side * .153, .146, .186), (.129, .084, .109), shirt, .034, "Paint", bone=foot)
        for i in range(3):
            model.box((side*.153,.190-i*.008,.127+i*.033),(.101-i*.011,.014,.015),
                      lining,.004,"Paint",bone=foot)
    # Enlarge the face and cap around the existing head pivot, so clips and props remain compatible.
    for part in model.parts:
        if part.bone == "head":
            part.vertices = [(x * 1.14, 1.58 + (y - 1.58) * 1.10, .021 + (z - .021) * 1.10)
                             for x, y, z in part.vertices]
    if role.key in ("driver", "attendant", "customer", "mechanic", "wash_worker"):
        # Keep the animated grip, stride and rig pivots fixed while enlarging facial features.
        for part in model.parts:
            if part.bone == "head":
                part.vertices = [(x*1.48, 1.53 + (y-1.53)*1.32, z*1.39)
                                 for x,y,z in part.vertices]
            elif part.bone == "spine":
                part.vertices = [(x*1.08,y,z*1.08) for x,y,z in part.vertices]
    bake_occlusion(model.mesh("Uniform", create_rig()), .22, .28)


def tools_model():
    nozzle = Model()
    nozzle.box((0, .0, .074), (.111, .161, .194), "367f67", .041, "Paint")
    nozzle.box((.0, -.073, .086), (.078, .093, .121), "29464a", .021, "Rubber")
    nozzle.pipe([(0, .037, .16), (0, .052, .223), (.008, .041, .297)], .024, "9ca49e", "Metal", 9)
    nozzle.pipe([(0, -.034, -.026), (0, -.045, -.094)], .033, "253d3d", "Rubber", 9)
    nozzle.mesh("Nozzle")

    mop = Model()
    mop.pipe([(0, -.83, .04), (0, .22, .04)], .026, "8fa5a0", "Metal")
    mop.box((0, -.79, .05), (.25, .067, .152), "477b77", .026, "Paint")
    mop.box((0, -.836, .049), (.284, .062, .173), "cbd0ae", .019, "Rubber")
    mop.mesh("Mop")

    spanner = Model()
    spanner.box((0, 0, .104), (.099, .053, .265), "99aba8", .021, "Metal")
    spanner.pipe([(-.045, 0, .188), (-.095, 0, .230), (-.080, 0, .286)],
                 .031, "a6b4ad", "Metal", 8)
    spanner.pipe([(.045, 0, .188), (.095, 0, .230), (.080, 0, .286)],
                 .031, "a6b4ad", "Metal", 8)
    spanner.mesh("Spanner")

    tray = Model()
    tray.pipe([(0, .044, .038), (0, .091, .038)], [.22, .24], "6d5444", "Metal", 16)
    tray.pipe([(-.091, .090, .038), (-.091, .245, .038)], [.061, .085], "e9d5ae", sides=13)
    tray.pipe([(-.091, .237, .038), (-.091, .262, .038)], .088, "ca8051", "Paint", 13)
    tray.box((.086, .111, .034), (.13, .051, .17), "e5ac60", .019)
    tray.mesh("Tray")

    board = Model()
    board.box((0, .027, .12), (.195, .047, .30), "ae7450", .030)
    board.box((0, .058, .12), (.157, .016, .252), "eee1c2", .012)
    board.box((0, .075, .219), (.084, .024, .034), "739194", .007, "Metal")
    board.mesh("Clipboard")


def generate(root):
    folder = root / "assets/models/characters"
    for role in ROLES:
        clear_objects()
        actor(role)
        export(folder / f"{role.key}.glb")
    clear_objects()
    tools_model()
    export(folder / "hand_props.glb")

def generate_directors(root):
    folder = root / "assets/models/characters"
    for role in DIRECTORS:
        clear_objects()
        actor(role)
        export(folder / f"{role.key}.glb")


def generate_expansion(root):
    folder = root / "assets/models/characters"
    for role in [CLEANER, *NEW_DIRECTORS]:
        clear_objects()
        actor(role)
        export(folder / f"{role.key}.glb")


def north_driver(employee=False, costume=""):
    """Northpoint guest and attendant on the shared Biped rig."""
    m = Model()
    skin, cheek, hair = "ffbf87", "f58762", "572924"
    jacket, rib, denim = "fc793c", "be4227", "324666"
    cream, ink = "fff4ce", "361d28"

    def part(bone, at, size, tint, steps=14):
        m.orb(at, size, tint, steps, max(6,steps//2), bone=bone)

    def trim(bone, curve, radius, tint):
        m.pipe(curve, radius, tint, sides=9, bone=bone)

    if costume in ("juniper_host", "motel_host"):
        jacket, rib = "117978" if costume == "juniper_host" else "154957", cream
    if employee:
        skin, cheek, hair = "f1a365", "e76e46", "73321b"
        uniform(m, part, trim, skin, cream)
    else:
        for suffix, s in (("l",1),("r",-1)):
            foot, leg, knee = [name+"_"+suffix for name in ("foot","leg","knee")]
            arm, elbow, hand = [name+"_"+suffix for name in ("arm","elbow","hand")]
            x=.164*s
            # Jeans, rolled seams and high tops.
            trim(leg,[(s*.133,.97,0),(x,.824,0),(x,.55,.02),(x,.49,.024)],
                 [.142,.158,.147,.13],denim)
            trim(knee,[(x,.565,.024),(x,.487,.025),(x,.249,.01),(x,.182,0)],
                 [.132,.149,.136,.11],denim)
            trim(knee,[(x,.295,0),(x,.231,0)],.142,"53739b")
            part(foot,(x,.074,.072),(.167,.074,.262),cream,18)
            part(foot,(x,.146,.066),(.162,.11,.244),"167681",18)
            part(foot,(x,.127,.216),(.142,.075,.119),cream)
            trim(foot,[(x-.068,.235,.133),(x,.248,.142),(x+.068,.235,.133)],.017,cream)
            sleeve = cream if costume.endswith("_host") else jacket
            part(arm,(s*.264,1.368,0),(.127,.14,.132),sleeve)
            trim(arm,[(s*.258,1.38,0),(s*.307,1.245,.009),(s*.307,1.169,.016)],
                 [.123,.129,.114],sleeve)
            part(elbow,(s*.31,1.178,.015),(.121,.122,.121),sleeve)
            trim(elbow,[(s*.31,1.184,.015),(s*.32,1.088,.04),(s*.32,1.035,.047)],
                 [.118,.123,.104],skin if costume.endswith("_host") else jacket)
            trim(elbow,[(s*.32,1.073,.046),(s*.32,1.015,.046)],.107,skin if costume.endswith("_host") else rib)
            part(hand,(s*.325,.951,.063),(.103,.118,.098),skin)
            part(hand,(s*.265,.967,.142),(.059,.068,.054),skin)
        part("pelvis",(0,.943,0),(.286,.162,.179),denim)
        body_profile(m,[(.879,.245,.164,0),(.912,.292,.219,0),(1.05,.313,.232,0),
                        (1.33,.291,.205,0),(1.443,.249,.164,0),(1.48,.146,.093,0)],jacket,"spine",22)
        part("spine",(0,1.425,-.074),(.363,.182,.266),rib)
        part("spine",(0,1.482,-.066),(.363,.157,.266),jacket)
        part("spine",(0,1.447,.134),(.183,.114,.081),cream)
        trim("spine",[(0,.91,.214),(0,1.064,.235),(0,1.33,.205),(0,1.442,.184)],.015,cream)
        for s in (-1,1):
            trim("spine",[(s*.121,1.441,.197),(s*.117,1.33,.203),(s*.117,1.212,.228)],.013,cream)
            trim("spine",[(s*.242,1.021,.151),(s*.166,1.136,.20)],.019,rib)
    # Full cheeks and an open smile. All features follow the animated head bone.
    def face(at,size,tint,n=16):
        part("head",at,size,tint,n)
    face((0,1.966,-.036),(.467,.481,.434),hair,30)
    face((0,1.928,.058),(.446,.442,.426),skin,36)
    face((0,1.819,.068),(.425,.301,.411),skin,30)
    for s in (-1,1):
        face((s*.44,1.879,.044),(.109,.13,.087),skin)
        face((s*.474,1.885,.111),(.054,.075,.03),cheek)
        face((s*.398,2.018,.132),(.067,.177,.124),hair)
        face((s*.266,1.838,.392),(.078,.039,.028),"fc9170")
        face((s*.177,1.957,.438),(.077,.098,.047),ink,20)
        face((s*.177,1.943,.462),(.055,.058,.027),"643225")
        face((s*.177,1.96,.471),(.042,.065,.028),"301d2b")
        face((s*.176-.017,1.996,.497),(.023,.026,.014),"ffffff",12)
        trim("head",[(s*.096,2.113,.455),(s*.149,2.144,.428),(s*.206,2.145,.4),
                     (s*.257,2.116,.366)],[.016,.031,.028,.012],hair)
    face((0,1.86,.48),(.053,.038,.042),"f6945e")
    face((0,1.735,.459),(.137,.101,.038),"631d31",24)
    face((0,1.691,.478),(.093,.047,.021),"f9675c",18)
    trim("head",[(-.128,1.791,.466),(-.084,1.782,.49),(0,1.777,.495),
                 (.084,1.782,.49),(.128,1.791,.466)],[.012,.022,.023,.022,.012],cream)
    if not costume or costume=="juniper_guest" or "_tech" in costume:
        # Soft crown, two-tone visor, and cap insignia.
        face((0,2.268,-.026),(.513,.327,.495),"13536a",32)
        face((0,2.284,-.014),(.51,.32,.49),"19838c",32)
        face((0,2.595,-.002),(.074,.042,.065),"ffae32")
        for s in (-1,1):
            face((s*.316,2.154,.284),(.101,.104,.087),hair)
        face((0,2.235,.337),(.501,.053,.335),"12495c",26)
        face((0,2.259,.341),(.501,.046,.342),"24aba6",26)
        if employee:
            # Gold wings and four-point compass on a midnight enamel cap pin.
            for side in (-1, 1):
                face((side*.208,2.38,.422),(.135,.047,.034),"ffbc20")
                face((side*.173,2.314,.432),(.089,.026,.033),"ff8b0d")
                trim("head",[(side*.365,2.261,.54),(side*.25,2.256,.629),(0,2.251,.675)],.012,"ffbf29")
            face((0,2.408,.452),(.147,.14,.044),"ffba22")
            face((0,2.408,.481),(.117,.115,.029),"10375a")
            for a,b in ((.035,.112),(.101,.032)):
                face((0,2.408,.513),(a,b,.015),"fff098")
            for x,y,z in ((-.36,2.119,.235),(-.28,2.189,.346),(.35,2.15,.286)):
                face((x,y,z),(.081,.091,.068),hair)
        else:
            face((0,2.419,.409),(.117,.103,.042),cream)
            face((0,2.421,.43),(.075,.066,.03),"ff9d22")
            trim("head",[(-.084,2.40,.451),(0,2.40,.462),(.084,2.40,.451)],.017,"157887")
    if "_tech" in costume:
        from repair import uniform as repair_uniform
        repair_uniform(m,part,trim,face,costume)
    elif costume:
        from hosts import dress
        dress(m,part,trim,face,costume)
    bake_occlusion(m.mesh("Attendant" if employee else "Visitor", create_rig()),.17,.29)


def uniform(m, part, trim, skin, cream):
    orange, amber, teal, leather = "ff5a0b", "ffb42c", "046067", "67342a"
    part("pelvis",(0,.943,0),(.295,.177,.212),orange)
    body_profile(m,[(.88,.251,.18,0),(.93,.305,.228,0),(1.05,.319,.242,0),
                    (1.25,.29,.221,0),(1.31,.284,.21,0)],orange,"spine",22)
    part("spine",(0,1.34,0),(.313,.239,.21),cream)
    part("spine",(0,1.47,0),(.237,.09,.181),teal)
    m.box((0,1.18,.219),(.307,.166,.043),"de420e",.02,bone="spine")
    m.box((0,1.21,.244),(.226,.083,.013),cream,.006,bone="spine")
    trim("spine",[(-.068,1.205,.257),(.063,1.205,.257)],.014,teal)
    for suffix, side in (("l",1),("r",-1)):
        foot, leg, knee = [name+"_"+suffix for name in ("foot","leg","knee")]
        arm, elbow, hand = [name+"_"+suffix for name in ("arm","elbow","hand")]
        x=.164*side
        trim(leg,[(side*.133,.97,0),(x,.824,0),(x,.55,.02),(x,.49,.024)],
             [.142,.162,.151,.13],orange)
        trim(knee,[(x,.565,.024),(x,.487,.025),(x,.28,.01),(x,.173,0)],
             [.134,.155,.145,.12],orange)
        trim(knee,[(x,.339,.014),(x,.284,.01)],.15,amber)
        part(foot,(x,.074,.072),(.173,.072,.272),"322531",18)
        part(foot,(x,.155,.066),(.168,.127,.254),leather,18)
        part(foot,(x,.127,.216),(.154,.092,.119),"93503c")
        trim(foot,[(x-.068,.235,.133),(x,.268,.142),(x+.068,.235,.133)],.017,amber)
        part(arm,(side*.27,1.378,0),(.145,.141,.15),cream)
        trim(arm,[(side*.268,1.378,0),(side*.307,1.235,.009)],[.138,.144],cream)
        trim(arm,[(side*.302,1.268,.008),(side*.31,1.222,.012)],.146,teal)
        part(elbow,(side*.31,1.178,.015),(.113,.143,.112),skin)
        trim(elbow,[(side*.31,1.184,.015),(side*.32,1.088,.04),(side*.32,1.035,.047)],
             [.112,.103,.091],skin)
        part(hand,(side*.325,.951,.063),(.103,.118,.098),skin)
        part(hand,(side*.265,.967,.142),(.059,.068,.054),skin)
        trim("spine",[(side*.178,1.19,-.155),(side*.183,1.43,-.144),
                      (side*.198,1.482,.071),(side*.169,1.421,.166),(x,1.282,.197)],.051,orange)
        part("spine",(x,1.324,.236),(.041,.041,.016),amber)
