# Transit des Montagnes — Schéma de base de données v1.0

Dec 9, 2026 · @Elie-dev25

| **Projet** | Transit des Montagnes — Outil interne de gestion du transit |
| --- | --- |
| **Entreprise** | Transit des Montagnes (TDM) — commissionnaire en douane agréé, Douala |
| **Développeur** | Elie NJINE TIENCHEU — Ingénieur Génie Logiciel |
| **Système** | PostgreSQL 15 ou plus (testé sur PostgreSQL 16) |
| **Version** | 1.0 — Alignée sur la spécification des cas d'utilisation v1.0 |
| **Tables** | 35 tables · 7 vues · 21 types énumérés · 6 schémas · 7 modules |
| **UC couverts** | 48 cas d'utilisation · 124 règles de gestion |

## 1. Introduction et principes d'architecture

Ce document décrit le schéma complet de la base PostgreSQL de l'outil Transit des Montagnes, version 1.0. Il couvre 35 tables, dérivées des 48 cas d'utilisation et des 124 règles de gestion de la spécification v1.0. Chaque table indique les UC et RG qu'elle sert. Le script SQL complet (§13) a été exécuté sans erreur sur une base vide, puis testé avec des données réelles du métier.

### 1.1 Décision d'architecture — Application modulaire, base unique

- Un seul backend FastAPI, découpé en un routeur par module ; contrôle des droits par module dans une dépendance commune.
- Une seule base PostgreSQL, découpée en 6 schémas : `core`, `ref`, `billing`, `ops`, `hr`, `sgs`. Un module possède ses tables et ne lit celles d'un autre que par clé étrangère ou par l'API.
- Un module s'ajoute par ses propres migrations Alembic, sans modifier les tables existantes.
- Les fichiers (archives, PDF SGS, logos, exports) sont hors de la base ; la base garde leur référence et leur empreinte.
- L'analyse SGS tourne en tâche de fond et écrit ses résultats dans le schéma `sgs`.

### 1.2 Décisions structurantes

| **Décision** | **Justification** |
| --- | --- |
| **Une table invoice pour proformas et commerciales** | Mêmes colonnes et même modèle d'impression. La colonne kind les distingue ; une commerciale pointe vers sa proforma (RG-22). Le reste est calculé par une vue, jamais stocké (RG-23). |
| **Un dossier TDM pivot** | Le dossier (TDM 092) relie la ligne H.A.D, la cotation, les archives, les conteneurs et les documents SGS d'une même opération. |
| **Calculs portés par la base** | Numéros de factures et de dossiers, montant d'une ligne, retenue et reçu H.A.D, net d'un bulletin : colonnes générées, impossibles à saisir à la main (RG-17, RG-53, RG-84). |
| **Numérotation atomique** | La fonction core.next\_number(code, année) attribue le numéro suivant en une instruction : pas de trou ni de doublon si deux agents enregistrent en même temps (RG-16). |
| **Pas de suppression physique** | Fiches désactivées (is\_active) ; documents annulés (statut, date, auteur, motif) ; reports, corrections et retraits gardés (RG-31, RG-40, RG-50, RG-59). |
| **Journaux séparés et en ajout seul** | core.audit\_log et core.login\_attempt sont séparés des tables métier ; l'application n'y fait que des insertions (RG-03, RG-100). |
| **Montants en numeric** | Jamais de float : devises étrangères à 2 décimales, FCFA sans décimale sauf les H.A.D (au centime, RG-56), quantités SGS à 3 décimales (RG-20, RG-92). |
| **Coordonnées figées sur les factures** | Les coordonnées du client et du fournisseur sont copiées (jsonb) à l'enregistrement : modifier une fiche ne change pas une facture passée (RG-74). |
| **Secrets chiffrés** | Mots de passe des comptes en Argon2 ; mots de passe des clients et n° de sécurité sociale chiffrés (bytea, pgcrypto), clé gardée hors de la base (RG-09, RG-70, RG-82). |

### 1.3 Conventions

- Noms de tables et colonnes en anglais, au singulier, en snake\_case ; libellés affichés en français par l'application.
- Clés primaires en uuid (`gen_random_uuid()`), sauf journaux et lignes SGS en entier auto-incrémenté (gros volumes).
- `created_at` et `updated_at` en timestamptz ; `updated_at` mis à jour par un déclencheur commun (core.set\_updated\_at).
- Dans les tableaux ci-dessous, « FK → » indique une clé étrangère, « GÉNÉRÉ » une colonne calculée par la base.

## 2. Diagramme des relations

Le client est la donnée pivot : factures, dossiers, conteneurs, archives et documents SGS y renvoient. Le dossier TDM relie entre elles la ligne H.A.D, la cotation, les archives et les conteneurs d'une même opération.

[Diagramme : relations entre les 6 schémas · tables principales (liste complète des 35 tables au §11) — visible dans la version en ligne]

Les flèches vont de la table qui porte la clé étrangère vers la table référencée. Chaque module ne dépend que du socle, du référentiel et, pour l'analyse SGS, des dossiers.

## 3. Module 1 — Socle (schéma core)

Le socle sert tous les modules : comptes et droits, connexions, journal, numérotation, paramètres, fichiers et notifications.

### Table : core.app\_user

*Compte de connexion de chaque utilisateur. Gère l'authentification, le rôle et le verrouillage. UC-01, UC-02, UC-03, UC-34, RG-01 à RG-09, RG-77 à RG-79.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK, DEFAULT gen\_random\_uuid() |
| **login** | CITEXT | UNIQUE, NOT NULL — identifiant de connexion, insensible à la casse — RG-77 |
| **password\_hash** | TEXT | NOT NULL — empreinte Argon2, jamais le mot de passe — RG-09 |
| **role** | ENUM core.user\_role | NOT NULL, DEFAULT 'utilisateur' — admin ou utilisateur — RG-78 |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE — compte désactivé = connexion refusée — RG-04 |
| **must\_change\_password** | BOOLEAN | NOT NULL, DEFAULT TRUE — mot de passe provisoire à changer — RG-05 |
| **temp\_password\_expires\_at** | TIMESTAMPTZ | NULL — fin de validité du mot de passe provisoire (72 h) — RG-06 |
| **password\_changed\_at** | TIMESTAMPTZ | NULL — dernier changement de mot de passe — UC-03 |
| **failed\_logins** | SMALLINT | NOT NULL, DEFAULT 0 — échecs consécutifs — RG-01 |
| **locked\_until** | TIMESTAMPTZ | NULL — fin du verrouillage de 15 minutes — RG-01 |
| **last\_login\_at** | TIMESTAMPTZ | NULL — dernière connexion réussie |
| **receives\_container\_alerts** | BOOLEAN | NOT NULL, DEFAULT FALSE — reçoit les alertes d'arrivée des conteneurs, coché par l'administrateur — RG-106 |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() — mis à jour par déclencheur |

*Index : login (UNIQUE). La règle « au moins un administrateur actif » (RG-79) est vérifiée par l'API avant toute désactivation ou changement de rôle.*

### Table : core.user\_permission

*Droits d'un utilisateur, module par module, en quatre actions. UC-34, RG-10, RG-78, RG-80.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **user\_id** | UUID | PK (avec module), FK → core.app\_user(id) ON DELETE CASCADE |
| **module** | ENUM core.module\_code | PK (avec user\_id) — facturation, cotation, conteneurs, archivage, had, sgs, referentiel, salaires, utilisateurs |
| **can\_view** | BOOLEAN | NOT NULL, DEFAULT FALSE — Consulter |
| **can\_create** | BOOLEAN | NOT NULL, DEFAULT FALSE — Créer |
| **can\_update** | BOOLEAN | NOT NULL, DEFAULT FALSE — Modifier |
| **can\_delete** | BOOLEAN | NOT NULL, DEFAULT FALSE — Supprimer / annuler |

*Contrainte : CHECK (can\_view OR NOT (can\_create OR can\_update OR can\_delete)) — Créer, Modifier et Supprimer impliquent Consulter (RG-78). Un administrateur n'a pas besoin de lignes : son rôle donne tous les droits.*

### Table : core.login\_attempt

*Toutes les tentatives de connexion, réussies ou non, même avec un identifiant inconnu. UC-01, RG-03.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | BIGINT IDENTITY | PK |
| **at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() — horodatage |
| **login** | TEXT | NOT NULL — identifiant tel que saisi |
| **user\_id** | UUID | NULL — compte trouvé ; pas de FK, pour que le journal reste intact |
| **success** | BOOLEAN | NOT NULL — résultat |
| **ip** | INET | NULL — adresse IP |
| **user\_agent** | TEXT | NULL — navigateur |

*Index : (login, at DESC). Volume élevé : purge au-delà de 5 ans (RG-100).*

### Table : core.password\_reset\_request

*Demandes de réinitialisation du mot de passe, traitées par un administrateur. UC-02, RG-06, RG-07.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **user\_id** | UUID | NOT NULL, FK → core.app\_user(id) ON DELETE CASCADE |
| **requested\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **handled\_by** | UUID | NULL, FK → core.app\_user(id) — administrateur qui a traité |
| **handled\_at** | TIMESTAMPTZ | NULL — date de traitement |

*Contraintes : handled\_by et handled\_at renseignés ensemble ; index unique partiel (user\_id) WHERE handled\_at IS NULL — une seule demande en attente par compte (UC-02 E2).*

### Table : core.audit\_log

*Journal des actions métier, en ajout seul. UC-46, RG-30, RG-31, RG-40, RG-59, RG-72, RG-100.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | BIGINT IDENTITY | PK |
| **at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **user\_id** | UUID | NULL, FK → core.app\_user(id) — auteur ; NULL pour le système |
| **action** | ENUM core.audit\_action | NOT NULL — creation, modification, suppression, export, affichage\_secret, connexion, echec\_connexion |
| **entity** | TEXT | NOT NULL — table concernée (ex. billing.invoice) |
| **entity\_id** | TEXT | NULL — identifiant de la ligne concernée |
| **before** | JSONB | NULL — valeurs avant |
| **after** | JSONB | NULL — valeurs après |
| **ip** | INET | NULL |

*Index : (entity, entity\_id), (at DESC). Le rôle applicatif n'a que le droit INSERT et SELECT sur cette table.*

### Table : core.number\_sequence

*Dernier numéro attribué par l'outil, par type de document et par année : dossiers TDM et factures TDM. Utilisée par la fonction core.next\_number. RG-52, RG-66.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **code** | TEXT | PK (avec year) — 'proforma', 'commerciale', 'dossier', 'facture\_tdm', 'matricule' |
| **year** | SMALLINT | PK (avec code) — année de la séquence |
| **last\_value** | INTEGER | NOT NULL, DEFAULT 0 — dernier numéro attribué |

*core.next\_number(code, année) fait un INSERT … ON CONFLICT DO UPDATE et renvoie le numéro suivant en une instruction atomique : deux enregistrements simultanés reçoivent deux numéros différents.*

### Table : core.company\_setting

*Paramètres de TDM, en une seule ligne. UC-45, RG-13, RG-61, RG-68, RG-75, RG-99, RG-106, RG-110, RG-111.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | SMALLINT | PK, DEFAULT 1, CHECK (id = 1) — ligne unique |
| **name** | TEXT | NOT NULL — raison sociale |
| **rccm** | TEXT | NULL — ex. RC/DLN/2020/B/364 |
| **niu** | TEXT | NULL — NIU de TDM |
| **social\_sec\_no** | TEXT | NULL — n° employeur de sécurité sociale |
| **po\_box** | TEXT | NULL — boîte postale |
| **phone** | TEXT | NULL |
| **email** | CITEXT | NULL |
| **signatory\_title** | TEXT | NOT NULL, DEFAULT 'LA DIRECTION' — RG-68 |
| **signatory** | TEXT | NULL — nom du signataire — RG-68 |
| **transit\_factor** | NUMERIC(10,2) | NOT NULL, DEFAULT 629 — tarif CDA de la commission transit — RG-61 |
| **port\_alert\_days** | SMALLINT | NOT NULL, DEFAULT 5 — délai d'alerte des conteneurs au port — RG-13 |
| **arrival\_alert\_days** | SMALLINT\[\] | NOT NULL, DEFAULT '{7,3,1}' — échéances des alertes d'arrivée, en jours avant la date attendue — RG-106 |
| **had\_default\_amount** | NUMERIC(14,2) | NOT NULL, DEFAULT 274111 — montant H.A.D proposé — RG-110 |
| **customs\_duty\_default** | NUMERIC(16,0) | NOT NULL, DEFAULT 12108698 — droits de douane proposés sur la cotation — RG-111 |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

### Table : core.file\_object

*Tout fichier stocké hors de la base : pièces d'archives, PDF SGS, logos. UC-18, UC-31, UC-39, RG-47, RG-48, RG-90.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **storage\_key** | TEXT | UNIQUE, NOT NULL — chemin dans le stockage de fichiers |
| **original\_name** | TEXT | NOT NULL — nom du fichier envoyé |
| **mime\_type** | TEXT | NOT NULL — type (application/pdf…) — RG-46, RG-73, RG-90 |
| **size\_bytes** | BIGINT | NOT NULL, CHECK (≥ 0) — taille — RG-46 |
| **sha256** | CHAR(64) | NOT NULL — empreinte, sert à détecter les doublons — RG-47 |
| **uploaded\_by** | UUID | NULL, FK → core.app\_user(id) |
| **uploaded\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Index : sha256. Un fichier n'est jamais modifié ni effacé par l'outil (RG-48, RG-50).*

### Table : core.notification

*Notifications affichées dans l'outil. UC-06, RG-13, RG-14.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | BIGINT IDENTITY | PK |
| **user\_id** | UUID | NOT NULL, FK → core.app\_user(id) ON DELETE CASCADE — destinataire |
| **kind** | TEXT | NOT NULL — conteneur\_retard, conteneur\_au\_port, analyse\_terminee, analyse\_echec, reinitialisation |
| **message** | TEXT | NOT NULL — texte affiché |
| **link** | TEXT | NULL — écran à ouvrir |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **read\_at** | TIMESTAMPTZ | NULL — NULL = non lue |

*Index partiel : (user\_id) WHERE read\_at IS NULL. Purge au-delà de 90 jours (RG-14).*

## 4. Module 2 — Référentiel (schéma ref)

