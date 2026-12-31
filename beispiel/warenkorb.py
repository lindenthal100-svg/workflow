def summe(positionen):
    return sum(p["preis"] * p["menge"] for p in positionen)


def durchschnittspreis(positionen):
    """Durchschnittlicher Stückpreis im Warenkorb."""
    stueck = sum(p["menge"] for p in positionen)
    if stueck == 0:
        return 0
    return summe(positionen) / stueck
