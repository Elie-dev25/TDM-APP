# CLAUDE.md — TDM-APP

Outil interne de **Transit des Montagnes (TDM)**, commissionnaire en douane agréé à Douala.
Développeur unique : Elie NJINE TIENCHEU. Tu codes, il relit et valide.

## 1. Sources de vérité (lire avant de coder)

| Fichier | Rôle |
|---|---|
| `docs/specification.md` | Cas d'utilisation (UC-01 à UC-48) et règles de gestion (RG-01 à RG-124) |
| `docs/modele-donnees.md` | Description des tables, vues, fonctions |
| `docs/sql/tdm_schema.sql` | **Schéma de référence** PostgreSQL 16 (35 tables, schémas core/ref/billing/ops/hr/sgs) |
| `docs/maquettes/` | Écrans à reproduire |
| `docs/ROADMAP.md` | Tickets à réaliser, dans l'ordre |

En cas de contradiction : la règle RG de la spécification l'emporte. Si une règle est ambiguë ou manquante, **arrête-toi et pose la question** au lieu d'inventer.

## 2. Stack

- **Backend** : Python 3.12, FastAPI, Pydantic v2, SQLAlchemy 2 (style `Mapped[]`), Alembic, psycopg 3, pytest, ruff.
- **Frontend** : Next.js (App Router), TypeScript strict, Tailwind CSS, client API typé.
- **Base** : PostgreSQL 16 (local via Docker, Supabase en production).
- **Hébergement** : Vercel (frontend et API), Supabase (base et stockage des fichiers).

## 3. Commandes

```bash
# Base locale
docker compose up -d db

# Backend (depuis backend/)
pip install -e ".[dev]"
alembic upgrade head
uvicorn app.main:app --reload
ruff check . && ruff format --check .
pytest

# Frontend (depuis frontend/)
npm run dev
npm run lint && npm run build
```

## 4. Façon de travailler

1. Prends le **premier ticket non coché** de `docs/ROADMAP.md`, hors lot L10 verrouillé. Un seul ticket à la fois.
2. Relis les RG et UC cités dans le ticket, puis annonce un plan court (fichiers touchés, tests prévus).
3. Écris les tests d'abord pour les règles de gestion, puis le code.
4. Avant de dire « terminé » : `ruff check`, `ruff format --check`, `pytest` (et `npm run lint && npm run build` côté frontend) **doivent passer**.
5. Coche le ticket dans `docs/ROADMAP.md` et propose un message de commit : `L3-04: saisie H.A.D avec retenue (RG-109, RG-110)`.
6. Mode guidé : ne commite pas sans l'accord d'Elie. Mode autonome (prompt unique, `docs/PROMPTS.md` §0) : un commit local par ticket sur la branche `dev`. **Jamais de `git push`.**

## 5. Architecture backend (à respecter)

```
app/modules/<module>/
  router.py      routes fines : valider, appeler le service, renvoyer
  schemas.py     Pydantic : <Nom>Create, <Nom>Update, <Nom>Read
  models.py      SQLAlchemy, calqué sur docs/sql/tdm_schema.sql
  repository.py  requêtes uniquement
  service.py     règles de gestion, chaque règle commentée « # RG-xx »
```

- Dépendances : `router → service → repository → models`. Jamais l'inverse.
- Un module n'importe jamais le `repository` d'un autre : il passe par son `service`.
- Les erreurs métier lèvent `AppError`/`NotFound`/`Conflict`/`Forbidden` (`app/core/exceptions.py`) avec un `code` stable (`invoice.duplicate_number`).
- Les **avertissements non bloquants** (RG-33, RG-69, RG-105) sont renvoyés dans un champ `warnings: list[Warning]`. Ils n'empêchent pas l'enregistrement.
- Toute modification d'une facture, d'une facture TDM ou d'un conteneur est journalisée (RG-67, RG-104, RG-107) via le module `audit`.
- Les droits se vérifient avec `Depends(require("<module>.<action>"))`.

### Base de données

- La migration Alembic initiale **exécute `docs/sql/tdm_schema.sql`** tel quel. Les modèles SQLAlchemy se calquent ensuite sur ces tables.
- Toute évolution du schéma = nouvelle migration Alembic **et** mise à jour de `docs/sql/tdm_schema.sql`. Demande l'accord avant de modifier le schéma.
- Les colonnes et tables gardent les noms du SQL de référence.

## 6. Conventions

- **Code** en anglais (noms de variables, fonctions, tables). **Commentaires** et **textes affichés** en français.
- **Montants** : `Decimal` partout, jamais `float`. Affichage FCFA `1 234 567` (espace insécable comme séparateur de milliers). Euros avec 2 décimales.
- **Dates** : affichage `jj/mm/aaaa` partout. Saisie : l'utilisateur tape seulement les chiffres, les `/` s'ajoutent automatiquement pendant la frappe (RG-118). Composant frontend unique `DateInput`.
- **Numéros** saisis par l'agent (proforma, facture commerciale) : texte libre, unique par fournisseur (RG-15/16, RG-21). Seuls le n° de dossier et la facture TDM sont générés (`core.number_sequence`).
- Les calculs (montants, commission, IRPP) vivent dans le code Python et sont testés. Les modèles d'impression (docxtpl) **affichent seulement**.
- **Aucun fournisseur n'est codé en dur.** Les dispositions d'impression sont des fichiers Word en base (`ref.document_template`, RG-119/120) ; les informations propres à un fournisseur passent par ses champs spécifiques (`ref.supplier_field` → colonne `extra`, RG-121). Ajouter un fournisseur = données, jamais code. Pas de `if supplier == ...`.
- Fonctions de calcul pures (sans base) quand c'est possible : `hr/payroll.py`, `tdm_invoices/commission.py`, `containers/alerts.py`.

