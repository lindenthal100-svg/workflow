from beispiel.warenkorb import durchschnittspreis, summe


def uebersicht(positionen):
    return {"summe": summe(positionen), "durchschnitt": durchschnittspreis(positionen)}
