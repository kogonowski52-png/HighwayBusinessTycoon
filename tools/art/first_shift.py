"""Northpoint's first employee and illuminated market front, in game metres."""
from kit import clear_objects, export
from lakeside import shopfront
from characters import north_driver


def generate(root):
    folder = root/'assets/models'
    clear_objects()
    north_driver(True)
    export(folder/'characters/attendant_north.glb')
    clear_objects()
    shopfront()
    export(folder/'architecture/market_front.glb')
