"""Wardrobe variants on the Northpoint biped. Shared face and palm landmarks."""
from kit import clear_objects, export, rgba
from characters import north_driver


def dress(m, part, trim, face, role):
    server = role == "juniper_host"
    clerk = role == "motel_host"
    traveller = role == "motel_guest"
    female = traveller or server
    hair = "532823" if female else "4a2119"
    sea,cream = "117978","fff6d7"
    jacket = sea if server else "154957" if clerk else "e94230" if traveller else "ff951b"
    colors = {"fc793c":jacket,"be4227":"be3824" if traveller else "d05d10",
              "167681":"edf1d9" if female else "364464","324666":"29365c","53739b":"283058",
              "13536a":"225f3b","19838c":"418536","12495c":"1c4328","24aba6":"599137"}
    for piece in m.parts:
        for original,tint in colors.items():
            if piece.color == rgba(original):
                piece.color = rgba(tint)
                break
    if role == "juniper_guest":
        for i in range(-4,5):
            face((.073*i,1.569+.014*i*i,.354-.011*i*i),(.111,.09,.089),hair)
    else:
        face((0,2.214,-.075),(.52,.339,.492),hair,24)
        for i in range(-3,4):
            face((i*.123,2.351-.015*i*i,.237-.013*i*i),(.159,.196,.168),
                 "763423" if i%2 else hair)
        if female:
            for side in (-1,1):
                face((.415*side,1.809,.19),(.052,.073,.052),"ffbe18")
                trim("head",[(.243*side,2.016,.428),(.278*side,2.041,.418)],.017,"50262d")
            face((0,2.197,-.497),(.212,.221,.181),"ff9d29")
            face((0,2.061,-.606),(.366,.381,.36),hair,22)
            if server:
                face((0,1.812,-.692),(.296,.322,.283),hair)
                face((0,2.338,-.056),(.549,.277,.266),"ff9b23",24)
                for side in [-1,1]:
                    face((side*.102,2.609,.076),(.128,.074,.108),"ffad21")
    if clerk or server:
        for side in (-1,1):
            trim("spine",[(side*.172,1.46,.103),(side*.179,1.31,.182),
                          (side*.198,1.002,.175)],.053,jacket)
        part("spine",(-.136,1.278,.215),(.081,.033,.014),"ffc84e")
        if server:
            part("spine",(0,.93,.124),(.318,.247,.144),sea,20)
            part("spine",(0,1.157,.159),(.245,.263,.102),sea,20)
            trim("spine",[(-.119,1.072,.246),(-.055,1.036,.267),(.067,1.036,.267),(.138,1.072,.246)],.013,cream)
        else:
            part("spine",(0,1.361,.193),(.126,.19,.055),cream)
            trim("spine",[(0,1.448,.23),(0,1.373,.254),(0,1.219,.253),(0,1.164,.242)],
                 [.059,.032,.063,.01],"db3029")
            for y in (1.056,1.131):
                part("spine",(0,y,.226),(.022,.022,.018),"fbc343")
    elif traveller:
        part("spine",(0,1.219,.175),(.102,.262,.074),cream,18)
    # Smaller hair volume leaves more room for the exchange under the chin.
    for piece in m.parts:
        if piece.bone == "head":
            piece.vertices = [(x*.875,1.54+(y-1.54)*.873,z*.84) for x,y,z in piece.vertices]


def cast(directory):
    for name in ("juniper_host","juniper_guest","motel_host","motel_guest"):
        clear_objects()
        north_driver(False,name)
        export(directory / "characters" / (name+".glb"))
