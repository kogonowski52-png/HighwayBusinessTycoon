"""Northpoint's first employee and illuminated market front, in game metres."""
from kit import Model, bake_occlusion, clear_objects, export
from characters import north_driver


def shopfront():
    m = Model()
    gold, green, navy = "ffac19", "009791", "123453"
    for i, x in enumerate((-2.72,-1.29,1.36,2.77)):
        # Glowing window recess and three rows of coloured tins in each bay.
        m.box((x,1.41,2.251),(1.19,1.98,.036),"ffbd55",0,"Light")
        for row in range(3):
            y = .59 + .56*row
            m.box((x,y,2.317),(1.19,.088,.12),navy,.022)
            m.box((x,y+.465,2.29),(1.15,.059,.067),"fff6bb",0,"Light")
            for j in range(5):
                shade = ("f14b1f","0aa7a1","fff0ac","dd3548","6da724")[(i+row*2+j)%5]
                h = .217+.055*((i+j+row)%3)
                m.box((x+(j-2)*.214,y+.042+h/2,2.305),(.182,h,.079),shade,.0,"Light")
        for side in (-1,1):
            m.box((x+side*.598,1.41,2.343),(.064,2.03,.099),green,.023)
    for x in (-.287,.361):
        m.box((x,1.393,2.26),(.503,1.87,.018),"ffdf87",0,"Light")
    for j in range(13):
        tint = "fff4cc" if j%2 else "fb5913"
        m.box(((j-6)*.551,2.689,2.829),(.563,.413,.264),tint,.125)
    m.box((0,3.396,2.615),(6.72,1.182,.51),green,.24,"Paint")
    m.box((0,3.408,2.834),(6.46,1.068,.235),gold,.114,"Paint")
    m.box((0,3.408,2.947),(6.32,.93,.125),navy,.061)
    for side in (-1,1):
        for j in range(3):
            m.orb((side*(2.45+.254*j),3.397,3.026),(.086,.086,.049),"fff6ba",10,6,"Light")
    bake_occlusion(m.mesh('Storefront'),.22,.27)


def generate(root):
    folder = root/'assets/models'
    clear_objects()
    north_driver(True)
    export(folder/'characters/attendant_north.glb')
    clear_objects()
    shopfront()
    export(folder/'architecture/market_front.glb')
