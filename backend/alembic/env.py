"""Configuration Alembic.

- L'URL de la base vient de app.core.config.settings.
- target_metadata = Base.metadata : importer ici app.models_registry pour que
  toutes les tables soient connues de l'autogénération.
- Schémas PostgreSQL utilisés : core, ref, ops, billing, hr (voir docs/).
  Penser à include_schemas=True.
"""
# TODO: implémenter (lot L1 — socle)