### Table : ref.client

*Client de TDM, repris dans les factures, dossiers, conteneurs, archives, registre H.A.D et documents SGS. UC-29, UC-30, RG-69 à RG-72.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **name** | TEXT | NOT NULL — raison sociale (ex. GUYTAL SARL) |
| **niu** | TEXT | UNIQUE, NULL — 14 caractères (ex. M122316320487E) — RG-69 |
| **address** | TEXT | NULL — ex. BP 8525 Douala – Cameroun |
| **phone** | TEXT | NULL |
| **email** | CITEXT | NULL |
| **email\_password\_enc** | BYTEA | NULL — mot de passe e-mail chiffré (pgp\_sym\_encrypt), jamais exporté — RG-70 |
| **otp\_login** | TEXT | NULL — identifiant OTP |
| **otp\_password\_enc** | BYTEA | NULL — mot de passe OTP chiffré — RG-70 |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE — désactivé = plus proposé dans les nouveaux documents — RG-71 |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() — sert à « Client depuis … » (UC-30) |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Index : niu (UNIQUE), GIN trigramme sur lower(name) pour la recherche (RG-12). Le format du NIU est vérifié par l'API. Chaque affichage d'un mot de passe est inscrit au journal avec l'action affichage\_secret (RG-72).*

### Table : ref.supplier

*Fournisseur étranger ; ses informations forment l'en-tête de ses factures. UC-31, UC-32, RG-73 à RG-75.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **name** | TEXT | NOT NULL — ex. Textile House for EURO TRADE, s.r.o. |
| **country** | TEXT | NULL |
| **address** | TEXT | NULL |
| **tax\_ids** | TEXT | NULL — identifiants fiscaux imprimés (ICO, IČ DPH…) |
| **phone** | TEXT | NULL |
| **email** | CITEXT | NULL |
| **logo\_file\_id** | UUID | NULL, FK → core.file\_object(id) — PNG ou JPG, 2 Mo maximum — RG-73 |
| **number\_pattern** | TEXT | NULL — format attendu des n° de facture (expression régulière) ; un n° qui ne le suit pas donne un avertissement — RG-21 |
| **number\_example** | TEXT | NULL — exemple montré à l'agent (EX-000823-2026, 2026 00 407) |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Les coordonnées imprimées sur une facture sont copiées dans billing.invoice.supplier\_snapshot à son enregistrement (RG-74).*

### Table : ref.document\_template

*Modèles d'impression Word à balises, versionnés et téléversés par l'administrateur : un nouveau fournisseur ne demande aucun développement. UC-48, UC-09, RG-119, RG-120.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **kind** | ENUM ref.document\_kind | NOT NULL — proforma, commerciale, cotation, facture\_tdm, bulletin |
| **supplier\_id** | UUID | NULL, FK → ref.supplier(id) — NULL = modèle par défaut du type ; renseigné seulement pour proforma et commerciale |
| **version** | INTEGER | NOT NULL, CHECK (> 0) |
| **file\_id** | UUID | NOT NULL, FK → core.file\_object(id) — fichier .docx à balises |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT FALSE |
| **notes** | TEXT | NULL — ce qui a changé dans cette version |
| **uploaded\_by** | UUID | NULL, FK → core.app\_user(id) |
| **uploaded\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : UNIQUE NULLS NOT DISTINCT (kind, supplier\_id, version) ; un seul modèle actif par type et par fournisseur (index unique partiel sur is\_active) ; CHECK modèle de fournisseur seulement pour proforma et commerciale. Choix à l'impression : le modèle actif du fournisseur, sinon le modèle actif par défaut du type (RG-119).*

### Table : ref.supplier\_field

*Champs spécifiques d'un fournisseur, ajoutés par l'administrateur sans modifier la base ; leurs valeurs vont dans billing.invoice.extra ou billing.invoice\_line.extra. UC-48, RG-121.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **supplier\_id** | UUID | NOT NULL, FK → ref.supplier(id) ON DELETE CASCADE |
| **scope** | ENUM ref.field\_scope | NOT NULL — facture ou ligne |
| **key** | TEXT | NOT NULL, CHECK minuscules, chiffres et \_ (2 à 40 caractères) — nom de la balise {{ extra.\<key> }} |
| **label** | TEXT | NOT NULL — libellé affiché dans la saisie |
| **field\_type** | ENUM ref.field\_type | NOT NULL, DEFAULT 'texte' — texte, nombre, date, liste |
| **options** | TEXT\[\] | NULL — valeurs proposées ; obligatoire si et seulement si field\_type = liste |
| **is\_required** | BOOLEAN | NOT NULL, DEFAULT FALSE |
| **position** | SMALLINT | NOT NULL, DEFAULT 0 — ordre dans le formulaire |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE — désactiver garde les valeurs déjà saisies |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : UNIQUE (supplier\_id, scope, key). La validation des valeurs (type, obligatoire, liste) se fait dans l'API, au moment de l'enregistrement de la facture.*

### Table : ref.product

*Catalogue des marchandises proposées dans les lignes de factures ; le prix n'y figure pas, il se saisit sur chaque facture. UC-33, UC-07, RG-18, RG-76.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **label** | TEXT | UNIQUE, NOT NULL — libellé interne (ex. Friperie mixte 3e choix) — RG-76 |
| **description\_en** | TEXT | NOT NULL — description imprimée en anglais (Used mixed clothes 3rd choice) |
| **description\_fr** | TEXT | NULL — description imprimée en français |
| **hs\_code** | TEXT | NOT NULL — code SH tel qu'imprimé (63.09.00.00.00) |
| **unit** | TEXT | NOT NULL — unité imprimée (bals, bales…) |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

### Table : ref.quote\_fee

*Débours fixes et frais de dossier de la cotation, une ligne par frais ; seul l'administrateur en modifie les montants. UC-26, UC-45, RG-111.*

| Colonne | Type PostgreSQL | Description |
| --- | --- | --- |
| **code** | TEXT | PK — ex. taxe\_debarquement, acconage, frais\_dossier |
| **section** | ENUM ops.quote\_section | NOT NULL — debours ou prestation |
| **position** | SMALLINT | NOT NULL — ordre imprimé ; UNIQUE (section, position) |
| **label** | TEXT | NOT NULL — libellé imprimé |
| **amount** | NUMERIC(16,0) | NOT NULL, DEFAULT 0, CHECK (≥ 0) — montant en FCFA |
| **updated\_by** | UUID | NULL, FK → core.app\_user(id) |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Le script insère les huit frais : taxe de débarquement, acconage, relevage vide, frais de dossier acconier, pesée des conteneurs, transport ville, divers et frais de dossier. Leurs montants sont ceux de la cotation TDM 092 et l'administrateur peut les changer. Une cotation recopie ces montants dans ops.quotation\_line : changer un frais ne modifie pas les cotations déjà faites.*

## 5. Module 3 — Facturation (schéma billing)

### Table : billing.invoice

