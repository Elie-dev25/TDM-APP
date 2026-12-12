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
