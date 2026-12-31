from beispiel.api import uebersicht


def test_uebersicht_leerer_warenkorb():
    assert uebersicht([]) == {"summe": 0, "durchschnitt": 0}
