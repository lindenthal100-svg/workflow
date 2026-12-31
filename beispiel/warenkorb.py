def summe(positionen):
    return sum(p["preis"] * p["menge"] for p in positionen)


def durchschnittspreis(positionen):
    """Durchschnittlicher Stückpreis im Warenkorb."""
    stueck = sum(p["menge"] for p in positionen)
    return summe(positionen) / stueck
