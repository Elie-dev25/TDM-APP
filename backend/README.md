# TDM API (FastAPI)

## Démarrer en local
```bash
cp .env.example .env
python -m venv .venv && source .venv/bin/activate   # Windows : .venv\Scripts\activate
pip install -e ".[dev]"
alembic upgrade head
uvicorn app.main:app --reload
```
Documentation interactive : http://localhost:8000/docs

## Organisation
```
app/
├── main.py            point d'entrée, création de l'application
├── api/               montage des routeurs (préfixe /api/v1)
├── core/              configuration, base de données, sécurité, erreurs
├── shared/            briques communes (modèles de base, pagination, dates, montants)
├── modules/           un dossier par domaine métier
│   └── <module>/
│       ├── router.py      routes HTTP (fines : pas de logique métier)
│       ├── schemas.py     schémas Pydantic entrée / sortie
│       ├── models.py      tables SQLAlchemy
│       ├── repository.py  accès aux données
│       └── service.py     règles de gestion (RG-xx)
├── documents/         génération des impressions (modèles Word lus en base, jamais codés)
├── integrations/      stockage de fichiers, e-mail
└── jobs/              tâches planifiées (alertes conteneurs)
```

## Règles d'architecture
- Le sens des dépendances est : `router → service → repository → models`. Jamais l'inverse.
- Un module n'importe pas le `repository` d'un autre module : il passe par son `service`.
- Toute règle de gestion vit dans un `service.py` et porte sa référence `RG-xx` en commentaire.
- Les calculs (montants, IRPP, commissions) ne sont jamais dans les modèles d'impression.
- Chaque règle de gestion a au moins un test dans `tests/`.

## Commandes utiles
```bash
ruff check . && ruff format .
pytest
alembic revision --autogenerate -m "message"
```