*Proforma ou facture commerciale, établie au nom du fournisseur pour un client. UC-07 à UC-12, RG-15 à RG-32, RG-74, RG-104.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **kind** | ENUM billing.invoice\_kind | NOT NULL — proforma ou commerciale |
| **number** | TEXT | NOT NULL — saisi par l'agent tel que donné par le fournisseur ou le client (CM 093/2026, EX-000823-2026) ; UNIQUE (kind, supplier\_id, number) — RG-15, RG-21 |
| **proforma\_id** | UUID | NULL, FK → billing.invoice(id) — obligatoire pour une commerciale, interdit pour une proforma — RG-22 |
| **supplier\_id** | UUID | NOT NULL, FK → ref.supplier(id) |
| **client\_id** | UUID | NOT NULL, FK → ref.client(id) |
| **issue\_date** | DATE | NOT NULL — date de la facture |
| **language** | ENUM billing.invoice\_language | NOT NULL, DEFAULT 'en' — langue imprimée |
| **incoterm** | ENUM billing.incoterm | NOT NULL, DEFAULT 'CIF' — EXW, FCA, FOB, CFR, CIF, DAP ; décide si le fret et l'assurance entrent dans le total — RG-124 |
| **currency** | ENUM core.currency\_code | NOT NULL, DEFAULT 'EUR' — RG-20 |
| **container\_count** | SMALLINT | NOT NULL, DEFAULT 1, CHECK (> 0) — RG-19 |
| **container\_size** | ENUM ops.container\_size | NOT NULL, DEFAULT '40' — RG-19 |
| **freight** | NUMERIC(14,2) | NOT NULL, DEFAULT 0, CHECK (≥ 0) — FREIGHT — RG-17 |
| **insurance** | NUMERIC(14,2) | NOT NULL, DEFAULT 0, CHECK (≥ 0) — INSURANCE — RG-17 |
| **origin\_country** | TEXT | NULL — pays d'origine imprimé |
| **loading\_port** | TEXT | NULL — port de chargement (non imprimé sur le modèle actuel) |
| **destination** | TEXT | NOT NULL, DEFAULT 'CAMEROON' |
| **payment\_terms** | TEXT | NULL — ex. 100% before loading. |
| **supplier\_snapshot** | JSONB | NULL — coordonnées du fournisseur figées à l'enregistrement — RG-74 |
| **client\_snapshot** | JSONB | NULL — coordonnées du client figées à l'enregistrement — RG-74 |
| **extra** | JSONB | NOT NULL, DEFAULT '{}', CHECK objet — valeurs des champs spécifiques du fournisseur (ex. lieu d'émission « Zulte ») — RG-121 |
| **status** | ENUM billing.invoice\_status | NOT NULL, DEFAULT 'brouillon' — brouillon, en\_cours, cloturee, validee, annulee |
| **closed\_at** | TIMESTAMPTZ | NULL — renseigné si et seulement si clôturée — RG-29 |
| **closed\_by** | UUID | NULL, FK → core.app\_user(id) — RG-30 |
| **cancelled\_at** | TIMESTAMPTZ | NULL — renseigné si et seulement si annulée — RG-31 |
| **cancelled\_by** | UUID | NULL, FK → core.app\_user(id) |
| **cancel\_reason** | TEXT | NULL — motif obligatoire d'une annulation — RG-31 |
| **created\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : UNIQUE (kind, supplier\_id, number) — RG-16, RG-21 ; CHECK commerciale ⇔ proforma\_id renseigné — RG-22 ; CHECK statut clôturé ⇔ closed\_at ; CHECK statut annulé ⇔ cancelled\_at et cancel\_reason ; les numéros sont saisis par l'agent, jamais générés. Chaque modification est écrite dans core.audit\_log avec les valeurs avant et après ; le détail de la facture l'affiche à l'administrateur (RG-104). Index : proforma\_id ; (client\_id, issue\_date DESC) ; supplier\_id WHERE kind = 'proforma'. Statuts utilisés : une proforma passe brouillon → en\_cours → cloturee ; une commerciale passe brouillon → validee ; les deux peuvent devenir annulee.*

### Table : billing.invoice\_line

*Ligne de marchandise d'une facture ; garde une copie des valeurs du catalogue. UC-07, UC-08, RG-17, RG-18, RG-76.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **invoice\_id** | UUID | NOT NULL, FK → billing.invoice(id) ON DELETE CASCADE |
| **position** | SMALLINT | NOT NULL — ordre d'affichage, UNIQUE (invoice\_id, position) |
| **product\_id** | UUID | NULL, FK → ref.product(id) — NULL pour « Autre produit… » |
| **description** | TEXT | NOT NULL — description imprimée, copiée — RG-18 |
| **hs\_code** | TEXT | NOT NULL — code SH imprimé |
| **packages** | INTEGER | NOT NULL, CHECK (≥ 0) — nombre de colis (balles) |
| **unit** | TEXT | NOT NULL — unité imprimée |
| **weight\_kg** | NUMERIC(12,2) | NOT NULL, CHECK (≥ 0) |
| **price\_basis** | ENUM billing.price\_basis | NOT NULL, DEFAULT 'kg' — prix au kg ou par colis — RG-122 |
| **unit\_price** | NUMERIC(12,4) | NOT NULL, CHECK (≥ 0) — prix par kg ou par colis selon price\_basis |
| **amount** | NUMERIC(14,2) | GÉNÉRÉ — round((weight\_kg si price\_basis = kg, sinon packages) × unit\_price, 2) — RG-17, RG-122 |
| **extra** | JSONB | NOT NULL, DEFAULT '{}', CHECK objet — champs spécifiques de niveau ligne — RG-121 |

*Index : invoice\_id. Total marchandises et total CIF ne sont pas stockés : ils se calculent à partir des lignes, du fret et de l'assurance, et la vue billing.v\_invoice\_totals les donne (RG-124).*

### Vue : billing.v\_proforma\_balance

*Reste de chaque proforma, calculé à la demande et jamais stocké. UC-08, UC-10, UC-32, RG-23, RG-24, RG-28, RG-75.*

| **Colonne** | **Description** |
| --- | --- |
| **proforma\_id, number, status** | Identité et statut de la proforma |
| **total\_packages, total\_kg, total\_amount** | Totaux de la proforma |
| **billed\_packages, billed\_kg, billed\_amount** | Somme des factures commerciales ni annulées ni en brouillon |
| **remaining\_packages, remaining\_kg, remaining\_amount** | Total − facturé |
| **commercial\_count** | Nombre de factures commerciales prises en compte |

*Testée : proforma 189/2026 (1 560 balles, 79 440 kg, 59 580,00 €) et facture EX-000823-2026 (520 balles) donnent un reste de 1 040 balles, 52 960 kg, 39 720,00 €. Le blocage RG-24 se fait dans la transaction d'enregistrement : verrou sur la proforma (SELECT … FOR UPDATE), lecture de la vue, puis insertion.*

### Vue : billing.v\_invoice\_totals

*Totaux imprimés sous les lignes d'une facture, quel que soit le fournisseur. UC-07, UC-08, UC-09, RG-17, RG-115, RG-124.*

| **Colonne** | **Description** |
| --- | --- |
| **invoice\_id, incoterm, currency** | Identité de la facture |
| **total\_packages, total\_kg** | Somme des colis et des poids |
| **packages\_by\_unit** | Colis par unité, en JSON — ex. {"balles": 373, "sacs": 100} |
| **goods\_amount** | Total marchandises (FOB) |
| **freight, insurance** | Fret et assurance saisis |
| **total\_amount** | Marchandises, + fret pour CFR, CIF et DAP, + assurance pour CIF et DAP |

*Testée sur la facture Eurofrip 2026 00 407 : 473 colis (373 balles, 100 sacs), 27 821 kg, 19 474,70 € FOB, total CIF 22 944,90 €.*

## 6. Module 4 — Dossiers, conteneurs et registre H.A.D (schéma ops)

### Table : ops.dossier

*Dossier TDM : une opération d'import pour un client. Pivot qui relie la ligne H.A.D, la cotation, les archives, les conteneurs et les documents SGS. UC-22, UC-26, RG-52.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **year** | SMALLINT | NOT NULL — année de numérotation |
| **seq\_no** | INTEGER | NOT NULL — attribué par core.next\_number('dossier', année) — RG-52 |
| **number** | TEXT | GÉNÉRÉ — « TDM 092 » |
| **client\_id** | UUID | NOT NULL, FK → ref.client(id) |
| **opened\_on** | DATE | NOT NULL — date d'ouverture |
| **bl\_number** | TEXT | NULL — B/L (ex. MEDUWO689196) |
| **vessel** | TEXT | NULL — navire ou vol (ex. MSC BAHRAIN II) |
| **origin\_port** | TEXT | NULL — provenance (ex. ANTWERPEN) |
| **arrival\_date** | DATE | NULL — date d'arrivée |
| **declaration\_type** | TEXT | NULL — IM4, IM5… |
| **dau\_number** | TEXT | NULL — n° de dossier douane DAU |
| **total\_packages** | INTEGER | NULL — total colis |
| **designation** | TEXT | NULL — ex. Articles de friperie |
| **weight\_kg** | NUMERIC(12,2) | NULL — poids volume, sert à la commission transit — RG-61 |
| **taxable\_value\_xaf** | NUMERIC(16,0) | NULL — valeur imposable en FCFA |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contrainte : UNIQUE (year, seq\_no). Index : client\_id.*

### Table : ops.container

*Conteneur suivi de l'attente à la sortie du port. UC-13 à UC-17, RG-25, RG-33 à RG-43, RG-105 à RG-108.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **container\_no** | TEXT | UNIQUE, NOT NULL — le format ISO 6346 est contrôlé par l'application, qui avertit sans refuser — RG-33 |
| **size** | ENUM ops.container\_size | NOT NULL, DEFAULT '40' |
| **client\_id** | UUID | NOT NULL, FK → ref.client(id) |
| **supplier\_id** | UUID | NULL, FK → ref.supplier(id) — fournisseur du conteneur — UC-13 |
| **bl\_number** | TEXT | NULL — n° de BL, facultatif ; avertissement s'il manque — RG-105 |
| **seal\_no** | TEXT | NULL — n° de scellé, imprimé sur la facture (ex. HO575943) — RG-123 |
| **proforma\_id** | UUID | NULL, FK → billing.invoice(id) — proforma d'origine (perspective, UC-13 A3) |
| **commercial\_invoice\_id** | UUID | UNIQUE, NULL, FK → billing.invoice(id) — un conteneur = une facture — RG-25 |
| **dossier\_id** | UUID | NULL, FK → ops.dossier(id) |
| **vessel** | TEXT | NULL — navire |
| **status** | ENUM ops.container\_status | NOT NULL, DEFAULT 'attendu' — attendu, arrive, sorti — RG-41 |
| **original\_expected\_date** | DATE | NULL — première date attendue, jamais modifiée une fois saisie ; avertissement si absente — RG-34, RG-105 |
| **expected\_date** | DATE | NULL — date attendue courante, modifiée par les reports — RG-36 |
| **arrival\_date** | DATE | NULL — date d'arrivée au port |
| **exit\_date** | DATE | NULL — date de sortie |
| **notes** | TEXT | NULL |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : CHECK sortie ≥ arrivée ; CHECK dates cohérentes avec le statut (attendu : ni arrivée ni sortie ; arrive : arrivée seule ; sorti : les deux) — RG-41. Index : (status, expected\_date) pour les retards (RG-36) ; client\_id ; supplier\_id. Chaque modification est journalisée dans core.audit\_log (RG-107). Le retard en jours n'est pas stocké : il se calcule à la lecture.*

### Table : ops.container\_reschedule

*Historique des reports de la date attendue, jamais supprimé. UC-15, RG-39, RG-40.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | BIGINT IDENTITY | PK |
| **container\_id** | UUID | NOT NULL, FK → ops.container(id) ON DELETE CASCADE |
| **old\_date** | DATE | NOT NULL — date attendue avant le report |
| **new\_date** | DATE | NOT NULL, CHECK (≠ old\_date) — nouvelle date |
| **reason** | TEXT | NULL — motif (retard du navire, transbordement, congestion au port, autre) |
| **created\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Index : (container\_id, created\_at DESC). L'API insère le report et met à jour container.expected\_date dans la même transaction, et refuse un report si le statut n'est pas « attendu » (RG-39).*

### Table : ops.container\_alert

*Alertes d'arrivée déjà envoyées, pour ne jamais envoyer deux fois la même échéance. UC-14, RG-106.*

| Colonne | Type PostgreSQL | Description |
| --- | --- | --- |
| **container\_id** | UUID | PK (avec expected\_date et days\_before), FK → ops.container(id) ON DELETE CASCADE |
| **expected\_date** | DATE | PK — date attendue au moment de l'alerte ; après un report, les alertes repartent |
| **days\_before** | SMALLINT | PK — échéance : 7, 3, 1… (core.company\_setting.arrival\_alert\_days) |
| **sent\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Une tâche planifiée passe chaque matin. Pour chaque échéance, elle liste les conteneurs « attendu » dont la date attendue tombe dans ce nombre de jours, envoie un e-mail et une notification push aux administrateurs et aux utilisateurs dont receives\_container\_alerts est vrai, puis écrit une ligne ici.*

### Vue : ops.v\_container\_port\_days

*Jours au port de chaque conteneur, pour le filtre et l'impression de la liste. UC-14, UC-16, RG-108.*

| Colonne | Description |
| --- | --- |
| container\_id, container\_no, status | Identité et statut du conteneur |
| arrival\_date, exit\_date | Dates d'arrivée et de sortie |
| days\_at\_port | NULL avant l'arrivée ; sinon coalesce(exit\_date, current\_date) − arrival\_date |

### Table : ops.had\_entry

*Ligne du registre H.A.D : une par dossier. Retenue et reçu sont calculés par la base. UC-22 à UC-25, RG-53 à RG-59, RG-109, RG-110. entry\_date est la date du dossier, saisie (RG-109) ; created\_at garde la date de saisie. Le montant proposé vient de core.company\_setting.had\_default\_amount (RG-110).*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **dossier\_id** | UUID | UNIQUE, NOT NULL, FK → ops.dossier(id) — une ligne par dossier — RG-55 |
| **entry\_date** | DATE | NOT NULL — détermine le mois du registre — RG-55 |
| **client\_niu** | TEXT | NULL — NIU copié de la fiche client ; NULL = « NIU manquant » — RG-54 |
| **dau\_number** | TEXT | NULL — n° de dossier douane DAU |
| **had\_amount** | NUMERIC(14,2) | NOT NULL, CHECK (≥ 0) — H.A.D afférents en FCFA, au centime — RG-56 |
| **withholding** | NUMERIC(14,2) | GÉNÉRÉ — round(had\_amount × 0,05 ; 2), au centime, sans arrondi au franc — RG-53 |
| **received** | NUMERIC(14,2) | GÉNÉRÉ — had\_amount − retenue = « HAD » du récapitulatif mensuel (RG-101) — RG-53 |
| **cancelled\_at** | TIMESTAMPTZ | NULL — annulation par un administrateur — RG-59 |
| **cancelled\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Index : entry\_date. Les totaux du mois et de l'année sont des sommes calculées à la lecture, jamais stockées (RG-57). Testé : H.A.D 274 144 → retenue 13 707,20, reçu 260 436,80, repris arrondi à 260 437 dans la cotation du dossier TDM 092 (RG-65).*

### Vue : ops.v\_had\_monthly\_recap

*Récapitulatif mensuel des dossiers, tel qu'il est imprimé chaque mois. UC-47, RG-101 à RG-103.*

| **Colonne** | **Description** |
| --- | --- |
| **month** | Premier jour du mois de la ligne (2026-11-01 pour novembre) |
| **rank** | N° imprimé : 1, 2, 3… dans l'ordre de la date puis du n° de dossier — RG-101 |
| **dossier\_number** | N° du dossier TDM |
| **client\_name** | Nom du client imprimé dans la colonne CLIENT |
| **entry\_date** | Date de la ligne au registre |
| **had\_amount, withholding** | H.A.D afférents et retenue douane |
| **received** | Montant imprimé dans la colonne HAD (après retenue) |

*Les lignes annulées sont exclues. Le total du document = sum(received) sur le mois (RG-102). Testée avec les 12 dossiers de novembre 2026 : mêmes lignes et mêmes montants que le document Word (de 260 436,8 à 304 669,75), total 3 193 372,55 FCFA, alors que le document fait à la main affichait 3 195 342,1.*

## 7. Module 5 — Cotations et archivage (schéma ops)

### Table : ops.quotation

*Cotation d'un dossier TDM, puis facture TDM avec les mêmes lignes. UC-26 à UC-28, RG-60 à RG-68, RG-111, RG-112.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **dossier\_id** | UUID | NOT NULL, FK → ops.dossier(id) |
| **place** | TEXT | NOT NULL, DEFAULT 'Douala' — lieu imprimé |
| **base\_date** | DATE | NOT NULL — date saisie, dont se déduisent les deux autres — RG-112 |
| **quote\_date** | DATE | NOT NULL — date de la cotation, proposée à base\_date + 14 jours — RG-112 |
| **proposed\_invoice\_date** | DATE | NULL — date de facture proposée, base\_date − 7 jours ; reprise dans invoice\_date à la transformation — RG-112 |
| **status** | ENUM ops.quotation\_status | NOT NULL, DEFAULT 'cotation' — cotation, facturee, annulee |
| **invoice\_year** | SMALLINT | NULL — année du n° de facture |
| **invoice\_seq\_no** | INTEGER | NULL — n° de facture, renseigné à la transformation — RG-66 |
| **invoice\_date** | DATE | NULL — date de la facture |
| **amount\_in\_words** | TEXT | NULL — total général en toutes lettres — RG-64 |
| **created\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : UNIQUE (invoice\_year, invoice\_seq\_no) — RG-66 ; CHECK statut « facturee » ⇔ n° et date de facture renseignés. Les totaux (débours, prestations, général) se calculent à partir des lignes, dans la vue ops.v\_quotation\_totals (RG-60). Une facture TDM reste modifiable par un utilisateur qui en a le droit ; chaque modification est écrite dans core.audit\_log et affichée dans son historique (RG-67).*

### Table : ops.quotation\_line

*Ligne de débours ou de prestation d'une cotation. UC-26, RG-60 à RG-63, RG-65, RG-111.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **quotation\_id** | UUID | NOT NULL, FK → ops.quotation(id) ON DELETE CASCADE |
| **section** | ENUM ops.quote\_section | NOT NULL — debours ou prestation |
| **position** | SMALLINT | NOT NULL — ordre ; UNIQUE (quotation\_id, section, position) |
| **label** | TEXT | NOT NULL — ex. Droits de douanes, Acconage, Avoir HAD, Commission transit |
| **amount** | NUMERIC(16,0) | NULL — FCFA ; NULL = ligne vide (Com./Débours 2 %, RG-62) ; négatif seulement pour l'avoir HAD — RG-63 |
| **source** | TEXT | NULL — origine du montant : 'fixe' (ref.quote\_fee, RG-111), 'droits' (12 108 698 proposé), 'had' (registre, RG-65), 'commission\_transit' (RG-61) ou 'saisie' |
| **is\_deduction** | BOOLEAN | NOT NULL, DEFAULT FALSE — vrai pour « Avoir HAD », soustrait du total débours — RG-60 |
| **fee\_code** | TEXT | NULL, FK → ref.quote\_fee(code) — frais fixe d'origine — RG-111 |

### Vue : ops.v\_quotation\_totals

*Totaux d'une cotation, calculés à partir de ses lignes. UC-26, RG-60.*

| Colonne | Description |
| --- | --- |
| quotation\_id | Cotation |
| total\_debours | Somme des débours − Avoir HAD (lignes is\_deduction) |
| total\_prestations | Frais de dossier + HAD + commission transit ; une ligne vide (NULL) compte pour 0 |

*Testée sur la cotation TDM 092 : droits de douane 12 892 229, frais fixes en base et avoir HAD 260 437 donnent 13 416 699 de débours ; frais de dossier 25 000, HAD 260 437 et commission 27 × 629 = 16 983 donnent 302 420 de prestations, comme le document Word.*

### Table : ops.archive\_folder

*Dossier archivé sous son n° de BL, classé par année et par mois. UC-18 à UC-21, RG-44, RG-45, RG-51.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **bl\_number** | TEXT | UNIQUE, NOT NULL — n° de BL — RG-44 |
| **client\_id** | UUID | NOT NULL, FK → ref.client(id) |
| **folder\_date** | DATE | NOT NULL — date saisie, détermine l'année et le mois de classement — RG-45 |
| **dossier\_id** | UUID | NULL, FK → ops.dossier(id) |
| **container\_id** | UUID | NULL, FK → ops.container(id) |
| **created\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Index : folder\_date (parcours par mois, UC-19), client\_id, GIN trigramme sur lower(bl\_number) (recherche, RG-51).*

### Table : ops.archive\_file

*Fichier d'un dossier archivé. Le retrait détache le fichier sans l'effacer. UC-18, UC-20, RG-46 à RG-50.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **folder\_id** | UUID | PK (avec file\_id), FK → ops.archive\_folder(id) ON DELETE CASCADE |
| **file\_id** | UUID | PK (avec folder\_id), FK → core.file\_object(id) |
| **label** | TEXT | NOT NULL — libellé affiché et nom dans le .zip (BL, Quittance, RVC…) — RG-49 |
| **added\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **removed\_at** | TIMESTAMPTZ | NULL — retrait par un utilisateur autorisé — RG-50 |
| **removed\_by** | UUID | NULL, FK → core.app\_user(id) |

*Index : GIN trigramme sur lower(label) (recherche de fichiers, UC-21). Les fichiers retirés n'apparaissent plus dans le dossier mais restent dans le stockage. L'API n'accepte que des PDF de 10 Mo au plus (RG-46).*

## 8. Module 6 — RH et paie (schéma hr)

### Table : hr.employee

*Fiche employé : dossier de paie, reliée à un compte de connexion. UC-34, UC-35, RG-77, RG-81, RG-82.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **matricule** | INTEGER | UNIQUE, NOT NULL — attribué dans l'ordre d'embauche — RG-77 |
| **civility** | TEXT | NOT NULL, CHECK IN ('M', 'Mme') |
| **full\_name** | TEXT | NOT NULL — nom et prénoms |
| **job\_title** | TEXT | NULL — emploi occupé |
| **department** | TEXT | NULL |
| **hire\_date** | DATE | NOT NULL — base du calcul de l'ancienneté — RG-81 |
| **social\_sec\_no\_enc** | BYTEA | NULL — n° de sécurité sociale chiffré — RG-82 |
| **base\_salary** | NUMERIC(14,0) | NOT NULL, CHECK (≥ 0) — salaire de base mensuel en FCFA |
| **monthly\_hours** | NUMERIC(7,3) | NOT NULL, DEFAULT 173,333 — horaire mensuel |
| **convention** | TEXT | DEFAULT 'CCN des transporteurs maritimes, transitaires et auxiliaires de transports' |
| **email** | CITEXT | NULL |
| **phone** | TEXT | NULL |
| **user\_id** | UUID | UNIQUE, NULL, FK → core.app\_user(id) — NULL pour un employé sans accès à l'outil (UC-34 A1) |
| **is\_active** | BOOLEAN | NOT NULL, DEFAULT TRUE |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |
| **updated\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

### Table : hr.payroll\_rate

*Taux de cotisation datés, avec parts salariale et patronale. UC-38, RG-83, RG-86, RG-88.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **code** | TEXT | NOT NULL — code imprimé sur le bulletin (300 crédit foncier salarial, 303 pension…) |
| **label** | TEXT | NOT NULL — désignation |
| **employee\_rate** | NUMERIC(7,4) | NOT NULL, DEFAULT 0 — taux salarial en % |
| **employer\_rate** | NUMERIC(7,4) | NOT NULL, DEFAULT 0 — taux patronal en % |
| **fixed\_amount** | NUMERIC(14,0) | NULL — montant fixe (redevance audiovisuelle, taxe de développement local) |
| **valid\_from** | DATE | NOT NULL — date d'effet — RG-88 |
| **valid\_to** | DATE | NULL, CHECK (> valid\_from) — NULL = en vigueur |

*Contrainte : UNIQUE (code, valid\_from). L'absence de chevauchement entre deux périodes d'un même code est vérifiée par l'API (RG-88). Les barèmes par tranche (IRPP, RAV, TDL) sont dans hr.tax\_bracket.*

### Table : hr.tax\_bracket

*Barèmes par tranche : IRPP (tranches annuelles, taux), redevance audiovisuelle et TDL (tranches du brut mensuel, montant fixe). Datés comme les taux, modifiables par l'administrateur. UC-36, UC-38, RG-116, RG-117.*

| Colonne | Type PostgreSQL | Description |
| --- | --- | --- |
| **id** | UUID | PK |
| **code** | TEXT | NOT NULL, CHECK (irpp, rav, tdl) |
| **lower\_bound** | NUMERIC(14,0) | NOT NULL — borne basse incluse |
| **upper\_bound** | NUMERIC(14,0) | NULL — borne haute incluse ; NULL = sans limite |
| **rate** | NUMERIC(7,4) | NULL — IRPP : taux de la tranche en % |
| **fixed\_amount** | NUMERIC(14,0) | NULL — RAV, TDL : montant mensuel de la tranche |
| **valid\_from** | DATE | NOT NULL — date d'effet — RG-88 |
| **valid\_to** | DATE | NULL — fin de validité |

*Contraintes : UNIQUE (code, lower\_bound, valid\_from) ; CHECK un taux ou un montant fixe, jamais les deux. Le script insère les barèmes 2026 (4 tranches IRPP, 12 RAV, 10 TDL). La fonction hr.irpp\_monthly(brut, pension, date) calcule l'IRPP mensuel : testée, elle redonne 15 573 pour un brut de 300 000 et 5 703 pour 150 000, comme les bulletins de mars 2026.*

### Table : hr.payslip

*Bulletin de paie mensuel. UC-36, UC-37, RG-84 à RG-87.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **employee\_id** | UUID | NOT NULL, FK → hr.employee(id) |
| **period\_start** | DATE | NOT NULL — période du |
| **period\_end** | DATE | NOT NULL, CHECK (≥ period\_start) — au |
| **pay\_date** | DATE | NULL — paiement le |
| **pay\_method** | ENUM hr.pay\_method | NOT NULL, DEFAULT 'virement' |
| **hours\_worked** | NUMERIC(7,3) | NULL |
| **gross** | NUMERIC(14,0) | NOT NULL — total brut |
| **employee\_charges** | NUMERIC(14,0) | NOT NULL — total des parts salariales |
| **employer\_charges** | NUMERIC(14,0) | NOT NULL — total des parts patronales |
| **net** | NUMERIC(14,0) | GÉNÉRÉ — gross − employee\_charges — RG-84 |
| **status** | ENUM hr.payslip\_status | NOT NULL, DEFAULT 'brouillon' — brouillon, valide, rectifie |
| **replaces\_id** | UUID | NULL, FK → hr.payslip(id) — bulletin remplacé par ce rectificatif — RG-85 |
| **comment** | TEXT | NULL |
| **validated\_at** | TIMESTAMPTZ | NULL — renseigné dès que le bulletin n'est plus un brouillon |
| **validated\_by** | UUID | NULL, FK → core.app\_user(id) |
| **created\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contraintes : index unique partiel (employee\_id, period\_start) WHERE status = 'valide' — un seul bulletin validé par période (RG-85) ; CHECK brouillon ⇔ validated\_at vide. Index : period\_start. Test de référence : mars 2026, brut 300 000, charges salariales 37 980, net généré 262 020.*

### Table : hr.payslip\_line

*Ligne de cotisation d'un bulletin, figée avec les taux appliqués. UC-36, RG-83.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **payslip\_id** | UUID | NOT NULL, FK → hr.payslip(id) ON DELETE CASCADE |
| **rate\_id** | UUID | NULL, FK → hr.payroll\_rate(id) — taux utilisé |
| **code** | TEXT | NOT NULL — copié du taux |
| **label** | TEXT | NOT NULL — copié du taux |
| **base** | NUMERIC(14,2) | NULL — base de calcul |
| **employee\_rate** | NUMERIC(7,4) | NULL |
| **employee\_amount** | NUMERIC(14,0) | NOT NULL, DEFAULT 0 — retenue salariale |
| **employer\_rate** | NUMERIC(7,4) | NULL |
| **employer\_amount** | NUMERIC(14,0) | NOT NULL, DEFAULT 0 — part patronale |

## 9. Module 7 — Analyse SGS (schéma sgs)

### Table : sgs.document

*PDF de la SGS déposé : D.I ou RVC, avec son en-tête. D.I et RVC d'un même dossier partagent le n° de D.I. UC-39, UC-42, RG-89, RG-90, RG-96.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **kind** | ENUM sgs.doc\_kind | NOT NULL — DI ou RVC, déterminé par le titre — RG-89 |
| **di\_number** | TEXT | NOT NULL — n° de D.I (ex. SGS-31555-12), relie D.I et RVC — RG-96 |
| **report\_number** | TEXT | NULL — RVC : n° de rapport (ex. CM2-LB-0002326) |
| **gu\_number** | TEXT | NULL — GU N° (ex. IM394218) |
| **doc\_date** | DATE | NULL — date du document |
| **expiry\_date** | DATE | NULL — D.I : date d'expiration |
| **importer\_name** | TEXT | NULL — importateur lu dans l'en-tête |
| **importer\_code** | TEXT | NULL — code importateur (NIU) |
| **client\_id** | UUID | NULL, FK → ref.client(id) — rattaché si le code est reconnu |
| **dossier\_id** | UUID | NULL, FK → ops.dossier(id) |
| **currency** | ENUM core.currency\_code | NULL — devise du FOB |
| **incoterm** | TEXT | NULL — RVC (ex. CFR) |
| **declared\_fob\_total** | NUMERIC(14,2) | NULL — RVC : FOB de l'opinion d'évaluation (ex. 17 528,06), sert au contrôle du total — RG-94 |
| **page\_count** | INTEGER | NULL — nombre de pages (300 maximum, RG-90) |
| **file\_id** | UUID | NOT NULL, FK → core.file\_object(id) — PDF conservé tel quel — RG-90 |
| **uploaded\_by** | UUID | NULL, FK → core.app\_user(id) |
| **uploaded\_at** | TIMESTAMPTZ | NOT NULL, DEFAULT now() |

*Contrainte : UNIQUE (kind, di\_number, file\_id). Index : di\_number. Un même fichier est reconnu par l'empreinte de core.file\_object (UC-39 A1). L'API refuse un PDF de plus de 50 Mo ; le nombre de pages n'est pas limité (RG-90).*

### Table : sgs.analysis

*Une exécution de l'analyse d'un document, versionnée. UC-39, UC-40, UC-44, RG-91, RG-98.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | UUID | PK |
| **document\_id** | UUID | NOT NULL, FK → sgs.document(id) ON DELETE CASCADE |
| **version** | SMALLINT | NOT NULL — 1, 2, 3… ; UNIQUE (document\_id, version) — RG-98 |
| **parser\_version** | TEXT | NOT NULL — version du lecteur utilisé |
| **status** | ENUM sgs.run\_status | NOT NULL, DEFAULT 'en\_attente' — en\_attente, en\_cours, terminee, echec, annulee |
| **pages\_done** | INTEGER | NOT NULL, DEFAULT 0 — avancement page par page — RG-91 |
| **line\_count** | INTEGER | NULL — lignes extraites |
| **fob\_total** | NUMERIC(14,2) | NULL — somme des FOB du détail |
| **qty\_total** | NUMERIC(14,3) | NULL — somme des quantités |
| **anomaly\_count** | INTEGER | NOT NULL, DEFAULT 0 — alimente le bandeau — RG-95 |
| **error** | TEXT | NULL — motif d'un échec (page et message) |
| **requested\_by** | UUID | NULL, FK → core.app\_user(id) — destinataire de la notification |
| **started\_at** | TIMESTAMPTZ | NULL |
| **finished\_at** | TIMESTAMPTZ | NULL |

### Table : sgs.line

*Article extrait d'un document. Table la plus volumineuse : environ 4 000 à 10 000 lignes par document. UC-40, UC-41, RG-92 à RG-95.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **id** | BIGINT IDENTITY | PK |
| **analysis\_id** | UUID | NOT NULL, FK → sgs.analysis(id) ON DELETE CASCADE |
| **page** | INTEGER | NOT NULL — page du PDF (index du fichier, pas le n° imprimé) |
| **rank\_in\_page** | SMALLINT | NOT NULL — rang dans la page ; UNIQUE (analysis\_id, page, rank\_in\_page) |
| **line\_no** | INTEGER | NULL — RVC : n° de ligne imprimé ; unique par analyse (index partiel) — RG-94 |
| **description** | TEXT | NULL — description, lignes du PDF regroupées |
| **hs\_code\_raw** | TEXT | NULL — code tel que lu (6402.99.00.000) — RG-93 |
| **hs\_code** | CHAR(11) | NULL — code normalisé à 11 chiffres ; NULL si illisible (anomalie) — RG-93 |
| **origin** | CHAR(2) | NULL — RVC : pays d'origine (CN, MM, KH, IN…) |
| **quantity** | NUMERIC(14,3) | NULL — quantité lue (« \*\*1.00 » → 1) |
| **unit** | TEXT | NULL — PCE, UNI… |
| **valuation\_method** | SMALLINT | NULL — RVC : colonne « Méth. » (1 = valeur transactionnelle) |
| **fob** | NUMERIC(14,2) | NULL — FOB en devise ; NULL = anomalie, compté à 0 dans le récap — RG-95 |
| **issue** | TEXT | NULL — anomalie de la ligne ; NULL si la ligne est correcte |
| **verified\_at** | TIMESTAMPTZ | NULL — anomalie marquée « vérifiée » — RG-95 |
| **verified\_by** | UUID | NULL, FK → core.app\_user(id) |
| **verification\_note** | TEXT | NULL — commentaire de vérification |

*Contrainte : CHECK une ligne ne peut être vérifiée que si elle a une anomalie. Index : (analysis\_id, hs\_code) pour le récap ; partiel (analysis\_id) WHERE issue IS NOT NULL pour les anomalies ; unique partiel (analysis\_id, line\_no) WHERE line\_no IS NOT NULL.*

### Table : sgs.check\_result

*Résultat de chaque contrôle d'une analyse. UC-41, RG-94, RG-95, RG-97.*

| **Colonne** | **Type PostgreSQL** | **Description** |
| --- | --- | --- |
| **analysis\_id** | UUID | PK (avec code), FK → sgs.analysis(id) ON DELETE CASCADE |
| **code** | TEXT | PK — hs\_11\_chiffres, quantite\_fob\_numeriques, lignes\_par\_page, numerotation\_continue, entete\_identique, pages\_sans\_texte, recap\_egal\_detail, total\_document |
| **status** | ENUM sgs.check\_status | NOT NULL — ok, anomalie, non\_applicable |
| **message** | TEXT | NOT NULL — explication affichée |
| **detail** | JSONB | NULL — pages et lignes concernées |
| **verified\_at** | TIMESTAMPTZ | NULL |
| **verified\_by** | UUID | NULL, FK → core.app\_user(id) |
| **verification\_note** | TEXT | NULL |

### Vues : sgs.v\_recap et sgs.v\_comparison

| **Vue** | **Colonnes** | **Usage** |
| --- | --- | --- |
| **sgs.v\_recap** | analysis\_id, hs\_code, occurrences, line\_numbers (tableau), pages (tableau), qty\_total, fob\_total, fob\_values (tableau) | Récap par position, nombre d'apparitions et n° de ligne où le code apparaît — UC-40, RG-92 |
| **sgs.v\_comparison** | di\_number, hs\_code, di\_occurrences, di\_fob, rvc\_occurrences, rvc\_fob, result | Comparaison sur la dernière analyse terminée de chaque document ; result = identique, ecart, absent\_di ou absent\_rvc — UC-42, RG-96 |

*Testées avec les lignes 24, 26 et 27 de la page 2 du RVC : le code 64029900000 sort avec 3 apparitions, lignes {24, 26, 27}, FOB 8,24.*

## 10. Types énumérés

Les listes fermées sont des types ENUM PostgreSQL. Ajouter une valeur se fait par une migration (ALTER TYPE … ADD VALUE) ; une liste qui doit changer souvent resterait en TEXT (motifs de report, libellés de fichiers).

| **Type** | **Valeurs** | **Utilisé par** |
| --- | --- | --- |
| core.user\_role | admin, utilisateur | app\_user.role — RG-78 |
| core.module\_code | facturation, cotation, conteneurs, archivage, had, sgs, referentiel, salaires, utilisateurs | user\_permission.module — RG-80 |
| core.audit\_action | creation, modification, suppression, export, affichage\_secret, connexion, echec\_connexion | audit\_log.action — RG-100 |
| core.currency\_code | EUR, USD, XAF | invoice.currency, product.currency, document.currency — RG-20 |
| billing.invoice\_kind | proforma, commerciale | invoice.kind |
| billing.invoice\_status | brouillon, en\_cours, cloturee, validee, annulee | invoice.status — RG-29, RG-31 |
| billing.invoice\_language | en, fr | invoice.language |
| billing.incoterm | EXW, FCA, FOB, CFR, CIF, DAP | invoice.incoterm — RG-124 |
| billing.price\_basis | kg, colis | invoice\_line.price\_basis — RG-122 |
| ref.document\_kind | proforma, commerciale, cotation, facture\_tdm, bulletin | document\_template.kind — RG-119 |
| ref.field\_type | texte, nombre, date, liste | supplier\_field.field\_type — RG-121 |
| ref.field\_scope | facture, ligne | supplier\_field.scope — RG-121 |
| ops.container\_size | 20, 40, 40HC | container.size, invoice.container\_size |
| ops.container\_status | attendu, arrive, sorti | container.status — RG-41 |
| ops.quotation\_status | cotation, facturee, annulee | quotation.status — RG-67 |
| ops.quote\_section | debours, prestation | quotation\_line.section — RG-60 |
| hr.pay\_method | virement, especes, cheque | payslip.pay\_method |
| hr.payslip\_status | brouillon, valide, rectifie | payslip.status — RG-85 |
| sgs.doc\_kind | DI, RVC | document.kind — RG-89 |
| sgs.run\_status | en\_attente, en\_cours, terminee, echec, annulee | analysis.status — RG-91 |
| sgs.check\_status | ok, anomalie, non\_applicable | check\_result.status — RG-94 |

## 11. Récapitulatif des 35 tables

Volume estimé pour une année d'activité de TDM. ★ = table à surveiller.

| **#** | **Table** | **Module** | **Volume** | **UC / RG principaux** |
| --- | --- | --- | --- | --- |
| **1** | **core.app\_user** | Socle | Faible (≈ 15) | UC-01 à UC-03, UC-34 · RG-01 à RG-09 |
| **2** | **core.user\_permission** | Socle | Faible | UC-34 · RG-10, RG-78, RG-80 |
| **3** | **core.login\_attempt** | Socle | Moyen | UC-01 · RG-03 |
| **4** | **core.password\_reset\_request** | Socle | Faible | UC-02 · RG-06, RG-07 |
| **5** | **core.audit\_log** | Socle | Élevé ★ | UC-46 · RG-100 |
| **6** | **core.number\_sequence** | Socle | Référence | RG-52, RG-66 |
| **7** | **core.company\_setting** | Socle | 1 ligne | UC-45 · RG-99 |
| **8** | **core.file\_object** | Socle | Élevé | UC-18, UC-39 · RG-47, RG-48 |
| **9** | **core.notification** | Socle | Moyen | UC-06 · RG-13, RG-14 |
| **10** | **ref.client** | Référentiel | Faible (≈ 100) | UC-29, UC-30 · RG-69 à RG-72 |
| **11** | **ref.supplier** | Référentiel | Faible | UC-31, UC-32 · RG-73 à RG-75 |
| **12** | **ref.product** | Référentiel | Référence | UC-33 · RG-18, RG-76 |
| **13** | **billing.invoice** | Facturation | Moyen (≈ 500) | UC-07 à UC-12 · RG-15 à RG-32 |
| **14** | **billing.invoice\_line** | Facturation | Moyen | UC-07, UC-08 · RG-17, RG-18 |
| **15** | **ops.dossier** | Opérations | Moyen (≈ 150) | UC-22, UC-26 · RG-52 |
| **16** | **ops.container** | Opérations | Moyen (≈ 400) | UC-13 à UC-17 · RG-33 à RG-43 |
| **17** | **ops.container\_reschedule** | Opérations | Moyen | UC-15 · RG-39, RG-40 |
| **18** | **ops.had\_entry** | Opérations | Moyen (≈ 150) | UC-22 à UC-25, UC-47 · RG-53 à RG-59, RG-101 |
| **19** | **ops.quotation** | Opérations | Moyen | UC-26 à UC-28 · RG-60 à RG-68 |
| **20** | **ops.quotation\_line** | Opérations | Moyen | UC-26 · RG-60 à RG-65 |
| **21** | **ops.archive\_folder** | Archivage | Moyen (≈ 300) | UC-18 à UC-21 · RG-44, RG-45 |
| **22** | **ops.archive\_file** | Archivage | Élevé (≈ 3 000) | UC-18, UC-20 · RG-46 à RG-50 |
| **23** | **hr.employee** | RH | Faible | UC-34, UC-35 · RG-77, RG-81, RG-82 |
| **24** | **hr.payroll\_rate** | RH | Référence | UC-38 · RG-83, RG-88 |
| **25** | **hr.payslip** | RH | Faible (≈ 60) | UC-36, UC-37 · RG-84 à RG-87 |
| **26** | **hr.payslip\_line** | RH | Moyen | UC-36 · RG-83 |
| **27** | **sgs.document** | Analyse SGS | Moyen (≈ 200) | UC-39, UC-42 · RG-89, RG-90, RG-96 |
| **28** | **sgs.analysis** | Analyse SGS | Moyen | UC-40, UC-44 · RG-91, RG-98 |
| **29** | **sgs.line** | Analyse SGS | Très élevé ★ (≈ 1 million) | UC-40, UC-41 · RG-92 à RG-95 |
| **30** | **sgs.check\_result** | Analyse SGS | Moyen | UC-41 · RG-94, RG-95, RG-97 |
| 31 | ref.quote\_fee | Référentiel | Référence (8 lignes) | UC-26, UC-45 · RG-111 |
| 32 | ops.container\_alert | Opérations | Moyen | UC-14 · RG-106 |
| 33 | hr.tax\_bracket | RH et paie | Référence (26 lignes) | UC-36, UC-38 · RG-116, RG-117 |
| 34 | ref.document\_template | Référentiel | Faible | UC-48, UC-09 · RG-119, RG-120 |
| 35 | ref.supplier\_field | Référentiel | Faible | UC-48 · RG-121 |

Vues : billing.v\_proforma\_balance (RG-23), ops.v\_had\_monthly\_recap (RG-101), ops.v\_container\_port\_days (RG-108), ops.v\_quotation\_totals (RG-60), sgs.v\_recap (RG-92), sgs.v\_comparison (RG-96), billing.v\_invoice\_totals (RG-124). Fonctions : core.next\_number (RG-52, RG-66), hr.irpp\_monthly (RG-116), core.set\_updated\_at (déclencheur sur les 12 tables qui ont updated\_at).

## 12. Points d'attention pour l'implémentation

### Contrôle des droits — couche applicative

Chaque route FastAPI déclare son module et son action (ex. conteneurs, Modifier). Une dépendance commune lit le rôle et core.user\_permission et refuse la requête sinon (RG-10, RG-78). L'interface masque les boutons non autorisés, mais le serveur reste le seul juge.

### Numérotation et blocage du reste dans une seule transaction

Enregistrer une facture commerciale se fait en une transaction : verrou sur la proforma (SELECT … FOR UPDATE), lecture du reste dans v\_proforma\_balance, refus si dépassement (RG-24), insertion. Les n° de proforma et de facture commerciale sont saisis par l'agent ; la contrainte UNIQUE (kind, supplier\_id, number) refuse un doublon (RG-16, RG-21). Deux agents ne peuvent ni dépasser le reste ni obtenir le même numéro.

### Chiffrement des secrets

Les mots de passe des clients et les n° de sécurité sociale sont chiffrés avec pgp\_sym\_encrypt et une clé lue depuis une variable d'environnement du serveur, jamais stockée en base. Le déchiffrement n'a lieu que dans la route d'affichage, qui écrit l'entrée affichage\_secret au journal (RG-72).

### Journal en ajout seul

L'application se connecte avec un rôle PostgreSQL qui n'a que INSERT et SELECT sur core.audit\_log et core.login\_attempt. login\_attempt n'a pas de clé étrangère, pour garder les tentatives sur des identifiants inconnus.

### Analyse SGS en tâche de fond

L'API crée la ligne sgs.analysis (en\_attente) puis dépose une tâche dans une file (par exemple Redis avec RQ ou Celery). Le processus de fond met à jour pages\_done au fil des pages, insère les lignes par lots (COPY ou insertions groupées), puis écrit les contrôles et passe l'analyse à terminee. La bibliothèque de lecture (pdfplumber) reste indépendante de la base.

### Volume de sgs.line

Avec environ 5 000 lignes par document et 200 documents par an, la table atteint environ un million de lignes par an. Les index (analysis\_id, hs\_code) suffisent ; au-delà de quelques millions, partitionner par analysis\_id ou purger les anciennes versions d'analyse (RG-98 garde les versions, mais une purge des versions remplacées depuis plus d'un an reste possible).

