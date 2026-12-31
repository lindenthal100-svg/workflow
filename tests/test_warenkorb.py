from beispiel.warenkorb import durchschnittspreis, summe


def test_summe():
    assert summe([{"preis": 2, "menge": 3}]) == 6


def test_durchschnitt():
    assert durchschnittspreis([{"preis": 2, "menge": 1}, {"preis": 4, "menge": 1}]) == 3
