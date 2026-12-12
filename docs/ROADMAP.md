# Feuille de route — TDM-APP v1.0

Règles d'usage :
- Branches : jamais sur `main` ; une branche `feature/LX-<module>` par lot, fusionnée dans `develop` en fin de lot (CLAUDE.md §9).
- L'avancement vit dans ce fichier et dans `docs/JOURNAL.md` : une session interrompue reprend au premier ticket non coché (CLAUDE.md §10).
- Le lot **L10 (Analyse SGS) est verrouillé** : il se fait en tout dernier, sur feu vert explicite d'Elie.
- Les tickets se font **dans l'ordre**, un à la fois. Coche `[x]` quand les critères sont remplis et les tests au vert.
- `🔍 Validation` = point d'arrêt : Elie teste avec les vrais documents (et le patron si indiqué) avant de passer au lot suivant.
- `B` = backend, `F` = frontend, `D` = déploiement / outillage.

---

## L0 — Mise en place

- [ ] **L0-01 D** — Dépôt GitHub privé, premier commit du squelette. Vérifier que `samples/`, `.env`, `storage/` sont ignorés (`git check-ignore`).
- [ ] **L0-02 F** — Installer Next.js dans `frontend/` (App Router, TypeScript, Tailwind, ESLint, `src/`). Page d'accueil vide « TDM ».
- [ ] **L0-03 D** — GitHub Actions `ci.yml` : backend (ruff, pytest avec service PostgreSQL 16) et frontend (lint, build) sur chaque push.
- [ ] **L0-04 D** — Ajouter `frontend` au `docker-compose.yml`. `docker compose up` démarre db, api, frontend.
- [ ] **L0-05 D** — Projets Supabase et Vercel créés, variables d'environnement documentées dans `docs/deploiement.md` (sans secrets).

🔍 Validation : `docker compose up` fonctionne, la CI passe au vert.

## L1 — Socle

- [ ] **L1-01 B** — `core/database.py` (engine, session, `get_db`) et `shared/models.py` (Base, TimestampMixin, AuditMixin).
- [ ] **L1-02 B** — `alembic/env.py` (multi-schémas) et migration initiale qui exécute `docs/sql/tdm_schema.sql`. Test : `alembic upgrade head` puis `downgrade base` sur une base vide.
- [ ] **L1-03 B** — `scripts/seed.py` : utilisateur admin, rôles et droits, frais fixes de cotation (`ref.quote_fee`), barèmes (`hr.tax_bracket`) si non déjà insérés par le SQL. Idempotent.
- [ ] **L1-04 B** — `core/security.py` : bcrypt, JWT. Module `auth` : `POST /auth/login`, `GET /auth/me`, `POST /auth/change-password`.
- [ ] **L1-05 B** — `core/permissions.py` + `api/deps.py` : `get_current_user`, `require("<module>.<action>")` (RG-113). Tests : 401 sans jeton, 403 sans droit.
- [ ] **L1-06 B** — Module `users` : CRUD utilisateurs, rôles, désactivation, option `receives_container_alerts`. « Mon espace » : l'employé voit sa propre fiche (RG-114).
- [ ] **L1-07 B** — Module `audit` : service `log_change(entity, id, before, after, user)` et `GET /audit/{entity}/{id}` (historique visible).
- [ ] **L1-08 B** — Module `settings` : lecture et mise à jour de `core.company_setting` (admin seulement).
- [ ] **L1-09 B** — `shared/pagination.py`, `shared/schemas.py` (`Page[T]`, `Warning`), `shared/money.py`, `shared/dates.py` avec tests.
- [ ] **L1-10 F** — Socle frontend : mise en page (menu latéral, en-tête) d'après `docs/maquettes/`, thème, client API typé (`lib/api.ts`), gestion du jeton.
- [ ] **L1-11 F** — Écran de connexion, déconnexion, redirection si non connecté, menu filtré selon les droits.
- [ ] **L1-12 F** — Composants communs : `DateInput` (masque RG-118, tests), `MoneyInput`, `DataTable` (tri, pagination, recherche), `WarningBanner`, `HistoryPanel`.
- [ ] **L1-13 F** — Écrans Utilisateurs (liste, fiche, droits) et « Mon espace ».

🔍 Validation : connexion, création d'un utilisateur avec droits limités, menu filtré.

## L2 — Référentiel

- [ ] **L2-01 B** — Module `clients` : CRUD, recherche, avertissement NIU inhabituel (RG-69).
- [ ] **L2-02 B** — Module `suppliers` : CRUD, format attendu du n° de facture + exemple (`number_pattern`, `number_example`, RG-21 : avertissement seul).
- [ ] **L2-03 B** — Module `products` : CRUD catalogue (désignation, unité, code SH), **sans prix** (RG-18).
- [ ] **L2-04 F** — Écrans Clients (liste, fiche), Fournisseurs (liste, fiche), Catalogue.