### Recherche sans accents

Les index GIN trigramme couvrent la recherche approchée sur les noms de clients, les n° de BL et les libellés de fichiers. Pour ignorer les accents (RG-12, RG-51), ajouter l'extension unaccent avec une fonction immuable dans une migration suivante.

### Fichiers et sauvegardes

La base et le stockage de fichiers se sauvegardent ensemble chaque nuit (pg\_dump et copie du dossier ou du stockage objet). Un fichier référencé dans core.file\_object ne doit jamais être effacé du stockage.

### Migrations Alembic

1. Migration 0001 : extensions, schémas, types communs, socle (core) et référentiel (ref).
2. Une migration par module, dans l'ordre de livraison.
3. Données initiales : compte administrateur, paramètres de TDM, frais fixes de la cotation (ref.quote\_fee), taux de cotisation, catalogue de produits.
4. Reprise : clients, puis registre H.A.D 2026 depuis l'Excel après correction de ses anomalies.

## 13. Script SQL complet

Le script crée en une seule transaction les 3 extensions, 6 schémas, 21 types, 35 tables, 7 vues, 3 fonctions, 86 index (clés comprises) et 12 déclencheurs. Exécuté sans erreur sur une base PostgreSQL 16 vide, il a ensuite été testé avec des données :

| **Test** | **Résultat obtenu** |
| --- | --- |
| Numéros saisis par l'agent | 189/2026 et EX-000823-2026 |
| Proforma en brouillon | Enregistrée avec le n° du fournisseur CM 093/2026 |
| Reste de la proforma 189/2026 après une facture de 520 balles | 1 040 balles, 52 960 kg, 39 720,00 € |
| H.A.D 274 144 | Retenue 13 707,20, reçu 260 436,80 |
| Conteneur « sorti » sans dates | Refusé par la contrainte |
| Facture commerciale sans proforma | Refusée par la contrainte |
| Récap SGS, lignes RVC 24, 26, 27 | 64029900000 : 3 apparitions, lignes {24, 26, 27}, FOB 8,24 |
| Comparaison D.I / RVC | Statuts absent\_di, ecart et absent\_rvc corrects |
| Mise à jour d'une fiche client | updated\_at mis à jour par le déclencheur |
| Récapitulatif de novembre 2026 (12 dossiers) | Mêmes lignes et montants que le document Word ; total 3 193 372,55 FCFA |
| N° EX-000823-2026 saisi deux fois | Refusé par UNIQUE (kind, number) |
| Conteneur ABC123 sans date ni BL, arrivé il y a 12 jours | Accepté ; v\_container\_port\_days donne 12 jours |
| Cotation TDM 092 refaite avec les frais fixes en base, droits 12 892 229, avoir HAD 260 437, commission 27 × 629 | Débours 13 416 699 ; prestations 302 420, comme le document Word ; la ligne 2 % vide compte pour 0 |
| IRPP, CAC, RAV, TDL pour des bruts de 150 000 et 300 000 | 5 703 / 570 / 1 950 / 1 000 et 15 573 / 1 557 / 3 250 / 2 000, comme les bulletins de mars 2026 |
| Facture Eurofrip 2026 00 407 (CIF, 373 balles + 100 sacs à 0,70 €/kg, transport 3 137,20, assurance 333,00) | 473 colis, 27 821 kg, FOB 19 474,70 €, CIF 22 944,90 € ; colis par unité {balles: 373, sacs: 100} |
| Ligne au colis : 10 sacs à 12,50 € | Montant 125,00 € |
| Conteneur MSNU761534/7 en 40HC avec scellé HO575943 | Accepté |
| Format attendu Eurofrip ^\\d{4} \\d{2} \\d{3}$ | « 2026 00 407 » conforme, « EX-1 » non conforme (avertissement applicatif) |
| Modèles d'impression : deux versions actives pour Eurofrip, modèle fournisseur pour une cotation | Refusés ; le modèle choisi pour Eurofrip est le sien, sinon celui par défaut |
| Champ spécifique de type liste sans valeurs, clé « Mauvaise Clé », extra non objet | Refusés par les contraintes |

