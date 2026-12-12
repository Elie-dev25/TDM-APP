"""Dépendances FastAPI communes.

- get_db()            : session SQLAlchemy par requête
- get_current_user()  : utilisateur connecté depuis le jeton JWT
- require(perm)       : vérifie un droit, ex. Depends(require("factures.modifier"))
"""
# TODO: implémenter (lot L1)
