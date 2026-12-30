"""Generate just the featured crew and vehicles via generate.py -- forecourt_cast."""
from kit import clear_objects, export
from characters import actor, ROLES
from vehicles import CATALOG, create_car_model


def generate(root):
    for role in ROLES:
        if role.key in ("driver", "attendant", "customer", "mechanic", "wash_worker"):
            clear_objects()
            actor(role)
            export(root / "assets/models/characters" / (role.key + ".glb"))
    for car in CATALOG:
        if car.key in ("sprint", "cargo", "atlas"):
            clear_objects()
            create_car_model(car)
            export(root / "assets/models/vehicles" / (car.key + ".glb"))