```sql
-- Transit des Montagnes : schéma de base de données v1.0 (PostgreSQL 15+)
-- Aligné sur la spécification des cas d'utilisation v1.0 (UC-01 à UC-47, RG-01 à RG-124).
-- Un schéma PostgreSQL par domaine ; montants en numeric, jamais en float.

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;   -- gen_random_uuid(), chiffrement des secrets
CREATE EXTENSION IF NOT EXISTS citext;     -- e-mails et identifiants insensibles à la casse
CREATE EXTENSION IF NOT EXISTS pg_trgm;    -- recherche approchée (RG-12, RG-51)

CREATE SCHEMA IF NOT EXISTS core;    -- socle : utilisateurs, droits, journal, séquences, fichiers
CREATE SCHEMA IF NOT EXISTS ref;     -- référentiel : clients, fournisseurs, produits
CREATE SCHEMA IF NOT EXISTS billing; -- proformas, factures commerciales
CREATE SCHEMA IF NOT EXISTS ops;     -- dossiers, conteneurs, H.A.D, cotations, archivage
CREATE SCHEMA IF NOT EXISTS hr;      -- employés, paie
CREATE SCHEMA IF NOT EXISTS sgs;     -- analyse des documents SGS

-- ---------------------------------------------------------------- types
CREATE TYPE core.user_role        AS ENUM ('admin', 'utilisateur');
CREATE TYPE core.module_code      AS ENUM ('facturation', 'cotation', 'conteneurs', 'archivage', 'had',
                                           'sgs', 'referentiel', 'salaires', 'utilisateurs');
CREATE TYPE core.audit_action     AS ENUM ('creation', 'modification', 'suppression', 'export',
                                           'affichage_secret', 'connexion', 'echec_connexion');
CREATE TYPE core.currency_code    AS ENUM ('EUR', 'USD', 'XAF');
CREATE TYPE billing.invoice_kind     AS ENUM ('proforma', 'commerciale');
CREATE TYPE billing.invoice_status   AS ENUM ('brouillon', 'en_cours', 'cloturee', 'validee', 'annulee');
CREATE TYPE billing.invoice_language AS ENUM ('en', 'fr');
CREATE TYPE billing.incoterm         AS ENUM ('EXW', 'FCA', 'FOB', 'CFR', 'CIF', 'DAP');
CREATE TYPE billing.price_basis      AS ENUM ('kg', 'colis');           -- RG-122
CREATE TYPE ref.document_kind     AS ENUM ('proforma', 'commerciale', 'cotation', 'facture_tdm', 'bulletin');
CREATE TYPE ref.field_type        AS ENUM ('texte', 'nombre', 'date', 'liste');
CREATE TYPE ref.field_scope       AS ENUM ('facture', 'ligne');
CREATE TYPE ops.container_size    AS ENUM ('20', '40', '40HC');
CREATE TYPE ops.container_status  AS ENUM ('attendu', 'arrive', 'sorti');
CREATE TYPE ops.quotation_status  AS ENUM ('cotation', 'facturee', 'annulee');
CREATE TYPE ops.quote_section     AS ENUM ('debours', 'prestation');
CREATE TYPE hr.pay_method         AS ENUM ('virement', 'especes', 'cheque');
CREATE TYPE hr.payslip_status     AS ENUM ('brouillon', 'valide', 'rectifie');
CREATE TYPE sgs.doc_kind          AS ENUM ('DI', 'RVC');
CREATE TYPE sgs.run_status        AS ENUM ('en_attente', 'en_cours', 'terminee', 'echec', 'annulee');
CREATE TYPE sgs.check_status      AS ENUM ('ok', 'anomalie', 'non_applicable');

-- ---------------------------------------------------------------- core
CREATE TABLE core.app_user (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  login           citext NOT NULL UNIQUE,
  password_hash   text   NOT NULL,                 -- Argon2
  role            core.user_role NOT NULL DEFAULT 'utilisateur',
  is_active       boolean NOT NULL DEFAULT true,
  must_change_password boolean NOT NULL DEFAULT true,   -- RG-05
  temp_password_expires_at timestamptz,                 -- RG-06 : 72 h
  password_changed_at timestamptz,
  failed_logins   smallint NOT NULL DEFAULT 0,
  locked_until    timestamptz,
  last_login_at   timestamptz,
  receives_container_alerts boolean NOT NULL DEFAULT false,   -- RG-106 (désigné par l'administrateur)
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE core.user_permission (
  user_id     uuid NOT NULL REFERENCES core.app_user(id) ON DELETE CASCADE,
  module      core.module_code NOT NULL,
  can_view    boolean NOT NULL DEFAULT false,
  can_create  boolean NOT NULL DEFAULT false,
  can_update  boolean NOT NULL DEFAULT false,
  can_delete  boolean NOT NULL DEFAULT false,
  PRIMARY KEY (user_id, module),
  CHECK (can_view OR NOT (can_create OR can_update OR can_delete))
);

-- Tentatives de connexion, réussies ou non (RG-03) ; pas de FK pour rester intact
CREATE TABLE core.login_attempt (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  at          timestamptz NOT NULL DEFAULT now(),
  login       text NOT NULL,                       -- identifiant tel que saisi
  user_id     uuid,                                -- NULL si identifiant inconnu
  success     boolean NOT NULL,
  ip          inet,
  user_agent  text
);

-- Demandes de réinitialisation traitées par un administrateur (UC-02)
CREATE TABLE core.password_reset_request (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       uuid NOT NULL REFERENCES core.app_user(id) ON DELETE CASCADE,
  requested_at  timestamptz NOT NULL DEFAULT now(),
  handled_by    uuid REFERENCES core.app_user(id),
  handled_at    timestamptz,
  CHECK ((handled_by IS NULL) = (handled_at IS NULL))
);
CREATE UNIQUE INDEX password_reset_one_pending
  ON core.password_reset_request (user_id) WHERE handled_at IS NULL;

CREATE TABLE core.audit_log (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  at          timestamptz NOT NULL DEFAULT now(),
  user_id     uuid REFERENCES core.app_user(id),
  action      core.audit_action NOT NULL,
  entity      text NOT NULL,                       -- ex. 'billing.invoice'
  entity_id   text,
  before      jsonb,
  after       jsonb,
  ip          inet
);

-- Séquences de numérotation par code et par année (dossier TDM, facture TDM)
CREATE TABLE core.number_sequence (
  code        text     NOT NULL,                   -- 'dossier', 'facture_tdm'
  year        smallint NOT NULL,
  last_value  integer  NOT NULL DEFAULT 0,
  PRIMARY KEY (code, year)
);

CREATE OR REPLACE FUNCTION core.next_number(p_code text, p_year smallint)
RETURNS integer LANGUAGE sql AS $$
  INSERT INTO core.number_sequence (code, year, last_value) VALUES (p_code, p_year, 1)
  ON CONFLICT (code, year) DO UPDATE SET last_value = core.number_sequence.last_value + 1
  RETURNING last_value;
$$;

CREATE TABLE core.company_setting (
  id            smallint PRIMARY KEY DEFAULT 1 CHECK (id = 1),   -- une seule ligne
  name          text NOT NULL,
  rccm          text,
  niu           text,
  social_sec_no text,
  po_box        text,
  phone         text,
  email         citext,
  signatory_title text NOT NULL DEFAULT 'LA DIRECTION',
  signatory     text,                                -- « TAME NOUMBI Pascal Blaise »
  transit_factor numeric(10,2) NOT NULL DEFAULT 629, -- tarif CDA de la commission transit, RG-61
  port_alert_days smallint NOT NULL DEFAULT 5,       -- RG-13
  arrival_alert_days smallint[] NOT NULL DEFAULT '{7,3,1}',     -- RG-106 : alertes avant la date attendue
  had_default_amount numeric(14,2) NOT NULL DEFAULT 274111,      -- RG-110
  customs_duty_default numeric(16,0) NOT NULL DEFAULT 12108698,  -- RG-111
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE core.file_object (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  storage_key    text   NOT NULL UNIQUE,            -- chemin dans le stockage de fichiers
  original_name  text   NOT NULL,
  mime_type      text   NOT NULL,
  size_bytes     bigint NOT NULL CHECK (size_bytes >= 0),
  sha256         char(64) NOT NULL,
  uploaded_by    uuid REFERENCES core.app_user(id),
  uploaded_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE core.notification (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id     uuid NOT NULL REFERENCES core.app_user(id) ON DELETE CASCADE,
  kind        text NOT NULL,                       -- 'conteneur_retard', 'analyse_terminee'…
  message     text NOT NULL,
  link        text,
  created_at  timestamptz NOT NULL DEFAULT now(),
  read_at     timestamptz
);

-- ---------------------------------------------------------------- ref
CREATE TABLE ref.client (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name                text NOT NULL,
  niu                 text UNIQUE,
  address             text,
  phone               text,
  email               citext,
  email_password_enc  bytea,                       -- chiffré (pgp_sym_encrypt), jamais exporté
  otp_login           text,
  otp_password_enc    bytea,
  is_active           boolean NOT NULL DEFAULT true,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ref.supplier (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name          text NOT NULL,
  country       text,
  address       text,
  tax_ids       text,                              -- « ICO: … IČ DPH: … »
  phone         text,
  email         citext,
  logo_file_id  uuid REFERENCES core.file_object(id),
  number_pattern text,                             -- format attendu du n° de facture (expression régulière), avertissement seul (RG-21)
  number_example text,                             -- exemple affiché à l'agent : « EX-000823-2026 », « 2026 00 407 »
  is_active     boolean NOT NULL DEFAULT true,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

-- Modèles d'impression versionnés, téléversés par l'administrateur, sans code (RG-119, RG-120)
CREATE TABLE ref.document_template (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind         ref.document_kind NOT NULL,
  supplier_id  uuid REFERENCES ref.supplier(id),    -- NULL = modèle par défaut du type
  version      integer NOT NULL CHECK (version > 0),
  file_id      uuid NOT NULL REFERENCES core.file_object(id),   -- fichier Word à balises
  is_active    boolean NOT NULL DEFAULT false,
  notes        text,
  uploaded_by  uuid REFERENCES core.app_user(id),
  uploaded_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE NULLS NOT DISTINCT (kind, supplier_id, version),
  CHECK (supplier_id IS NULL OR kind IN ('proforma', 'commerciale'))
);
CREATE UNIQUE INDEX document_template_one_active
  ON ref.document_template (kind, coalesce(supplier_id, '00000000-0000-0000-0000-000000000000'::uuid))
  WHERE is_active;

-- Champs spécifiques à un fournisseur, saisis dans invoice.extra / invoice_line.extra (RG-121)
CREATE TABLE ref.supplier_field (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  supplier_id  uuid NOT NULL REFERENCES ref.supplier(id) ON DELETE CASCADE,
  scope        ref.field_scope NOT NULL,
  key          text NOT NULL CHECK (key ~ '^[a-z][a-z0-9_]{1,39}$'),   -- nom de la balise : {{ extra.<key> }}
  label        text NOT NULL,
  field_type   ref.field_type NOT NULL DEFAULT 'texte',
  options      text[],                              -- valeurs proposées si field_type = 'liste'
  is_required  boolean NOT NULL DEFAULT false,
  position     smallint NOT NULL DEFAULT 0,
  is_active    boolean NOT NULL DEFAULT true,
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (supplier_id, scope, key),
  CHECK ((field_type = 'liste') = (options IS NOT NULL AND cardinality(options) > 0))
);

CREATE TABLE ref.product (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  label              text NOT NULL UNIQUE,         -- « Friperie mixte 3e choix »
  description_en     text NOT NULL,                -- « Used mixed clothes 3rd choice »
  description_fr     text,
  hs_code            text NOT NULL,                -- tel qu'imprimé : 63.09.00.00.00
  unit               text NOT NULL,                -- bals, bales… ; pas de prix (RG-18)
  is_active          boolean NOT NULL DEFAULT true,
  updated_at         timestamptz NOT NULL DEFAULT now()
);

-- Débours fixes et frais de dossier de la cotation, modifiables par l'administrateur seul (RG-111)
CREATE TABLE ref.quote_fee (
  code        text PRIMARY KEY,                    -- 'taxe_debarquement', 'acconage'…
  section     ops.quote_section NOT NULL,
  position    smallint NOT NULL,
  label       text NOT NULL,                       -- libellé imprimé
  amount      numeric(16,0) NOT NULL DEFAULT 0 CHECK (amount >= 0),
  updated_by  uuid REFERENCES core.app_user(id),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (section, position)
);
INSERT INTO ref.quote_fee (code, section, position, label, amount) VALUES
  ('taxe_debarquement', 'debours', 2, 'Taxe de débarquement', 99897),
  ('acconage',          'debours', 3, 'Acconage', 298000),
  ('relevage_vide',     'debours', 4, 'Relevage vide', 26235),
  ('frais_acconier',    'debours', 5, 'Frais de dossier acconier', 38850),
  ('pesee',             'debours', 6, 'Frais de pesée des conteneurs', 11925),
  ('transport_ville',   'debours', 7, 'Transport ville (Livraison)', 160000),
  ('divers',            'debours', 8, 'Divers frais', 150000),
  ('frais_dossier',     'prestation', 1, 'Frais de dossier', 25000);

-- ---------------------------------------------------------------- billing
CREATE TABLE billing.invoice (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind              billing.invoice_kind NOT NULL,
  number            text NOT NULL,                   -- saisi par l'agent, tel que fourni (RG-15, RG-16, RG-21)
  proforma_id       uuid REFERENCES billing.invoice(id),   -- commerciale -> sa proforma
  supplier_id       uuid NOT NULL REFERENCES ref.supplier(id),
  client_id         uuid NOT NULL REFERENCES ref.client(id),
  issue_date        date NOT NULL,
  language          billing.invoice_language NOT NULL DEFAULT 'en',
  currency          core.currency_code NOT NULL DEFAULT 'EUR',
  container_count   smallint NOT NULL DEFAULT 1 CHECK (container_count > 0),
  container_size    ops.container_size NOT NULL DEFAULT '40',
  incoterm          billing.incoterm NOT NULL DEFAULT 'CIF',
  freight           numeric(14,2) NOT NULL DEFAULT 0 CHECK (freight >= 0),
  insurance         numeric(14,2) NOT NULL DEFAULT 0 CHECK (insurance >= 0),
  origin_country    text,
  loading_port      text,
  destination       text NOT NULL DEFAULT 'CAMEROON',
  payment_terms     text,
  supplier_snapshot jsonb,                           -- coordonnées imprimées, figées (RG-74)
  client_snapshot   jsonb,
  extra             jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(extra) = 'object'),   -- champs spécifiques (RG-121)
  status            billing.invoice_status NOT NULL DEFAULT 'brouillon',
  closed_at         timestamptz,
  closed_by         uuid REFERENCES core.app_user(id),
  cancelled_at      timestamptz,
  cancelled_by      uuid REFERENCES core.app_user(id),
  cancel_reason     text,
  created_by        uuid REFERENCES core.app_user(id),
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  UNIQUE (kind, supplier_id, number),
  CHECK ((kind = 'commerciale') = (proforma_id IS NOT NULL)),
  CHECK (kind = 'commerciale' OR container_count >= 1),
  CHECK ((status = 'cloturee') = (closed_at IS NOT NULL)),
  CHECK ((status = 'annulee') = (cancelled_at IS NOT NULL AND cancel_reason IS NOT NULL))
);

CREATE TABLE billing.invoice_line (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id    uuid NOT NULL REFERENCES billing.invoice(id) ON DELETE CASCADE,
  position      smallint NOT NULL,
  product_id    uuid REFERENCES ref.product(id),
  description   text NOT NULL,                     -- copiée au moment de la saisie
  hs_code       text NOT NULL,
  packages      integer NOT NULL CHECK (packages >= 0),   -- balles
  unit          text NOT NULL,
  weight_kg     numeric(12,2) NOT NULL CHECK (weight_kg >= 0),
  price_basis   billing.price_basis NOT NULL DEFAULT 'kg',          -- RG-122
  unit_price    numeric(12,4) NOT NULL CHECK (unit_price >= 0),     -- € par kg ou par colis
  amount        numeric(14,2) GENERATED ALWAYS AS
                  (round(CASE price_basis WHEN 'kg' THEN weight_kg ELSE packages END * unit_price, 2)) STORED,
  extra         jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(extra) = 'object'),
  UNIQUE (invoice_id, position)
);

-- ---------------------------------------------------------------- ops
-- Dossier TDM : une opération d'import pour un client (relie H.A.D, cotation, archives, conteneurs)
CREATE TABLE ops.dossier (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  year               smallint NOT NULL,
  seq_no             integer  NOT NULL,
  number             text GENERATED ALWAYS AS ('TDM ' || lpad(seq_no::text, 3, '0')) STORED,
  client_id          uuid NOT NULL REFERENCES ref.client(id),
  opened_on          date NOT NULL,
  bl_number          text,
  vessel             text,
  origin_port        text,
  arrival_date       date,
  declaration_type   text,                          -- IM4, IM5…
  dau_number         text,
  total_packages     integer,
  designation        text,
  weight_kg          numeric(12,2),
  taxable_value_xaf  numeric(16,0),
  created_at         timestamptz NOT NULL DEFAULT now(),
  UNIQUE (year, seq_no)
);

CREATE TABLE ops.container (
  id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  container_no           text NOT NULL UNIQUE,         -- format ISO 6346 contrôlé par l'appli : avertissement (RG-33)
  size                   ops.container_size NOT NULL DEFAULT '40',
  client_id              uuid NOT NULL REFERENCES ref.client(id),
  supplier_id            uuid REFERENCES ref.supplier(id),
  bl_number              text,
  seal_no                text,                          -- n° de scellé, imprimé sur la facture (RG-123)
  proforma_id            uuid REFERENCES billing.invoice(id),            -- perspective (UC-13 A3)
  commercial_invoice_id  uuid UNIQUE REFERENCES billing.invoice(id),     -- 1 conteneur = 1 facture
  dossier_id             uuid REFERENCES ops.dossier(id),                -- perspective (UC-13 A2)
  vessel                 text,
  status                 ops.container_status NOT NULL DEFAULT 'attendu',
  original_expected_date date,                          -- facultative : avertissement si absente (RG-105)
  expected_date          date,
  arrival_date           date,
  exit_date              date,
  notes                  text,
  created_at             timestamptz NOT NULL DEFAULT now(),
  updated_at             timestamptz NOT NULL DEFAULT now(),
  CHECK (exit_date IS NULL OR (arrival_date IS NOT NULL AND exit_date >= arrival_date)),
  CHECK ((status = 'attendu' AND arrival_date IS NULL AND exit_date IS NULL)
      OR (status = 'arrive'  AND arrival_date IS NOT NULL AND exit_date IS NULL)
      OR (status = 'sorti'   AND arrival_date IS NOT NULL AND exit_date IS NOT NULL))
);

CREATE TABLE ops.container_reschedule (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  container_id  uuid NOT NULL REFERENCES ops.container(id) ON DELETE CASCADE,
  old_date      date NOT NULL,
  new_date      date NOT NULL,
  reason        text,
  created_by    uuid REFERENCES core.app_user(id),
  created_at    timestamptz NOT NULL DEFAULT now(),
  CHECK (new_date <> old_date)
);

-- Alertes d'arrivée envoyées (RG-106) : évite d'envoyer deux fois la même échéance
CREATE TABLE ops.container_alert (
  container_id   uuid NOT NULL REFERENCES ops.container(id) ON DELETE CASCADE,
  expected_date  date NOT NULL,                    -- date attendue au moment de l'alerte
  days_before    smallint NOT NULL,                -- 7, 3, 1…
  sent_at        timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (container_id, expected_date, days_before)
);

-- Registre H.A.D : une ligne par dossier ; retenue et reçu calculés
CREATE TABLE ops.had_entry (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  dossier_id    uuid NOT NULL UNIQUE REFERENCES ops.dossier(id),
  entry_date    date NOT NULL,                     -- date du dossier, saisie (RG-109) ; created_at = date de saisie
  client_niu    text,                              -- copie du NIU au moment de la saisie
  dau_number    text,
  had_amount    numeric(14,2) NOT NULL CHECK (had_amount >= 0),
  withholding   numeric(14,2) GENERATED ALWAYS AS (round(had_amount * 0.05, 2)) STORED,
  received      numeric(14,2) GENERATED ALWAYS AS (had_amount - round(had_amount * 0.05, 2)) STORED,   -- « HAD » du récapitulatif
  cancelled_at  timestamptz,                       -- annulation par un administrateur (RG-59)
  cancelled_by  uuid REFERENCES core.app_user(id),
  created_by    uuid REFERENCES core.app_user(id),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ops.quotation (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  dossier_id         uuid NOT NULL REFERENCES ops.dossier(id),
  place              text NOT NULL DEFAULT 'Douala',
  base_date          date NOT NULL,                  -- date saisie (RG-112)
  quote_date         date NOT NULL,                  -- proposée : base_date + 14 jours
  proposed_invoice_date date,                        -- proposée : base_date − 7 jours
  status             ops.quotation_status NOT NULL DEFAULT 'cotation',
  invoice_year       smallint,
  invoice_seq_no     integer,
  invoice_date       date,
  amount_in_words    text,
  created_by         uuid REFERENCES core.app_user(id),
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  UNIQUE (invoice_year, invoice_seq_no),
  CHECK ((status = 'facturee') = (invoice_seq_no IS NOT NULL AND invoice_date IS NOT NULL))
);

CREATE TABLE ops.quotation_line (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quotation_id  uuid NOT NULL REFERENCES ops.quotation(id) ON DELETE CASCADE,
  section       ops.quote_section NOT NULL,
  position      smallint NOT NULL,
  label         text NOT NULL,                     -- « Droits de douanes », « Avoir HAD »…
  amount        numeric(16,0),                     -- FCFA ; NULL = ligne vide (Com./Débours 2 %, RG-62)
  is_deduction  boolean NOT NULL DEFAULT false,    -- « Avoir HAD » : soustrait du total débours (RG-60)
  source        text,                              -- 'fixe', 'had', 'commission_transit', 'droits', 'saisie'
  fee_code      text REFERENCES ref.quote_fee(code),
  UNIQUE (quotation_id, section, position)
);

CREATE TABLE ops.archive_folder (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bl_number     text NOT NULL UNIQUE,
  client_id     uuid NOT NULL REFERENCES ref.client(id),
  folder_date   date NOT NULL,                     -- sert au classement année / mois
  dossier_id    uuid REFERENCES ops.dossier(id),
  container_id  uuid REFERENCES ops.container(id),
  created_by    uuid REFERENCES core.app_user(id),
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ops.archive_file (
  folder_id   uuid NOT NULL REFERENCES ops.archive_folder(id) ON DELETE CASCADE,
  file_id     uuid NOT NULL REFERENCES core.file_object(id),
  label       text NOT NULL,                       -- « BL », « Quittance », « RVC »…
  added_at    timestamptz NOT NULL DEFAULT now(),
  removed_at  timestamptz,                         -- retrait par un utilisateur autorisé (RG-50)
  removed_by  uuid REFERENCES core.app_user(id),
  PRIMARY KEY (folder_id, file_id)
);

-- ---------------------------------------------------------------- hr
CREATE TABLE hr.employee (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  matricule           integer NOT NULL UNIQUE,
  civility            text NOT NULL CHECK (civility IN ('M', 'Mme')),
  full_name           text NOT NULL,
  job_title           text,
  department          text,
  hire_date           date NOT NULL,
  social_sec_no_enc   bytea,
  base_salary         numeric(14,0) NOT NULL CHECK (base_salary >= 0),
  monthly_hours       numeric(7,3) NOT NULL DEFAULT 173.333,
  convention          text DEFAULT 'CCN des transporteurs maritimes, transitaires et auxiliaires de transports',
  email               citext,
  phone               text,
  user_id             uuid UNIQUE REFERENCES core.app_user(id),
  is_active           boolean NOT NULL DEFAULT true,
  created_at          timestamptz NOT NULL DEFAULT now(),
  updated_at          timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE hr.payroll_rate (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code           text NOT NULL,                    -- '300' crédit foncier salarial…
  label          text NOT NULL,
  employee_rate  numeric(7,4) NOT NULL DEFAULT 0,  -- en %
  employer_rate  numeric(7,4) NOT NULL DEFAULT 0,
  fixed_amount   numeric(14,0),                    -- RAV, TDL
  valid_from     date NOT NULL,
  valid_to       date,
  UNIQUE (code, valid_from),
  CHECK (valid_to IS NULL OR valid_to > valid_from)
);

-- Barèmes par tranche : IRPP (annuel), redevance audiovisuelle et TDL (mensuels), RG-116, RG-117
CREATE TABLE hr.tax_bracket (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code          text NOT NULL CHECK (code IN ('irpp', 'rav', 'tdl')),
  lower_bound   numeric(14,0) NOT NULL,           -- borne basse incluse
  upper_bound   numeric(14,0),                    -- borne haute incluse ; NULL = sans limite
  rate          numeric(7,4),                     -- IRPP : taux de la tranche, en %
  fixed_amount  numeric(14,0),                    -- RAV, TDL : montant mensuel de la tranche
  valid_from    date NOT NULL,
  valid_to      date,
  UNIQUE (code, lower_bound, valid_from),
  CHECK ((rate IS NULL) <> (fixed_amount IS NULL)),
  CHECK (upper_bound IS NULL OR upper_bound >= lower_bound)
);
INSERT INTO hr.tax_bracket (code, lower_bound, upper_bound, rate, fixed_amount, valid_from) VALUES
  ('irpp',       0, 2000000, 10, NULL, '2026-01-01'), ('irpp', 2000001, 3000000, 15, NULL, '2026-01-01'),
  ('irpp', 3000001, 5000000, 25, NULL, '2026-01-01'), ('irpp', 5000001, NULL,    35, NULL, '2026-01-01'),
  ('rav',        0,   50000, NULL,     0, '2026-01-01'), ('rav',   50001,  100000, NULL,   750, '2026-01-01'),
  ('rav',   100001,  200000, NULL,  1950, '2026-01-01'), ('rav',  200001,  300000, NULL,  3250, '2026-01-01'),
  ('rav',   300001,  400000, NULL,  4550, '2026-01-01'), ('rav',  400001,  500000, NULL,  5850, '2026-01-01'),
  ('rav',   500001,  600000, NULL,  7150, '2026-01-01'), ('rav',  600001,  700000, NULL,  8450, '2026-01-01'),
  ('rav',   700001,  800000, NULL,  9750, '2026-01-01'), ('rav',  800001,  900000, NULL, 11050, '2026-01-01'),
  ('rav',   900001, 1000000, NULL, 12350, '2026-01-01'), ('rav', 1000001,    NULL, NULL, 13000, '2026-01-01'),
  ('tdl',        0,   62000, NULL,     0, '2026-01-01'), ('tdl',   62001,   75000, NULL,   250, '2026-01-01'),
  ('tdl',    75001,  100000, NULL,   500, '2026-01-01'), ('tdl',  100001,  125000, NULL,   750, '2026-01-01'),
  ('tdl',   125001,  150000, NULL,  1000, '2026-01-01'), ('tdl',  150001,  200000, NULL,  1250, '2026-01-01'),
  ('tdl',   200001,  250000, NULL,  1500, '2026-01-01'), ('tdl',  250001,  300000, NULL,  2000, '2026-01-01'),
  ('tdl',   300001,  500000, NULL,  2250, '2026-01-01'), ('tdl',  500001,    NULL, NULL,  2500, '2026-01-01');

-- IRPP mensuel (RG-116) : ((brut × 70 % − pension salariale) × 12 − 500 000) au barème annuel, ÷ 12
CREATE OR REPLACE FUNCTION hr.irpp_monthly(p_gross numeric, p_pension numeric, p_on date)
RETURNS numeric LANGUAGE sql STABLE AS $$
  WITH base AS (SELECT greatest((p_gross * 0.70 - p_pension) * 12 - 500000, 0) AS b)
  SELECT round(coalesce(sum(
           (least(base.b, coalesce(t.upper_bound, base.b)) - t.lower_bound + CASE WHEN t.lower_bound = 0 THEN 0 ELSE 1 END)
           * t.rate / 100), 0) / 12, 2)
  FROM base JOIN hr.tax_bracket t
    ON t.code = 'irpp' AND base.b >= t.lower_bound
   AND p_on >= t.valid_from AND (t.valid_to IS NULL OR p_on <= t.valid_to);
$$;

CREATE TABLE hr.payslip (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  employee_id       uuid NOT NULL REFERENCES hr.employee(id),
  period_start      date NOT NULL,
  period_end        date NOT NULL,
  pay_date          date,
  pay_method        hr.pay_method NOT NULL DEFAULT 'virement',
  hours_worked      numeric(7,3),
  gross             numeric(14,0) NOT NULL,
  employee_charges  numeric(14,0) NOT NULL,
  employer_charges  numeric(14,0) NOT NULL,
  net               numeric(14,0) GENERATED ALWAYS AS (gross - employee_charges) STORED,
  status            hr.payslip_status NOT NULL DEFAULT 'brouillon',
  replaces_id       uuid REFERENCES hr.payslip(id),   -- bulletin rectificatif
  comment           text,
  validated_at      timestamptz,
  validated_by      uuid REFERENCES core.app_user(id),
  created_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (period_end >= period_start),
  CHECK ((status = 'brouillon') = (validated_at IS NULL))
);
CREATE UNIQUE INDEX payslip_one_valid_per_period
  ON hr.payslip (employee_id, period_start) WHERE status = 'valide';

CREATE TABLE hr.payslip_line (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payslip_id       uuid NOT NULL REFERENCES hr.payslip(id) ON DELETE CASCADE,
  rate_id          uuid REFERENCES hr.payroll_rate(id),
  code             text NOT NULL,
  label            text NOT NULL,
  base             numeric(14,2),
  employee_rate    numeric(7,4),
  employee_amount  numeric(14,0) NOT NULL DEFAULT 0,
  employer_rate    numeric(7,4),
  employer_amount  numeric(14,0) NOT NULL DEFAULT 0
);

-- ---------------------------------------------------------------- sgs
CREATE TABLE sgs.document (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind               sgs.doc_kind NOT NULL,
  di_number          text NOT NULL,                -- SGS-31555-12 : relie D.I et RVC
  report_number      text,                         -- RVC : CM2-LB-0002326
  gu_number          text,
  doc_date           date,
  expiry_date        date,
  importer_name      text,
  importer_code      text,
  client_id          uuid REFERENCES ref.client(id),
  dossier_id         uuid REFERENCES ops.dossier(id),
  currency           core.currency_code,
  incoterm           text,
  declared_fob_total numeric(14,2),                -- RVC : opinion d'évaluation
  page_count         integer,
  file_id            uuid NOT NULL REFERENCES core.file_object(id),
  uploaded_by        uuid REFERENCES core.app_user(id),
  uploaded_at        timestamptz NOT NULL DEFAULT now(),
  UNIQUE (kind, di_number, file_id)
);

CREATE TABLE sgs.analysis (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  document_id     uuid NOT NULL REFERENCES sgs.document(id) ON DELETE CASCADE,
  version         smallint NOT NULL,
  parser_version  text NOT NULL,
  status          sgs.run_status NOT NULL DEFAULT 'en_attente',
  pages_done      integer NOT NULL DEFAULT 0,
  line_count      integer,
  fob_total       numeric(14,2),
  qty_total       numeric(14,3),
  anomaly_count   integer NOT NULL DEFAULT 0,
  error           text,
  requested_by    uuid REFERENCES core.app_user(id),
  started_at      timestamptz,
  finished_at     timestamptz,
  UNIQUE (document_id, version)
);

CREATE TABLE sgs.line (
  id             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  analysis_id    uuid NOT NULL REFERENCES sgs.analysis(id) ON DELETE CASCADE,
  page           integer NOT NULL,
  rank_in_page   smallint NOT NULL,
  line_no        integer,                          -- RVC uniquement
  description    text,
  hs_code_raw    text,                             -- tel que lu : 6402.99.00.000
  hs_code        char(11),                         -- normalisé, NULL si illisible
  origin         char(2),                          -- RVC
  quantity       numeric(14,3),
  unit           text,
  valuation_method smallint,                       -- RVC, colonne « Méth. »
  fob            numeric(14,2),
  issue          text,                             -- anomalie de la ligne, NULL si OK
  verified_at    timestamptz,                      -- anomalie marquée « vérifiée » (RG-95)
  verified_by    uuid REFERENCES core.app_user(id),
  verification_note text,
  UNIQUE (analysis_id, page, rank_in_page),
  CHECK (verified_at IS NULL OR issue IS NOT NULL)
);
CREATE UNIQUE INDEX line_rvc_no_unique ON sgs.line (analysis_id, line_no) WHERE line_no IS NOT NULL;

CREATE TABLE sgs.check_result (
  analysis_id  uuid NOT NULL REFERENCES sgs.analysis(id) ON DELETE CASCADE,
  code         text NOT NULL,                      -- 'hs_11_chiffres', 'numerotation_continue'…
  status       sgs.check_status NOT NULL,
  message      text NOT NULL,
  detail       jsonb,
  verified_at  timestamptz,
  verified_by  uuid REFERENCES core.app_user(id),
  verification_note text,
  PRIMARY KEY (analysis_id, code)
);

-- ---------------------------------------------------------------- vues
-- Reste d'une proforma (balles, kg, montant), factures annulées et brouillons exclus (RG-23)
CREATE VIEW billing.v_proforma_balance AS
WITH totals AS (
  SELECT i.id AS invoice_id, i.proforma_id, i.kind, i.status,
         coalesce(sum(l.packages), 0) AS packages,
         coalesce(sum(l.weight_kg), 0) AS weight_kg,
         coalesce(sum(l.amount), 0) AS amount
  FROM billing.invoice i LEFT JOIN billing.invoice_line l ON l.invoice_id = i.id
  WHERE i.status <> 'annulee'
  GROUP BY i.id
)
SELECT p.id AS proforma_id, p.number, p.status,
       t.packages AS total_packages, t.weight_kg AS total_kg, t.amount AS total_amount,
       coalesce(sum(c.packages), 0)  AS billed_packages,
       coalesce(sum(c.weight_kg), 0) AS billed_kg,
       coalesce(sum(c.amount), 0)    AS billed_amount,
       t.packages  - coalesce(sum(c.packages), 0)  AS remaining_packages,
       t.weight_kg - coalesce(sum(c.weight_kg), 0) AS remaining_kg,
       t.amount    - coalesce(sum(c.amount), 0)    AS remaining_amount,
       count(c.invoice_id) AS commercial_count
FROM billing.invoice p
JOIN totals t ON t.invoice_id = p.id
LEFT JOIN totals c ON c.proforma_id = p.id AND c.kind = 'commerciale' AND c.status <> 'brouillon'
WHERE p.kind = 'proforma'
GROUP BY p.id, p.number, p.status, t.packages, t.weight_kg, t.amount;

-- Récap d'une analyse SGS par position : apparitions, n° de ligne / pages, quantité, FOB
-- Totaux imprimés d'une facture : colis par unité, poids, FOB, fret, assurance, total selon l'Incoterm (RG-124)
CREATE VIEW billing.v_invoice_totals AS
SELECT i.id AS invoice_id, i.incoterm, i.currency,
       coalesce(sum(l.packages), 0)  AS total_packages,
       coalesce(sum(l.weight_kg), 0) AS total_kg,
       coalesce(sum(l.amount), 0)    AS goods_amount,
       i.freight, i.insurance,
       coalesce(sum(l.amount), 0)
         + CASE WHEN i.incoterm IN ('CFR', 'CIF', 'DAP') THEN i.freight ELSE 0 END
         + CASE WHEN i.incoterm IN ('CIF', 'DAP') THEN i.insurance ELSE 0 END AS total_amount,
       (SELECT jsonb_object_agg(u.unit, u.n)
          FROM (SELECT unit, sum(packages) AS n FROM billing.invoice_line
                 WHERE invoice_id = i.id GROUP BY unit) u) AS packages_by_unit
FROM billing.invoice i
LEFT JOIN billing.invoice_line l ON l.invoice_id = i.id
GROUP BY i.id;

CREATE VIEW sgs.v_recap AS
SELECT analysis_id, hs_code,
       count(*)                                         AS occurrences,
       array_agg(line_no ORDER BY line_no) FILTER (WHERE line_no IS NOT NULL) AS line_numbers,
       array_agg(DISTINCT page ORDER BY page)           AS pages,
       sum(quantity)                                    AS qty_total,
       sum(fob)                                         AS fob_total,
       array_agg(fob ORDER BY page, rank_in_page)       AS fob_values
FROM sgs.line
GROUP BY analysis_id, hs_code;

-- Comparaison D.I / RVC : dernière analyse terminée de chaque document d'un même n° de D.I
CREATE VIEW sgs.v_comparison AS
WITH last_run AS (
  SELECT DISTINCT ON (d.id) d.di_number, d.kind, a.id AS analysis_id
  FROM sgs.document d JOIN sgs.analysis a ON a.document_id = d.id AND a.status = 'terminee'
  ORDER BY d.id, a.version DESC
), r AS (
  SELECT lr.di_number, lr.kind, v.hs_code, v.occurrences, v.fob_total
  FROM last_run lr JOIN sgs.v_recap v ON v.analysis_id = lr.analysis_id
)
SELECT coalesce(di.di_number, rvc.di_number) AS di_number,
       coalesce(di.hs_code, rvc.hs_code)     AS hs_code,
       di.occurrences  AS di_occurrences,  di.fob_total  AS di_fob,
       rvc.occurrences AS rvc_occurrences, rvc.fob_total AS rvc_fob,
       CASE WHEN di.hs_code IS NULL  THEN 'absent_di'
            WHEN rvc.hs_code IS NULL THEN 'absent_rvc'
            WHEN di.fob_total = rvc.fob_total AND di.occurrences = rvc.occurrences THEN 'identique'
            ELSE 'ecart' END AS result
FROM (SELECT * FROM r WHERE kind = 'DI') di
FULL JOIN (SELECT * FROM r WHERE kind = 'RVC') rvc
  ON rvc.di_number = di.di_number AND rvc.hs_code = di.hs_code;

-- Récapitulatif mensuel des dossiers (UC-47) : N°, client, HAD après retenue, lignes annulées exclues
CREATE VIEW ops.v_had_monthly_recap AS
SELECT date_trunc('month', h.entry_date)::date AS month,
       row_number() OVER (PARTITION BY date_trunc('month', h.entry_date)
                          ORDER BY h.entry_date, d.year, d.seq_no) AS rank,
       d.number      AS dossier_number,
       c.name        AS client_name,
       h.entry_date,
       h.had_amount,
       h.withholding,
       h.received
FROM ops.had_entry h
JOIN ops.dossier d ON d.id = h.dossier_id
JOIN ref.client  c ON c.id = d.client_id
WHERE h.cancelled_at IS NULL;

-- Jours au port d'un conteneur (RG-108) : sortie, ou aujourd'hui tant qu'il n'est pas sorti
CREATE VIEW ops.v_container_port_days AS
SELECT c.id AS container_id, c.container_no, c.status, c.arrival_date, c.exit_date,
       CASE WHEN c.arrival_date IS NULL THEN NULL
            ELSE coalesce(c.exit_date, current_date) - c.arrival_date END AS days_at_port
FROM ops.container c;

-- Totaux d'une cotation (RG-60) : l'Avoir HAD est soustrait du total débours ; une ligne vide compte 0
CREATE VIEW ops.v_quotation_totals AS
SELECT q.id AS quotation_id,
       coalesce(sum(CASE WHEN l.section = 'debours' AND NOT l.is_deduction THEN l.amount END), 0)
     - coalesce(sum(CASE WHEN l.section = 'debours' AND l.is_deduction THEN abs(l.amount) END), 0) AS total_debours,
       coalesce(sum(CASE WHEN l.section = 'prestation' THEN l.amount END), 0) AS total_prestations
FROM ops.quotation q LEFT JOIN ops.quotation_line l ON l.quotation_id = q.id
GROUP BY q.id;

-- ---------------------------------------------------------------- index
CREATE INDEX ON billing.invoice (proforma_id);
CREATE INDEX ON billing.invoice (client_id, issue_date DESC);
CREATE INDEX ON billing.invoice (supplier_id) WHERE kind = 'proforma';
CREATE INDEX ON billing.invoice_line (invoice_id);
CREATE INDEX ON ops.container (status, expected_date);
CREATE INDEX ON ops.container (client_id);
CREATE INDEX ON ops.container (supplier_id);
CREATE INDEX ON ops.container_reschedule (container_id, created_at DESC);
CREATE INDEX ON ops.dossier (client_id);
CREATE INDEX ON ops.had_entry (entry_date);
CREATE INDEX ON ops.archive_folder (folder_date);
CREATE INDEX ON ops.archive_folder (client_id);
CREATE INDEX ON core.file_object (sha256);
CREATE INDEX ON core.audit_log (entity, entity_id);
CREATE INDEX ON core.audit_log (at DESC);
CREATE INDEX ON core.notification (user_id) WHERE read_at IS NULL;
CREATE INDEX ON hr.payslip (period_start);
CREATE INDEX ON sgs.document (di_number);
CREATE INDEX ON sgs.line (analysis_id, hs_code);
CREATE INDEX ON sgs.line (analysis_id) WHERE issue IS NOT NULL;
CREATE INDEX ON core.login_attempt (login, at DESC);
CREATE INDEX ON ref.client USING gin (lower(name) gin_trgm_ops);
CREATE INDEX ON ops.archive_folder USING gin (lower(bl_number) gin_trgm_ops);
CREATE INDEX ON ops.archive_file USING gin (lower(label) gin_trgm_ops);

-- ---------------------------------------------------------------- updated_at automatique
CREATE OR REPLACE FUNCTION core.set_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END;
$$;

DO $$
DECLARE t record;
BEGIN
  FOR t IN SELECT table_schema, table_name FROM information_schema.columns
           WHERE column_name = 'updated_at'
             AND table_schema IN ('core', 'ref', 'billing', 'ops', 'hr', 'sgs')
  LOOP
    EXECUTE format('CREATE TRIGGER trg_%s_updated_at BEFORE UPDATE ON %I.%I
                    FOR EACH ROW EXECUTE FUNCTION core.set_updated_at()',
                   t.table_name, t.table_schema, t.table_name);
  END LOOP;
END $$;

COMMIT;
```