## 7. Interdits

- **Module SGS verrouillé** : ne pas créer, modifier ni tester `app/modules/sgs/`, les tables du schéma `sgs`, ni l'écran SGS, tant qu'Elie n'a pas écrit « on déverrouille L10 ». Ce lot se fait en dernier.

- **Ne jamais lire, copier, ni commiter le contenu de `samples/`** sauf demande explicite pour un test local ; ce dossier contient des documents clients réels.
- Ne jamais commiter `.env`, des clés ou des mots de passe.
- Le catalogue produit ne remplit **jamais** le prix (RG-18).
- La date H.A.D n'est **jamais** pré-remplie avec la date du jour (RG-109).
- Pas de nouvelle dépendance (pip ou npm) sans le dire et justifier.
- Ne pas modifier une règle RG ni un cas de contrôle de test pour « faire passer » un test : signale l'écart.

## 8. Cas de contrôle (ne pas modifier)

| Calcul | Entrée | Résultat attendu |
|---|---|---|
| IRPP / CAC / RAV / TDL | brut 150 000 | 5 703,33 / 570 / 1 950 / 1 000 |
| IRPP / CAC / RAV / TDL | brut 300 000 | 15 573,33 / 1 557 / 3 250 / 2 000 |
| Commission (RG-61) | 52 960 kg | 52 × 629 = 32 708 |
| Commission (RG-61) | 9 500 kg | 9 × 629 = 5 661 |
| H.A.D | 274 144 | retenue 13 707,20, reçu 260 436,80 |
| Cotation TDM 092 | frais fixes | débours 13 416 699, prestations 302 420 |
| Facture Eurofrip 2026 00 407 | 373 balles 25 321 kg + 100 sacs 2 500 kg à 0,70 €/kg, fret 3 137,20, assurance 333 | FOB 19 474,70 ; CIF 22 944,90 ; 473 colis |
| Solde proforma 189/2026 | après facture | 1 040 balles, 52 960 kg, 39 720 € |

## 9. Git : branches et commits

- `main` : **interdite**. Tu n'y fais aucun commit, aucun merge, aucun checkout. Seul Elie y fusionne `develop`, après la recette.
- `develop` : branche d'intégration. Elle doit toujours compiler et avoir tous ses tests au vert.
- `feature/LX-<module>` : une branche par lot, créée depuis `develop` (ex. `feature/L3-had`, `feature/L4-facturation`).
- Un commit par ticket sur la branche du lot : `LX-NN: résumé (RG-xx)`. Pas de `--amend`, pas de rebase, pas de `push`.
- Fin de lot : suite de tests complète au vert sur la branche, puis `git switch develop && git merge --no-ff feature/LX-<module> -m "Lot LX : <nom>"`. La branche est conservée.
- Avant de créer une branche ou de fusionner : `git status` doit être propre.

## 10. Sessions longues et contexte

- Ton état de travail ne doit **jamais** dépendre de la conversation : il est dans `docs/ROADMAP.md` (cases cochées), `docs/JOURNAL.md`, `docs/QUESTIONS.md` et l'historique Git.
- Mets à jour `docs/JOURNAL.md` après **chaque** ticket, avec la branche en cours et le prochain ticket.
- Si ta conversation a été résumée (compaction), si une session reprend, ou si tu as un doute sur où tu en es : relis CLAUDE.md, la fin de `docs/JOURNAL.md`, `git status` et `git branch --show-current` **avant** de toucher au code.
- Préfère des tickets bouclés à des tickets à moitié faits : ne commence pas un gros ticket si tu sens que la session arrive à sa fin ; termine, commite, note dans le journal.
- Après une interruption, ne refais jamais un ticket coché ; vérifie seulement que les tests passent.

## 11. Autres règles du projet

- **Environnement d'Elie : Windows.** Les scripts utiles doivent marcher sous Windows (Python ou commandes `npm`/`docker compose`, pas de Bash seul) ; `.gitattributes` force les fins de ligne LF.
- **Migrations** : une migration Alembic par changement de schéma ; ne jamais modifier une migration déjà commitée.
- **Dépendances** : versions minimales déclarées dans `pyproject.toml` / `package.json` ; toute nouvelle dépendance est justifiée dans `docs/JOURNAL.md`.
- **Données de test** : toujours fictives (sauf les cas de contrôle de §8). Aucun vrai nom de client hors de ces cas.
- **Interface** : en français, d'après `docs/maquettes/`, pensée pour un écran de bureau (1366 px et plus). Fuseau Africa/Douala.
- **Périmètre** : fais ce que dit le ticket, rien de plus. Pas de refactorisation hors ticket, pas de fonctionnalité « en bonus » ; une idée d'amélioration va dans `docs/QUESTIONS.md`.