🔍 Validation : saisie des vrais clients et fournisseurs.

## L3 — Registre H.A.D  → mise en service début février

- [ ] **L3-01 B** — Modèles et schémas H.A.D d'après le SQL.
- [ ] **L3-02 B** — Service : montant par défaut 274 111 (RG-110), date jamais pré-remplie (RG-109), calcul retenue et montant reçu. Cas de contrôle 274 144 → 13 707,20 / 260 436,80.
- [ ] **L3-03 B** — Routes : liste filtrable (période, client, statut), création, modification journalisée, export.
- [ ] **L3-04 F** — Écran registre H.A.D (liste, filtres, totaux) et formulaire de saisie avec `DateInput`.
- [ ] **L3-05 D** — Premier déploiement : API et frontend sur Vercel, base Supabase, sauvegarde quotidienne `pg_dump` par GitHub Actions.

🔍 Validation : une semaine de saisie réelle en parallèle du registre actuel.

## L4 — Facturation (proformas et factures commerciales)  → mise en service début mars

- [ ] **L4-01 B** — Module `proformas` : proforma multi-lignes (RG-17), numéro saisi par l'agent, obligatoire dès le brouillon, unique par fournisseur (RG-15/16). Unité et code SH par ligne, totaux colis et poids (RG-115).
- [ ] **L4-02 B** — Calcul des soldes restants d'une proforma après factures. Cas de contrôle 189/2026.
- [ ] **L4-02b B** — Prix au kg ou par colis par ligne (RG-122), Incoterm et total via `billing.v_invoice_totals` (RG-124), colis totalisés par unité. Cas de contrôle Eurofrip 2026 00 407 : 473 colis, 27 821 kg, FOB 19 474,70, CIF 22 944,90.
- [ ] **L4-03 B** — Module `invoices` : facture commerciale issue d'une proforma (refus sans proforma), numéro EX-000000-année saisi, unique par fournisseur (RG-21), client et fournisseur repris de la proforma.
- [ ] **L4-04 B** — Modification des factures avec droits, journalisée (RG-104).
- [ ] **L4-05 B** — `documents/context.py` : contexte d'impression unique pour tous les fournisseurs (facture, lignes, totaux, client, fournisseur, conteneur + scellé, `extra`). `documents/renderer.py` : rendu docxtpl, conversion PDF. **Aucun nom de fournisseur dans le code.**
- [ ] **L4-06 B** — Modèles d'impression en base (`ref.document_template`, RG-119/120) : téléversement .docx (≤ 5 Mo), versions, aperçu PDF avec une facture réelle ou d'exemple, activation (un seul actif), choix « modèle du fournisseur sinon modèle par défaut », balise inconnue signalée à l'aperçu. Stockage via `integrations/storage.py`.
- [ ] **L4-07 B** — Champs spécifiques (`ref.supplier_field`, RG-121) : CRUD admin, validation des valeurs `extra` (type, obligatoire, liste) à l'enregistrement de la facture, balises `{{ extra.<clé> }}`.
- [ ] **L4-08 B** — Page « Balises disponibles » générée depuis le contexte d'impression (`GET /documents/tags`) + modèle par défaut et modèles Textile House et Eurofrip téléversés comme données (pas dans le code).
- [ ] **L4-09 F** — Fiche fournisseur : onglets « Modèles d'impression » (liste des versions, téléverser, aperçu, activer, télécharger) et « Champs spécifiques » (UC-48).
- [ ] **L4-10 F** — Écrans Proformas (liste, fiche, saisie multi-lignes, prix kg/colis, Incoterm, champs spécifiques du fournisseur) et Factures (saisie, section proforma en premier, client/fournisseur en lecture seule, n° de scellé), aperçu et impression.

🔍 Validation : refaire 3 factures réelles (dont une Textile House et une Eurofrip) et comparer les impressions avec les originaux. Puis ajouter un fournisseur fictif **sans toucher au code** : nouveau modèle Word + un champ spécifique, facture imprimée correctement.

## L5 — Conteneurs

- [ ] **L5-01 B** — Module `containers` : CRUD, taille 20/40/40HC, n° de scellé (RG-123), fournisseur, BL, dates facultatives. Avertissements : n° non ISO (RG-33), infos manquantes (RG-105). Refus d'un conteneur « sorti » sans dates.
- [ ] **L5-02 B** — Historique des changements (RG-107), jours au port via `ops.v_container_port_days` (RG-108).
- [ ] **L5-03 B** — `containers/alerts.py` (J-7, J-3, J-1 configurables, RG-106) + `jobs/container_alerts.py` + `integrations/mailer.py`. Pas de double envoi (`ops.container_alert`).
- [ ] **L5-04 D** — Déclenchement quotidien (Vercel Cron ou GitHub Actions).
- [ ] **L5-05 F** — Écran Conteneurs (tableau, filtres, badges jours au port), modale de saisie avec `DateInput`, historique.

🔍 Validation : alertes reçues par e-mail sur un conteneur de test.

## L6 — Facture TDM et cotation

- [ ] **L6-01 B** — Module `quotations` : frais fixes lus dans `ref.quote_fee` (modifiables par l'admin seulement, RG-111), droits de douane proposés 12 108 698, lignes de déduction, totaux via `ops.v_quotation_totals`.
- [ ] **L6-02 B** — Dates : lieu « Douala », date facture = date − 7, date cotation = date + 14, imprimées sur les documents (RG-112). Cas de contrôle cotation TDM 092.
- [ ] **L6-03 B** — Module `tdm_invoices` : commission (RG-61, cas 52 960 kg et 9 500 kg), ligne « Com./Débours 2 % » vide par défaut et toujours imprimée (RG-62), numérotation `facture_tdm`, modification avec droits journalisée (RG-67).
- [ ] **L6-04 B** — Modèles d'impression cotation et facture TDM, récapitulatif mensuel (date d'édition par défaut, modifiable).
- [ ] **L6-05 F** — Écrans Cotation et Facture TDM, aperçu, impression, récap mensuel.

🔍 Validation : refaire la cotation TDM 092 et un récap mensuel, comparer au centime près.

## L7 — Archivage

- [ ] **L7-01 B** — `integrations/storage.py` : `LocalStorage` et `SupabaseStorage` derrière une même interface.
- [ ] **L7-02 B** — Module `archives` : dépôt PDF uniquement, 10 Mo max (RG-46), rattachement au dossier, nom de zip, recherche, téléchargement.
- [ ] **L7-03 F** — Écrans Archivage, Archiver, Dossier, Recherche.

🔍 Validation : archivage d'un mois de dossiers.

## L8 — RH et paie

- [ ] **L8-01 B** — `hr/payroll.py` : IRPP (RG-116), CAC, RAV et TDL (RG-117) depuis `hr.tax_bracket`, fonction SQL `hr.irpp_monthly` comme référence croisée. Cas de contrôle 150 000 et 300 000.
- [ ] **L8-02 B** — Module `hr` : employés, éléments de paie, bulletins mensuels, droits RH (RG-113), « Mon espace » (RG-114).
- [ ] **L8-03 B** — Modèle d'impression du bulletin.
- [ ] **L8-04 F** — Écrans Salaires, fiche employé, bulletin.

🔍 Validation : bulletins de mars recalculés identiques aux bulletins papier ; barèmes vérifiés par le comptable.

## L9 — Recette générale (hors SGS) → v1.0

- [ ] **L9-01** — Couverture de tests : chaque RG implémentée a au moins un test (`grep "RG-"` code vs tests).
- [ ] **L9-02** — Revue sécurité : droits sur toutes les routes, pas de secret dans le dépôt, CORS, taille des fichiers.
- [ ] **L9-03** — Performance : index utilisés sur les listes principales, pagination partout.
- [ ] **L9-04** — Guide utilisateur court (`docs/guide-utilisateur.md`) et procédure de restauration de sauvegarde testée.
- [ ] **L9-05** — Étiquette `v1.0.0` (outil complet sans l'analyse SGS).

🔍 Validation finale avec le patron.

## L10 — Analyse SGS (D.I, RVC) 🔒 VERROUILLÉ

> **Ne pas commencer ce lot, ni toucher à `app/modules/sgs/`, au schéma `sgs` ou aux fichiers SGS, tant que L0 à L9 ne sont pas cochés ET qu'Elie n'a pas écrit explicitement « on déverrouille L10 ».** Si un ticket précédent semble nécessiter le module SGS, s'arrêter et demander.


- [ ] **L10-01 B** — `sgs/parser.py` : extraction texte et tableaux (pdfplumber), PDF jusqu'à 50 Mo, nombre de pages illimité (RG-90). Tests locaux sur `samples/` (non commités) + fixtures anonymisées.
- [ ] **L10-02 B** — Contrôles et comparaison avec la facture ; total D.I. vérifié s'il existe, sinon « non applicable » (RG-94).
- [ ] **L10-03 B** — Récapitulatif SGS et export.
- [ ] **L10-04 F** — Écran d'import SGS (glisser-déposer, progression), résultat des contrôles, récap.

🔍 Validation : 5 dossiers SGS réels analysés, écarts vérifiés à la main.
- [ ] **L10-05** — Étiquette `v1.1.0`.

