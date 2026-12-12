# Transit des Montagnes — Spécification des cas d'utilisation v1.0

Dec 9, 2026 · @Elie-dev25

| **Projet** | Transit des Montagnes — Outil interne de gestion du transit |
| --- | --- |
| **Entreprise** | Transit des Montagnes (TDM) — commissionnaire en douane agréé, Douala |
| **Développeur** | Elie NJINE TIENCHEU — Ingénieur Génie Logiciel |
| **Document** | Spécification des cas d'utilisation (UML) |
| **Version** | 1.0 — Version validée avec TDM, alignée sur la maquette et sur le schéma de base de données v1.0 |
| **UC couverts** | 48 cas d'utilisation · 10 groupes · 124 règles de gestion |
| **Localisation** | Douala, Cameroun |

## Sommaire

- [Sommaire](#sommaire)
- [1. Introduction](#1-introduction)
- [1.1 Acteurs du système](#11-acteurs-du-système)
- [1.2 Liste globale des cas d'utilisation](#12-liste-globale-des-cas-dutilisation)
- [1.3 Conventions](#13-conventions)
- [2. Groupe Commun — Connexion, accueil, recherche](#2-groupe-commun--connexion-accueil-recherche)
  - [UC-01 — Se connecter](#uc-01--se-connecter)
  - [UC-02 — Demander la réinitialisation de son mot de passe](#uc-02--demander-la-réinitialisation-de-son-mot-de-passe)
  - [UC-03 — Changer son mot de passe](#uc-03--changer-son-mot-de-passe)
  - [UC-04 — Consulter l'accueil](#uc-04--consulter-laccueil)
  - [UC-05 — Rechercher dans tout l'outil](#uc-05--rechercher-dans-tout-loutil)
  - [UC-06 — Recevoir et consulter les notifications](#uc-06--recevoir-et-consulter-les-notifications)
- [3. Groupe Facturation — Proformas et factures commerciales](#3-groupe-facturation--proformas-et-factures-commerciales)
  - [UC-07 — Créer une facture proforma](#uc-07--créer-une-facture-proforma)
  - [UC-08 — Créer une facture commerciale à partir d'une proforma](#uc-08--créer-une-facture-commerciale-à-partir-dune-proforma)
  - [UC-09 — Prévisualiser et exporter une facture](#uc-09--prévisualiser-et-exporter-une-facture)
  - [UC-10 — Consulter la fiche d'une proforma](#uc-10--consulter-la-fiche-dune-proforma)
  - [UC-11 — Clôturer ou rouvrir une proforma](#uc-11--clôturer-ou-rouvrir-une-proforma)
  - [UC-12 — Annuler une facture](#uc-12--annuler-une-facture)
- [4. Groupe Conteneurs](#4-groupe-conteneurs)
  - [UC-13 — Ajouter un conteneur](#uc-13--ajouter-un-conteneur)
  - [UC-14 — Consulter et filtrer la liste des conteneurs](#uc-14--consulter-et-filtrer-la-liste-des-conteneurs)
  - [UC-15 — Modifier la date attendue (report)](#uc-15--modifier-la-date-attendue-report)
  - [UC-16 — Enregistrer l'arrivée et la sortie](#uc-16--enregistrer-larrivée-et-la-sortie)
  - [UC-17 — Consulter la fiche d'un conteneur](#uc-17--consulter-la-fiche-dun-conteneur)
- [5. Groupe Archivage](#5-groupe-archivage)
  - [UC-18 — Archiver un dossier](#uc-18--archiver-un-dossier)
  - [UC-19 — Parcourir les archives par année et par mois](#uc-19--parcourir-les-archives-par-année-et-par-mois)
  - [UC-20 — Consulter un dossier archivé et télécharger ses fichiers](#uc-20--consulter-un-dossier-archivé-et-télécharger-ses-fichiers)
  - [UC-21 — Rechercher dans les archives](#uc-21--rechercher-dans-les-archives)
- [6. Groupe Registre H.A.D](#6-groupe-registre-had)
  - [UC-22 — Enregistrer un dossier au registre H.A.D](#uc-22--enregistrer-un-dossier-au-registre-had)
  - [UC-23 — Consulter le registre d'un mois](#uc-23--consulter-le-registre-dun-mois)
  - [UC-24 — Consulter le récapitulatif annuel et exporter le registre](#uc-24--consulter-le-récapitulatif-annuel-et-exporter-le-registre)
  - [UC-25 — Corriger une ligne du registre](#uc-25--corriger-une-ligne-du-registre)
  - [UC-47 — Éditer le récapitulatif mensuel des dossiers](#uc-47--éditer-le-récapitulatif-mensuel-des-dossiers)
- [7. Groupe Facture & Cotation](#7-groupe-facture--cotation)
  - [UC-26 — Établir une cotation](#uc-26--établir-une-cotation)
  - [UC-27 — Transformer une cotation en facture](#uc-27--transformer-une-cotation-en-facture)
  - [UC-28 — Prévisualiser et exporter une cotation ou une facture](#uc-28--prévisualiser-et-exporter-une-cotation-ou-une-facture)
- [8. Groupe Référentiel — Clients, fournisseurs, produits](#8-groupe-référentiel--clients-fournisseurs-produits)
  - [UC-29 — Gérer les clients](#uc-29--gérer-les-clients)
  - [UC-30 — Consulter la fiche d'un client](#uc-30--consulter-la-fiche-dun-client)
  - [UC-31 — Gérer les fournisseurs](#uc-31--gérer-les-fournisseurs)
  - [UC-32 — Consulter la fiche d'un fournisseur](#uc-32--consulter-la-fiche-dun-fournisseur)
  - [UC-33 — Gérer le catalogue de produits](#uc-33--gérer-le-catalogue-de-produits)
  - [UC-48 — Gérer les modèles d'impression et les champs spécifiques d'un fournisseur](#uc-48--gérer-les-modèles-dimpression-et-les-champs-spécifiques-dun-fournisseur)
- [9. Groupe RH — Utilisateurs, droits, paie](#9-groupe-rh--utilisateurs-droits-paie)
  - [UC-34 — Créer un utilisateur et régler ses droits](#uc-34--créer-un-utilisateur-et-régler-ses-droits)
  - [UC-35 — Consulter, modifier ou désactiver une fiche employé](#uc-35--consulter-modifier-ou-désactiver-une-fiche-employé)
  - [UC-36 — Établir un bulletin de paie](#uc-36--établir-un-bulletin-de-paie)
  - [UC-37 — Consulter les salaires du mois et imprimer les bulletins](#uc-37--consulter-les-salaires-du-mois-et-imprimer-les-bulletins)
  - [UC-38 — Paramétrer les taux de cotisation](#uc-38--paramétrer-les-taux-de-cotisation)
- [10. Groupe Analyse SGS — D.I, RVC et comparaison](#10-groupe-analyse-sgs--di-rvc-et-comparaison)
  - [UC-39 — Déposer un document SGS (D.I ou RVC)](#uc-39--déposer-un-document-sgs-di-ou-rvc)
  - [UC-40 — Consulter le résultat d'une analyse](#uc-40--consulter-le-résultat-dune-analyse)
  - [UC-41 — Traiter les anomalies d'une analyse](#uc-41--traiter-les-anomalies-dune-analyse)
  - [UC-42 — Comparer la D.I et le RVC d'un dossier](#uc-42--comparer-la-di-et-le-rvc-dun-dossier)
  - [UC-43 — Exporter une analyse en Excel](#uc-43--exporter-une-analyse-en-excel)
  - [UC-44 — Relancer une analyse](#uc-44--relancer-une-analyse)
- [11. Groupe Administration — Paramètres et journal](#11-groupe-administration--paramètres-et-journal)
  - [UC-45 — Gérer les paramètres de l'entreprise](#uc-45--gérer-les-paramètres-de-lentreprise)

## 1. Introduction

Ce document spécifie les cas d'utilisation de l'outil web interne de Transit des Montagnes. L'outil digitalise les tâches du commissionnaire : facturation fournisseur (proforma et commerciale), suivi des conteneurs, archivage des dossiers, registre des honoraires (H.A.D), cotations, données de référence, paie, et analyse des documents SGS. Il est utilisé en français, sur poste de bureau, par l'équipe de TDM uniquement.

L'outil est modulaire : chaque groupe de cas d'utilisation correspond à un module livrable seul, branché sur un socle commun (connexion, droits, journal, numérotation, exports). Le schéma de base de données v1.0 porte les tables de chaque module.

Hors périmètre de la v1.0 : comptabilité générale, portail client, échanges automatiques avec la douane (GUCE, SYDONIA) et avec la SGS, application mobile.

## 1.1 Acteurs du système

| **Acteur** | **Type** | **Description** |
| --- | --- | --- |
| **Administrateur** | Acteur principal | Direction de TDM. Crée les comptes, règle les droits par module, valide les documents, paramètre l'entreprise, consulte le journal. A tous les droits. |
| **Agent de transit** | Acteur principal | Utilisateur chargé des opérations : factures, conteneurs, archivage, registre H.A.D, cotations, analyses SGS. Ses droits sont réglés module par module. |
| **Gestionnaire RH** | Acteur principal | Utilisateur ayant les droits RH : fiches employés et bulletins de paie. |
| **Système** | Acteur non humain | L'outil lui-même : calcule les totaux, attribue les numéros, lance les analyses SGS en tâche de fond, émet les notifications, journalise les actions. |

Un même employé peut cumuler plusieurs profils : ce sont ses droits par module (UC-34) qui décident de ce qu'il voit et fait.

## 1.2 Liste globale des cas d'utilisation

| **ID** | **Groupe** | **Cas d'utilisation** | **Priorité** |
| --- | --- | --- | --- |
| **UC-01** | Commun | Se connecter | **CRITIQUE** |
| **UC-02** | Commun | Demander la réinitialisation de son mot de passe | **HAUTE** |
| **UC-03** | Commun | Changer son mot de passe | **HAUTE** |
| **UC-04** | Commun | Consulter l'accueil | **HAUTE** |
| **UC-05** | Commun | Rechercher dans tout l'outil | **MOYENNE** |
| **UC-06** | Commun | Recevoir et consulter les notifications | **MOYENNE** |
| **UC-07** | Facturation | Créer une facture proforma | **CRITIQUE** |
| **UC-08** | Facturation | Créer une facture commerciale à partir d'une proforma | **CRITIQUE** |
| **UC-09** | Facturation | Prévisualiser et exporter une facture | **CRITIQUE** |
| **UC-10** | Facturation | Consulter la fiche d'une proforma | **HAUTE** |
| **UC-11** | Facturation | Clôturer ou rouvrir une proforma | **HAUTE** |
| **UC-12** | Facturation | Annuler une facture | **MOYENNE** |
| **UC-13** | Conteneurs | Ajouter un conteneur | **CRITIQUE** |
| **UC-14** | Conteneurs | Consulter et filtrer la liste des conteneurs | **CRITIQUE** |
| **UC-15** | Conteneurs | Modifier la date attendue (report) | **HAUTE** |
| **UC-16** | Conteneurs | Enregistrer l'arrivée et la sortie | **CRITIQUE** |
| **UC-17** | Conteneurs | Consulter la fiche d'un conteneur | **HAUTE** |
| **UC-18** | Archivage | Archiver un dossier | **CRITIQUE** |
| **UC-19** | Archivage | Parcourir les archives par année et par mois | **HAUTE** |
| **UC-20** | Archivage | Consulter un dossier archivé et télécharger ses fichiers | **HAUTE** |
| **UC-21** | Archivage | Rechercher dans les archives | **HAUTE** |
| **UC-22** | Registre H.A.D | Enregistrer un dossier au registre H.A.D | **CRITIQUE** |
| **UC-23** | Registre H.A.D | Consulter le registre d'un mois | **HAUTE** |
| **UC-24** | Registre H.A.D | Consulter le récapitulatif annuel et exporter le registre | **HAUTE** |
| **UC-25** | Registre H.A.D | Corriger une ligne du registre | **MOYENNE** |
| **UC-26** | Facture & Cotation | Établir une cotation | **CRITIQUE** |
| **UC-27** | Facture & Cotation | Transformer une cotation en facture | **CRITIQUE** |
| **UC-28** | Facture & Cotation | Prévisualiser et exporter une cotation ou une facture | **HAUTE** |
| **UC-29** | Référentiel | Gérer les clients | **CRITIQUE** |
| **UC-30** | Référentiel | Consulter la fiche d'un client | **HAUTE** |
| **UC-31** | Référentiel | Gérer les fournisseurs | **CRITIQUE** |
| **UC-32** | Référentiel | Consulter la fiche d'un fournisseur | **HAUTE** |
| **UC-33** | Référentiel | Gérer le catalogue de produits | **HAUTE** |
| **UC-34** | RH | Créer un utilisateur et régler ses droits | **CRITIQUE** |
| **UC-35** | RH | Consulter, modifier ou désactiver une fiche employé | **HAUTE** |
| **UC-36** | RH | Établir un bulletin de paie | **HAUTE** |
| **UC-37** | RH | Consulter les salaires du mois et imprimer les bulletins | **HAUTE** |
| **UC-38** | RH | Paramétrer les taux de cotisation | **MOYENNE** |
| **UC-39** | Analyse SGS | Déposer un document SGS (D.I ou RVC) | **CRITIQUE** |
| **UC-40** | Analyse SGS | Consulter le résultat d'une analyse | **CRITIQUE** |
| **UC-41** | Analyse SGS | Traiter les anomalies d'une analyse | **CRITIQUE** |
| **UC-42** | Analyse SGS | Comparer la D.I et le RVC d'un dossier | **HAUTE** |
| **UC-43** | Analyse SGS | Exporter une analyse en Excel | **CRITIQUE** |
| **UC-44** | Analyse SGS | Relancer une analyse | **MOYENNE** |
| **UC-45** | Administration | Gérer les paramètres de l'entreprise | **HAUTE** |
| **UC-46** | Administration | Consulter le journal des actions | **MOYENNE** |
| **UC-47** | Registre H.A.D | Éditer le récapitulatif mensuel des dossiers | **HAUTE** |
| **UC-48** | Référentiel | Gérer les modèles d'impression et les champs spécifiques d'un fournisseur | **HAUTE** |

## 1.3 Conventions

- **Fiche** : chaque cas d'utilisation commence par une fiche (acteurs, priorité, fréquence, préconditions, postconditions).
- **Scénario nominal** : déroulement normal, étapes numérotées.
- **Scénarios alternatifs (A1, A2…)** : variantes qui aboutissent quand même.
- **Scénarios d'exception (E1, E2…)** : cas où l'action échoue ou est bloquée.
- **Règles de gestion (RG-xx)** : numérotées dans tout le document et reprises au glossaire (§13). Le schéma de base de données cite les mêmes numéros.
- **Include / Extend** : « inclut UC-xx » signifie que le cas en exécute toujours un autre ; « étend UC-xx » signifie qu'il s'y ajoute sous condition.
- **Priorité** : CRITIQUE = indispensable au module ; HAUTE = attendu à la livraison ; MOYENNE = peut suivre.

## 2. Groupe Commun — Connexion, accueil, recherche

Ces cas d'utilisation concernent tous les utilisateurs, quels que soient leurs droits.

### UC-01 — Se connecter

| **Identifiant** | UC-01 |
| --- | --- |
| **Nom** | Se connecter |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Système (vérification, verrouillage, journal) |
| **Priorité** | CRITIQUE — socle |
| **Fréquence** | Une à deux fois par jour et par utilisateur |
| **Préconditions** | L'utilisateur a un compte actif créé par un administrateur (UC-34). |
| **Postconditions (succès)** | Une session est ouverte ; l'utilisateur arrive sur l'accueil (UC-04). |
| **Postconditions (échec)** | Aucune session ; la tentative est journalisée. |

#### Scénario nominal

1. L'utilisateur ouvre l'outil ; le système affiche l'écran de connexion.
2. L'utilisateur saisit son identifiant et son mot de passe.
3. L'utilisateur coche, s'il le souhaite, « Rester connecté sur cet ordinateur ».
4. L'utilisateur clique sur « Se connecter ».
5. Le système vérifie que le compte existe, est actif et n'est pas verrouillé.
6. Le système compare le mot de passe à son empreinte enregistrée.
7. Le système remet à zéro le compteur d'échecs, ouvre la session et journalise la connexion.
8. Le système affiche l'accueil, avec le menu limité aux modules autorisés.

#### Scénarios alternatifs

- **A1** Première connexion ou mot de passe provisoire : le système impose le changement de mot de passe (UC-03) avant tout accès.
- **A2** Se déconnecter : depuis la pastille utilisateur, l'utilisateur clique sur l'icône de sortie ; la session est fermée et l'écran de connexion s'affiche.

#### Scénarios d'exception

- **E1** Identifiant ou mot de passe incorrect : message « Identifiant ou mot de passe incorrect », sans dire lequel ; le compteur d'échecs augmente.
- **E2** Cinquième échec consécutif : le compte est verrouillé 15 minutes ; le message indique l'heure de déverrouillage.
- **E3** Compte désactivé : message « Ce compte est désactivé. Contactez l'administrateur. »

#### Règles de gestion

- **RG-01** Après 5 échecs consécutifs, le compte est verrouillé pendant 15 minutes.
- **RG-02** Une session expire après 8 heures d'inactivité, ou après 30 jours si « Rester connecté » est coché.
- **RG-03** Chaque tentative de connexion, réussie ou non, est journalisée avec l'identifiant saisi, l'adresse IP et l'horodatage.
- **RG-04** Un compte désactivé ne peut pas se connecter ; ses données et son historique sont conservés.
- **RG-05** Un utilisateur dont le mot de passe est provisoire doit le changer avant d'accéder à l'outil.

### UC-02 — Demander la réinitialisation de son mot de passe

| **Identifiant** | UC-02 |
| --- | --- |
| **Nom** | Demander la réinitialisation de son mot de passe |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Administrateur (traite la demande), Système (notification) |
| **Priorité** | HAUTE |
| **Fréquence** | Rare |
| **Préconditions** | L'utilisateur a oublié son mot de passe. |
| **Postconditions (succès)** | Un mot de passe provisoire est attribué par l'administrateur. |
| **Postconditions (échec)** | La demande reste en attente. |

#### Scénario nominal

1. Sur l'écran de connexion, l'utilisateur clique sur « Mot de passe oublié ? ».
2. L'utilisateur saisit son identifiant et valide.
3. Le système enregistre la demande et affiche « Votre demande a été transmise à l'administrateur ».
4. Le système notifie les administrateurs (UC-06).
5. L'administrateur ouvre la demande depuis sa notification et clique sur « Générer un mot de passe provisoire ».
6. Le système génère le mot de passe, l'affiche une seule fois à l'administrateur et marque la demande comme traitée.
7. L'administrateur remet le mot de passe à l'utilisateur de vive voix ou par message.

#### Scénarios d'exception

- **E1** Identifiant inconnu : le système affiche le même message qu'au pas 3, sans créer de demande.
- **E2** Une demande est déjà en attente pour ce compte : aucune nouvelle demande n'est créée.

#### Règles de gestion

- **RG-06** La réinitialisation est faite par un administrateur ; le mot de passe provisoire est valable 72 heures et doit être changé à la première connexion (RG-05).
- **RG-07** Le message affiché ne révèle jamais si un identifiant existe.

### UC-03 — Changer son mot de passe

| **Identifiant** | UC-03 |
| --- | --- |
| **Nom** | Changer son mot de passe |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Système |
| **Priorité** | HAUTE |
| **Fréquence** | Rare (obligatoire à la première connexion) |
| **Préconditions** | L'utilisateur est connecté, ou vient de se connecter avec un mot de passe provisoire. |
| **Postconditions (succès)** | Le nouveau mot de passe remplace l'ancien ; l'indicateur « provisoire » est levé. |
| **Postconditions (échec)** | L'ancien mot de passe reste valable. |

#### Scénario nominal

1. L'utilisateur ouvre « Changer mon mot de passe » depuis la pastille utilisateur (ou y est conduit par A1 de UC-01).
2. Il saisit le mot de passe actuel, puis deux fois le nouveau.
3. Le système vérifie le mot de passe actuel et les règles du nouveau.
4. Le système enregistre l'empreinte du nouveau mot de passe et journalise le changement.
5. Le système confirme et ferme les autres sessions ouvertes de cet utilisateur.

#### Scénarios d'exception

- **E1** Mot de passe actuel incorrect : refus, compteur d'échecs augmenté (RG-01).
- **E2** Les deux saisies du nouveau mot de passe diffèrent, ou il ne respecte pas RG-08 : le système indique la règle non respectée.

#### Règles de gestion

- **RG-08** Un mot de passe compte au moins 10 caractères, dont au moins une lettre et un chiffre, et diffère du mot de passe actuel.
- **RG-09** Les mots de passe des comptes sont stockés sous forme d'empreinte Argon2, jamais en clair, et ne sont jamais affichés.

### UC-04 — Consulter l'accueil

| **Identifiant** | UC-04 |
| --- | --- |
| **Nom** | Consulter l'accueil |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Système (calcul des indicateurs) |
| **Priorité** | HAUTE |
| **Fréquence** | Plusieurs fois par jour |
| **Préconditions** | L'utilisateur est connecté. |
| **Postconditions (succès)** | L'utilisateur voit ce qui demande une action aujourd'hui. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Après la connexion, ou en cliquant sur « Accueil », le système affiche la date du jour.
2. Le système affiche les indicateurs du mois : conteneurs attendus et en retard, conteneurs au port, proformas en cours avec les balles restantes, H.A.D du mois.
3. Le système affiche la liste « À traiter » : conteneurs en retard, conteneurs au port, proformas presque épuisées.
4. Le système affiche les conteneurs à suivre, le graphique des H.A.D par mois de l'année et l'activité récente.
5. L'utilisateur clique sur un indicateur, une ligne ou un raccourci (« Nouvelle facture », « Nouvelle cotation ») et arrive sur l'écran correspondant.

#### Règles de gestion

- **RG-10** L'accueil n'affiche que les blocs des modules que l'utilisateur peut consulter ; un module sans droit « Consulter » n'apparaît ni dans le menu ni sur l'accueil.
- **RG-11** Les indicateurs sont recalculés à chaque ouverture de l'accueil, à partir des données ; aucun indicateur n'est saisi.

### UC-05 — Rechercher dans tout l'outil

| **Identifiant** | UC-05 |
| --- | --- |
| **Nom** | Rechercher dans tout l'outil |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Système |
| **Priorité** | MOYENNE |
| **Fréquence** | Plusieurs fois par jour |
| **Préconditions** | L'utilisateur est connecté. |
| **Postconditions (succès)** | L'utilisateur ouvre la fiche cherchée. |
| **Postconditions (échec)** | Aucun résultat. |

#### Scénario nominal

1. L'utilisateur clique sur « Rechercher » dans la barre latérale ou appuie sur Ctrl K.
2. Il tape au moins 3 caractères (n° de conteneur, BL, facture, proforma, dossier TDM, D.I, nom de client).
3. Le système affiche les résultats regroupés par type, au fil de la saisie.
4. L'utilisateur choisit un résultat ; le système ouvre la fiche correspondante.

#### Scénarios d'exception

- **E1** Aucun résultat : le système affiche « Aucun résultat pour … » et propose la recherche dans les archives (UC-21).

#### Règles de gestion

- **RG-12** La recherche démarre à 3 caractères, ignore la casse, les espaces et les accents, et ne montre que les résultats des modules consultables par l'utilisateur, 8 au plus par type.

### UC-06 — Recevoir et consulter les notifications

| **Identifiant** | UC-06 |
| --- | --- |
| **Nom** | Recevoir et consulter les notifications |
| **Acteur principal** | Tout utilisateur |
| **Acteurs secondaires** | Système (émetteur) |
| **Priorité** | MOYENNE |
| **Fréquence** | Quotidienne |
| **Préconditions** | L'utilisateur est connecté. |
| **Postconditions (succès)** | Les notifications lues sont marquées comme lues. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Le système crée une notification lorsqu'un événement prévu survient (RG-13).
2. Une pastille rouge apparaît sur la cloche de l'en-tête.
3. L'utilisateur clique sur la cloche ; le système liste les notifications, les plus récentes d'abord.
4. L'utilisateur clique sur une notification ; le système ouvre l'écran lié et la marque comme lue.

#### Scénarios alternatifs

- **A1** « Tout marquer comme lu » : toutes les notifications de l'utilisateur sont marquées comme lues.

#### Règles de gestion

- **RG-13** Événements notifiés : conteneur passé en retard (aux utilisateurs du module Conteneurs, chaque matin à 7 h) ; conteneur au port depuis plus de N jours, N paramétrable, 5 par défaut ; analyse SGS terminée ou en échec (à son auteur) ; demande de réinitialisation de mot de passe (aux administrateurs).
- **RG-14** Les notifications sont affichées dans l'outil et conservées 90 jours ; seules les alertes d'arrivée des conteneurs (RG-106) partent aussi par e-mail et en notification push. Pas de SMS en v1.0.

## 3. Groupe Facturation — Proformas et factures commerciales

Une proforma couvre un lot de plusieurs conteneurs pour un client et un fournisseur. Chaque conteneur reçoit ensuite sa facture commerciale, déduite du reste de la proforma. Les deux sont établies au nom du fournisseur et imprimées sur son modèle exact.

### UC-07 — Créer une facture proforma

| **Identifiant** | UC-07 |
| --- | --- |
| **Nom** | Créer une facture proforma |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (contrôle du numéro, calculs) |
| **Priorité** | CRITIQUE — module Facturation |
| **Fréquence** | Quelques fois par mois |
| **Préconditions** | Droit « Créer » sur Facturation. Le client et le fournisseur existent (sinon A2). |
| **Postconditions (succès)** | La proforma est enregistrée en cours avec son n°, et son reste est égal à son total. |
| **Postconditions (échec)** | Rien n'est enregistré. |

#### Scénario nominal

1. L'agent clique sur « Nouvelle facture » puis choisit le type « Proforma ».
2. Il choisit la langue imprimée (anglais ou français), la date et la devise.
3. Il choisit le client et le fournisseur.
4. Il saisit le nombre et la taille des conteneurs ; le système affiche le libellé imprimé (« 03 x 40' Containers »).
5. Il ajoute une ligne en choisissant une marchandise du catalogue ; le système remplit la description, le code SH et l'unité ; le champ prix reste vide, à saisir par l'agent.
6. Il saisit le nombre de colis, le poids et le prix, au kg par défaut ou par colis (RG-122) ; le système calcule le total de la ligne.
7. Il répète les pas 5 et 6 pour chaque marchandise.
8. Il choisit l'Incoterm (CIF par défaut), saisit le fret et l'assurance ; le système calcule le total (RG-124).
9. Il saisit l'origine, la destination et les conditions de paiement, puis les champs spécifiques du fournisseur s'il en a (RG-121).
10. Il saisit le n° de la proforma tel que donné par le fournisseur ou le client (ex. CM 093/2026), puis clique sur « Enregistrer » ; le système valide, enregistre la proforma au statut « en cours » et journalise la création.
11. Le système propose l'aperçu et l'export (inclut UC-09).

#### Scénarios alternatifs

- **A1** Enregistrer le brouillon : la proforma est gardée au statut « brouillon » ; son n° est exigé dès ce premier enregistrement, car il l'identifie de façon unique, et peut être reprise plus tard.
- **A2** Client ou fournisseur absent : si l'agent a le droit « Créer » sur Référentiel, l'option « Ajouter un client… » ouvre une saisie rapide (étend UC-29 ou UC-31), puis revient à la proforma ; sinon, le système lui indique de voir avec l'administrateur.
- **A3** Marchandise hors catalogue : l'agent choisit « Autre produit… » et saisit description, code SH, unité et prix à la main.

#### Scénarios d'exception

- **E1** Aucune ligne, ou une ligne sans poids ou sans prix : enregistrement refusé, champs signalés.
- **E2** Fret ou assurance négatif : refus.
- **E3** N° déjà utilisé pour ce fournisseur : refus, le système indique la proforma qui le porte.

#### Règles de gestion

- **RG-15** Numéro des proformas : saisi par l'agent tel que donné par le fournisseur ou le client (ex. CM 093/2026, 189/2026) ; l'outil n'impose aucun format.
- **RG-16** Le numéro est exigé dès le premier enregistrement, brouillon compris, et unique pour un même fournisseur ; il reste attaché à la proforma même après une annulation.
- **RG-17** Total ligne = poids (kg) × prix au kg, ou nombre de colis × prix par colis (RG-122), arrondi à 2 décimales ; total marchandises = somme des lignes ; total CIF Douala = marchandises + fret + assurance (autres Incoterms : RG-124). Exemple, proforma CM 093/2026 : 80 550 kg × 0,70 = 56 385,00 et 2 940 kg × 0,80 = 2 352,00 ; avec fret 8 400,00 et assurance 1 263,00, total CIF Douala = 68 400,00 €.
- **RG-18** Choisir une marchandise du catalogue remplit la description (dans la langue de la facture), le code SH et l'unité ; ces valeurs restent modifiables et sont copiées dans la ligne. Le prix est toujours saisi par l'agent.
- **RG-19** Le libellé des conteneurs suit le modèle : nombre sur 2 chiffres, taille, « Container » au singulier ou « Containers » au pluriel.
- **RG-20** Les montants sont dans la devise de la facture (EUR, USD ou XAF), à 2 décimales, calculés en décimal exact.
- **RG-115** Chaque ligne garde son unité (bals, bags…) et son code SH. Sous les lignes, la proforma imprime le total des colis et le total des poids (ex. 1 583 colis, 83 490 kg).
- **RG-122** Chaque ligne a sa base de prix : au kg (par défaut) ou par colis. Total ligne = poids × prix au kg, ou nombre de colis × prix par colis. Exemple : 10 sacs à 12,50 € le sac = 125,00 €.
- **RG-124** Chaque facture porte un Incoterm (EXW, FCA, FOB, CFR, CIF ou DAP ; CIF par défaut). Total = marchandises, + fret pour CFR, CIF et DAP, + assurance pour CIF et DAP. Sous les lignes, les colis sont totalisés par unité puis au total. Exemple, Eurofrip 2026 00 407 : 373 balles (25 321 kg × 0,70 = 17 724,70) et 100 sacs (2 500 kg × 0,70 = 1 750,00), soit 473 colis, 27 821 kg et 19 474,70 € FOB Antwerp ; + transport 3 137,20 + assurance 333,00 = 22 944,90 € CIF Douala.

### UC-08 — Créer une facture commerciale à partir d'une proforma

| **Identifiant** | UC-08 |
| --- | --- |
| **Nom** | Créer une facture commerciale à partir d'une proforma |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (reste, blocage, contrôle du numéro) |
| **Priorité** | CRITIQUE — module Facturation |
| **Fréquence** | Une par conteneur, plusieurs par semaine |
| **Préconditions** | Droit « Créer » sur Facturation. Une proforma en cours existe. |
| **Postconditions (succès)** | La facture est enregistrée, numérotée ; le reste de la proforma diminue d'autant. |
| **Postconditions (échec)** | Rien n'est enregistré ; le reste est inchangé. |

#### Scénario nominal

1. L'agent clique sur « Nouvelle facture », type « Commerciale » (ou « + Facture commerciale » depuis la fiche proforma, UC-10).
2. Il choisit la proforma d'origine parmi les proformas en cours ; le client et le fournisseur en découlent.
3. Le système reprend le client, le fournisseur, la devise, la langue, les marchandises et les prix, et affiche le reste avant (balles, kg, montant).
4. Il saisit le n° du conteneur, le n° de scellé s'il le connaît (RG-123), et les quantités de ce conteneur (colis, poids).
5. Le système recalcule les totaux et affiche « Cette facture » et le reste après, avec la barre d'avancement.
6. Il saisit le fret et l'assurance de ce conteneur, puis les informations d'expédition.
7. Le système affiche la liste « Avant d'exporter » (client, proforma liée, quantités dans le reste, conteneur relié).
8. Il saisit le n° de facture tel qu'imprimé par le fournisseur ; s'il ne suit pas le format attendu de ce fournisseur, le système avertit sans bloquer (RG-21) ; la date du jour est proposée et reste modifiable. Il clique sur « Enregistrer » ; le système vérifie le reste dans la même opération, enregistre et journalise.
9. Perspective, hors v1 : si un n° de conteneur est saisi, le système relie la facture au conteneur, ou le crée au statut « attendu » (étend UC-13).

#### Scénarios alternatifs

- **A1** Dernière facture du lot : le reste tombe à zéro ; le système propose de clôturer la proforma (UC-11), sans le faire d'office.
- **A2** Prix différent de la proforma : le système signale l'écart sur la ligne et laisse l'agent le résoudre ; il ne corrige rien de lui-même.

#### Scénarios d'exception

- **E1** Quantité supérieure au reste (balles, kg ou montant) : le système bloque l'enregistrement et affiche l'écart.
- **E2** Proforma clôturée ou annulée entre-temps : refus avec le motif.
- **E3** N° de conteneur déjà relié à une autre facture : refus.
- **E4** N° de facture déjà utilisé : refus, le système indique la facture qui le porte.

#### Règles de gestion

- **RG-21** Numéro des factures commerciales : saisi par l'agent tel que le fournisseur l'imprime (ex. EX-000823-2026 chez Textile House, 2026 00 407 chez Eurofrip), unique pour un même fournisseur. La fiche du fournisseur peut indiquer un format attendu avec un exemple ; un n° qui ne le suit pas donne un avertissement, jamais un refus. La numérotation automatique est une perspective (§14).
- **RG-22** Une facture commerciale découle d'une seule proforma, en cours, du même client et du même fournisseur.
- **RG-23** Reste d'une proforma = total de la proforma − somme des factures commerciales non annulées, suivi en balles, en kg et en montant.
- **RG-24** L'enregistrement est bloqué si une quantité (balles, kg ou montant) dépasse le reste ; la vérification se fait au moment de l'enregistrement, pour éviter deux factures simultanées sur le même reste.
- **RG-25** Un conteneur = une facture commerciale : un n° de conteneur ne peut être relié qu'à une seule facture non annulée.
- **RG-104** Une facture, proforma ou commerciale, reste modifiable tant qu'elle n'est pas annulée ; chaque modification est journalisée (auteur, date, valeurs avant et après) et l'administrateur voit qui a modifié quoi dans le détail de la facture.

### UC-09 — Prévisualiser et exporter une facture

| **Identifiant** | UC-09 |
| --- | --- |
| **Nom** | Prévisualiser et exporter une facture |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (génération des fichiers) |
| **Priorité** | CRITIQUE |
| **Fréquence** | À chaque facture |
| **Préconditions** | Droit « Consulter » sur Facturation ; la facture est enregistrée (ou en brouillon). |
| **Postconditions (succès)** | Le fichier est téléchargé ou imprimé ; l'export est journalisé. |
| **Postconditions (échec)** | Aucun fichier. |

#### Scénario nominal

1. L'agent clique sur « Aperçu et export ».
2. Le système affiche la facture en page A4, sur le modèle du fournisseur : logo et en-tête, cadre client, n°, conteneurs, tableau, fret, assurance, total CIF, origine, destination, paiement.
3. L'agent choisit Imprimer, PDF, Word (.docx) ou Image.
4. Le système génère le fichier et le télécharge, ou ouvre l'impression.

#### Scénarios alternatifs

- **A1** « Modifier » ramène au formulaire, tant que la facture n'est pas annulée.

#### Règles de gestion

- **RG-26** L'export reproduit exactement le modèle fourni par le fournisseur : mêmes positions, polices, cadres et libellés ; les nombres suivent le format de la langue de la facture.
- **RG-27** Un brouillon peut être prévisualisé mais s'exporte avec la mention « BROUILLON » en filigrane.

### UC-10 — Consulter la fiche d'une proforma

| **Identifiant** | UC-10 |
| --- | --- |
| **Nom** | Consulter la fiche d'une proforma |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Plusieurs fois par semaine |
| **Préconditions** | Droit « Consulter » sur Facturation. |
| **Postconditions (succès)** | L'agent connaît le reste et la traçabilité de la proforma. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre la fiche depuis la fiche fournisseur, l'accueil ou la recherche.
2. Le système affiche le n°, le statut, le client, la date, les conteneurs prévus.
3. Le système affiche total, déduit et restant en balles, kg et montant, et l'avancement.
4. Le système liste les factures commerciales sorties : n°, date, balles, kg, montant, conteneur, reste après chacune.
5. L'agent peut voir la proforma (UC-09), la clôturer ou la rouvrir (UC-11), ou créer une facture commerciale (UC-08).

#### Règles de gestion

- **RG-28** Avancement = montant facturé ÷ total de la proforma, en pourcentage arrondi à l'unité ; le nombre de factures sorties est comparé au nombre de conteneurs prévus.

### UC-11 — Clôturer ou rouvrir une proforma

| **Identifiant** | UC-11 |
| --- | --- |
| **Nom** | Clôturer ou rouvrir une proforma |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (journal) |
| **Priorité** | HAUTE |
| **Fréquence** | Une fois par proforma |
| **Préconditions** | Droit « Modifier » sur Facturation. |
| **Postconditions (succès)** | La proforma passe « clôturée » (ou revient « en cours »). |
| **Postconditions (échec)** | Statut inchangé. |

#### Scénario nominal

1. Sur la fiche proforma, l'agent clique sur « Clôturer ».
2. Le système affiche le reste actuel et demande confirmation.
3. L'agent confirme ; le système enregistre la clôture, son auteur et sa date.

#### Scénarios alternatifs

- **A1** Rouvrir : sur une proforma clôturée, « Rouvrir » la remet « en cours » après confirmation.
- **A2** Clôture avec un reste non nul : le système l'autorise, avec un avertissement indiquant le reste abandonné.

#### Règles de gestion

- **RG-29** Une proforma n'est jamais clôturée automatiquement, même à reste nul ; une proforma clôturée n'accepte plus de facture commerciale et n'est plus proposée dans la liste des proformas en cours à la création d'une facture, tant qu'elle n'est pas rouverte.
- **RG-30** Chaque clôture et réouverture est journalisée avec son auteur et sa date.

### UC-12 — Annuler une facture

| **Identifiant** | UC-12 |
| --- | --- |
| **Nom** | Annuler une facture |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | Système |
| **Priorité** | MOYENNE |
| **Fréquence** | Rare |
| **Préconditions** | Droit « Supprimer » sur Facturation (par défaut : administrateur). |
| **Postconditions (succès)** | La facture est « annulée » ; pour une commerciale, son montant revient au reste de la proforma. |
| **Postconditions (échec)** | Statut inchangé. |

#### Scénario nominal

1. L'administrateur ouvre la facture et clique sur « Annuler la facture ».
2. Le système demande un motif (obligatoire) et une confirmation.
3. Le système passe la facture au statut « annulée », détache son conteneur et recalcule le reste de la proforma.
4. La facture reste visible, barrée, dans les listes et sur la fiche proforma.

#### Scénarios d'exception

- **E1** Proforma ayant des factures commerciales non annulées : annulation refusée ; il faut d'abord annuler ces factures.

#### Règles de gestion

- **RG-31** L'annulation est logique : la facture et son numéro restent en base, le motif et l'auteur sont journalisés.
- **RG-32** Une proforma ne peut être annulée que si toutes ses factures commerciales le sont déjà.

## 4. Groupe Conteneurs

Chaque conteneur passe par trois statuts dans l'ordre : Attendu, Arrivé (au port de Douala), Sorti. La date attendue peut être reportée autant de fois que nécessaire ; chaque report est conservé.

### UC-13 — Ajouter un conteneur

| **Identifiant** | UC-13 |
| --- | --- |
| **Nom** | Ajouter un conteneur |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système ; UC-08 (création automatique) |
| **Priorité** | CRITIQUE — module Conteneurs |
| **Fréquence** | Plusieurs par semaine |
| **Préconditions** | Droit « Créer » sur Conteneurs. Le client existe. |
| **Postconditions (succès)** | Le conteneur est enregistré au statut « attendu » avec sa date d'origine. |
| **Postconditions (échec)** | Rien n'est enregistré. |

#### Scénario nominal

1. L'agent clique sur « Ajouter un conteneur ».
2. Il saisit le n° de conteneur, choisit la taille (20', 40' ou 40' HC) et saisit le n° de scellé s'il le connaît.
3. Il choisit le client et le fournisseur, et saisit le n° de BL s'il le connaît.
4. Il saisit la date attendue (estimée) et, s'il les connaît, le navire et des notes.
5. Il clique sur « Enregistrer » ; le système vérifie l'unicité du n°, avertit si une information manque (BL, fournisseur, date attendue…) sans bloquer, enregistre et journalise.

#### Scénarios alternatifs

- **A1** Perspective, hors v1 — création depuis une facture commerciale (UC-08, pas 9) : n°, client et proforma sont repris de la facture ; l'agent complète la date attendue.
- **A2** Perspective, hors v1 — lien avec un dossier TDM : l'agent choisit le dossier (B/L, navire, provenance) depuis la fiche (UC-17).
- **A3** Perspective, hors v1 — lien avec la proforma d'origine : l'agent choisit la proforma parmi celles du client.

#### Scénarios d'exception

- **E1** N° au format inhabituel : le système affiche « Vérifiez le n° : il compte d'ordinaire 4 lettres et 7 chiffres (ex. TMCU 000001 1) » et demande confirmation, sans bloquer.
- **E2** N° déjà enregistré : le système propose d'ouvrir la fiche existante.

#### Règles de gestion

- **RG-33** Le n° de conteneur est unique ; un n° qui ne suit pas la norme ISO 6346 (4 lettres + 7 chiffres, espaces facultatifs) déclenche un avertissement, jamais un refus.
- **RG-34** La première date attendue est conservée comme « date d'origine » et n'est jamais modifiée ; les reports changent la date attendue courante.
- **RG-35** Un conteneur relié à une facture commerciale reprend son client et sa proforma ; ils ne sont plus modifiables sur le conteneur.
- **RG-105** Pour ajouter un conteneur, seuls le n°, la taille et le client sont obligatoires ; une information manquante (BL, fournisseur, date attendue) donne un avertissement, jamais un blocage.
- **RG-123** La taille d'un conteneur est 20', 40' ou 40' HC. Le n° de scellé est facultatif ; saisi sur le conteneur ou sur la facture commerciale, il s'imprime sur la facture à côté du n° de conteneur (ex. MSNU761534/7, seal HO575943).

### UC-14 — Consulter et filtrer la liste des conteneurs

| **Identifiant** | UC-14 |
| --- | --- |
| **Nom** | Consulter et filtrer la liste des conteneurs |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (calcul des retards) |
| **Priorité** | CRITIQUE |
| **Fréquence** | Plusieurs fois par jour |
| **Préconditions** | Droit « Consulter » sur Conteneurs. |
| **Postconditions (succès)** | L'agent voit l'état de chaque conteneur. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre « Conteneurs » ; le système affiche l'onglet du mois en cours.
2. Le système affiche pour chaque conteneur : n°, taille, client, fournisseur, statut (avec le retard éventuel), date attendue, date d'arrivée, date de sortie et jours au port (RG-108).
3. L'agent filtre par statut (Tous, Attendus, Au port, Sortis), par client, par fournisseur ou par nombre de jours au port, ou cherche un n°.
4. L'agent clique sur une ligne ; le système ouvre à droite le détail : statut, proforma, facture, navire, parcours.
5. Depuis le détail, l'agent ouvre la fiche (UC-17) ou modifie la date (UC-15).

#### Scénarios alternatifs

- **A1** Onglet « Historique » : conteneurs sortis les mois passés, filtrables par mois.
- **A2** Imprimer ou exporter la liste affichée en PDF, Word ou Excel, avec les filtres appliqués (ex. conteneurs au port depuis plus de 10 jours).

#### Règles de gestion

- **RG-36** Un conteneur est en retard s'il est « attendu » et que sa date attendue est dépassée ; le retard s'affiche en jours depuis la date attendue courante.
- **RG-37** L'onglet du mois en cours montre les conteneurs non sortis, et ceux sortis dans le mois ; l'historique montre ceux sortis les mois précédents.
- **RG-38** Dans la liste, la date correspondant au statut est en gras ; une date d'origine différente de la date attendue s'affiche barrée à côté d'elle.
- **RG-106** Alertes d'arrivée : l'administrateur et les utilisateurs qu'il désigne reçoivent, par e-mail et en notification push, la liste des conteneurs attendus dans 7 jours, puis dans 3 jours, puis le lendemain. L'administrateur peut changer ces échéances (UC-45).

### UC-15 — Modifier la date attendue (report)

| **Identifiant** | UC-15 |
| --- | --- |
| **Nom** | Modifier la date attendue (report) |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (historique) |
| **Priorité** | HAUTE |
| **Fréquence** | Plusieurs par semaine |
| **Préconditions** | Droit « Modifier » sur Conteneurs. Le conteneur est « attendu ». |
| **Postconditions (succès)** | La nouvelle date est la date attendue ; le report est ajouté à l'historique. |
| **Postconditions (échec)** | Date inchangée. |

#### Scénario nominal

1. L'agent clique sur « Modifier la date » dans la liste, le détail ou la fiche.
2. Le système ouvre une fenêtre avec la date actuelle (non modifiable).
3. L'agent saisit la nouvelle date et choisit un motif (retard du navire, transbordement, congestion au port, autre).
4. Il clique sur « Enregistrer le report » ; le système enregistre le report et met à jour la date attendue.
5. La liste affiche la nouvelle date, l'ancienne barrée (RG-38) ; le retard est recalculé.

#### Scénarios d'exception

- **E1** Nouvelle date identique à l'actuelle : refus.
- **E2** Conteneur déjà arrivé ou sorti : le bouton n'est pas proposé.

#### Règles de gestion

- **RG-39** Un report n'est possible que pour un conteneur « attendu » ; le nombre de reports n'est pas limité.
- **RG-40** Chaque report enregistre l'ancienne date, la nouvelle date, le motif, l'auteur et la date de saisie ; un report n'est jamais supprimé.
- **RG-107** Toute modification d'un conteneur (date attendue, statut, informations, notes) est journalisée ; l'administrateur voit dans le détail du conteneur qui a modifié quoi et quand.

### UC-16 — Enregistrer l'arrivée et la sortie

| **Identifiant** | UC-16 |
| --- | --- |
| **Nom** | Enregistrer l'arrivée et la sortie |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (notifications) |
| **Priorité** | CRITIQUE |
| **Fréquence** | Plusieurs par semaine |
| **Préconditions** | Droit « Modifier » sur Conteneurs. |
| **Postconditions (succès)** | Le statut et la date correspondante sont enregistrés. |
| **Postconditions (échec)** | Statut inchangé. |

#### Scénario nominal

1. Sur la fiche du conteneur, l'agent choisit le statut « Arrivé » et saisit la date d'arrivée.
2. Le système enregistre, journalise et retire le conteneur des retards ; il compte dès lors ses jours au port, mis à jour chaque jour (RG-108).
3. Plus tard, l'agent choisit « Sorti » et saisit la date de sortie.
4. Le système enregistre ; le conteneur passe dans l'historique au mois suivant (RG-37) ; sa durée totale au port reste affichée.

#### Scénarios d'exception

- **E1** Date d'arrivée dans le futur, ou date de sortie antérieure à l'arrivée : refus.
- **E2** Passage direct d'« attendu » à « sorti » : refus, la date d'arrivée est demandée d'abord.

#### Règles de gestion

- **RG-41** Les statuts se suivent dans l'ordre Attendu, Arrivé, Sorti ; la date d'arrivée ne dépasse pas aujourd'hui et la date de sortie n'est pas antérieure à l'arrivée.
- **RG-42** Revenir à un statut précédent (erreur de saisie) est réservé à l'administrateur et journalisé.
- **RG-108** Jours au port = date de sortie (ou aujourd'hui tant que le conteneur n'est pas sorti) − date d'arrivée. La liste des conteneurs se filtre sur ce nombre (ex. plus de 10 jours) et s'imprime.

### UC-17 — Consulter la fiche d'un conteneur

| **Identifiant** | UC-17 |
| --- | --- |
| **Nom** | Consulter la fiche d'un conteneur |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Plusieurs fois par jour |
| **Préconditions** | Droit « Consulter » sur Conteneurs. |
| **Postconditions (succès)** | L'agent dispose de toute l'information du conteneur. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre la fiche depuis la liste, l'accueil ou la recherche.
2. Le système affiche les informations (n°, taille, client, proforma d'origine), le statut et les dates.
3. Le système affiche l'historique des reports et l'écart entre la date d'origine et l'arrivée.
4. Le système affiche le dossier lié : fournisseur, proforma, facture commerciale (balles, kg, montant), dossier TDM, B/L, navire, provenance.
5. Le système affiche le parcours (Attendu, Arrivé, Sorti) avec les dates.
6. L'agent peut modifier les informations et les notes (droit « Modifier »), reporter la date (UC-15) ou changer le statut (UC-16).

#### Règles de gestion

- **RG-43** Écart d'arrivée = date d'arrivée − date d'origine, en jours ; il est affiché avec le nombre de reports (ex. « 1 report · arrivé avec 6 jours d'écart »).

## 5. Groupe Archivage

Un dossier archivé regroupe tous les fichiers d'une opération (avis, BL, cotation, DI, document unique, facture, quittance, RVC…) sous son n° de BL. Il est classé par année puis par mois d'après la date saisie.

### UC-18 — Archiver un dossier

| **Identifiant** | UC-18 |
| --- | --- |
| **Nom** | Archiver un dossier |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (stockage, empreintes) |
| **Priorité** | CRITIQUE — module Archivage |
| **Fréquence** | Plusieurs par semaine |
| **Préconditions** | Droit « Créer » sur Archivage. Le client existe. |
| **Postconditions (succès)** | Le dossier et ses fichiers sont enregistrés et classés. |
| **Postconditions (échec)** | Aucun fichier n'est conservé. |

#### Scénario nominal

1. L'agent clique sur « Archiver un dossier ».
2. Il saisit le n° de BL, choisit le client et saisit la date du dossier.
3. Le système indique où le dossier sera classé (ex. « 2026 › Novembre »).
4. L'agent glisse-dépose les fichiers, ou clique sur « Parcourir mes fichiers ».
5. Le système envoie chaque fichier, affiche son nom, sa taille et « Prêt », puis le nombre total et la taille totale.
6. L'agent renomme si besoin le libellé d'un fichier (par défaut : son nom sans extension).
7. L'agent clique sur « Archiver le dossier » ; le système enregistre le dossier, relie les fichiers et journalise.

#### Scénarios alternatifs

- **A1** Lier le dossier à un dossier TDM ou à un conteneur : l'agent les choisit dans le formulaire.
- **A2** Retirer un fichier avant l'archivage : « Retirer » ou « Tout retirer ».

#### Scénarios d'exception

- **E1** N° de BL déjà archivé : le système propose d'ajouter les fichiers au dossier existant (UC-20, A1).
- **E2** Fichier refusé (type non accepté ou trop lourd) : il est signalé et n'est pas envoyé.
- **E3** Fichier identique à un fichier déjà archivé : avertissement avec le dossier où il se trouve ; l'agent peut le garder.

#### Règles de gestion

- **RG-44** Le n° de BL est unique parmi les dossiers archivés.
- **RG-45** Le classement (année, mois) suit la date saisie du dossier, pas la date d'envoi des fichiers.
- **RG-46** Seuls les PDF sont acceptés, 10 Mo au plus par fichier ; le nombre de fichiers n'est pas limité.
- **RG-47** Chaque fichier est identifié par son empreinte SHA-256, qui sert à détecter les doublons.
- **RG-48** Les fichiers sont stockés hors de la base, tels qu'envoyés, et ne sont jamais modifiés par l'outil.

### UC-19 — Parcourir les archives par année et par mois

| **Identifiant** | UC-19 |
| --- | --- |
| **Nom** | Parcourir les archives par année et par mois |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Quotidienne |
| **Préconditions** | Droit « Consulter » sur Archivage. |
| **Postconditions (succès)** | L'agent trouve le dossier recherché. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre « Archivage » ; le système affiche les années et, pour l'année en cours, les mois avec leur nombre de dossiers.
2. L'agent choisit un mois ; le système liste ses dossiers : n° de BL, client, date, nombre de fichiers, taille.
3. L'agent ouvre un dossier (UC-20) ou télécharge tout le dossier.

#### Scénarios alternatifs

- **A1** Mois sans dossier : le système affiche « Aucun dossier archivé ce mois-ci » et le bouton « Archiver un dossier ».

### UC-20 — Consulter un dossier archivé et télécharger ses fichiers

| **Identifiant** | UC-20 |
| --- | --- |
| **Nom** | Consulter un dossier archivé et télécharger ses fichiers |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (fichier .zip) |
| **Priorité** | HAUTE |
| **Fréquence** | Quotidienne |
| **Préconditions** | Droit « Consulter » sur Archivage. |
| **Postconditions (succès)** | Les fichiers demandés sont téléchargés. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Le système affiche le n° de BL, le client, la date, le classement et le contenu (nombre de fichiers, taille totale).
2. Le système liste les fichiers : libellé, date d'envoi, type, taille.
3. L'agent clique sur « Télécharger » pour un fichier, ou sur « Tout télécharger (.zip) ».
4. Le système fournit le fichier, ou construit le .zip et le fournit, puis journalise le téléchargement.

#### Scénarios alternatifs

- **A1** Ajouter des fichiers (droit « Créer ») : même dépôt qu'en UC-18, pas 4 à 6.
- **A2** Modifier le n° de BL, le client ou la date (droit « Modifier ») : le dossier est reclassé si la date change de mois.
- **A3** Retirer un fichier (utilisateur autorisé, RG-50) : le fichier est détaché du dossier et conservé dans le stockage ; l'action est journalisée.

#### Règles de gestion

- **RG-49** Le .zip est nommé « n° de BL\_client\_aaaa-mm-jj.zip » et contient chaque fichier sous son libellé.
- **RG-50** Seuls les utilisateurs autorisés par l'administrateur (droit « Modifier » ou « Supprimer » sur Archivage) modifient un dossier archivé ou en retirent un fichier ; aucun fichier n'est effacé du stockage depuis l'outil.

### UC-21 — Rechercher dans les archives

| **Identifiant** | UC-21 |
| --- | --- |
| **Nom** | Rechercher dans les archives |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Quotidienne |
| **Préconditions** | Droit « Consulter » sur Archivage. |
| **Postconditions (succès)** | L'agent ouvre le dossier ou télécharge le fichier trouvé. |
| **Postconditions (échec)** | Aucun résultat. |

#### Scénario nominal

1. L'agent tape un terme dans « Rechercher dans les archives ».
2. Le système cherche dans toutes les années : n° de BL, nom du client, libellés de fichiers.
3. Le système affiche les résultats avec les filtres Tout, Dossiers, Fichiers et leur nombre.
4. Pour un fichier, l'agent clique sur « Ouvrir le dossier » ou « Télécharger ».

#### Règles de gestion

- **RG-51** La recherche dans les archives porte sur toutes les années, ignore la casse et les accents, et trie les résultats par date de dossier décroissante.

## 6. Groupe Registre H.A.D

Le registre des Honoraires d'Agréé en Douane (H.A.D) couvre toute l'année en un seul endroit. Chaque ligne correspond à un dossier TDM ; la retenue de 5 % et le reçu sont calculés. Il remplace le fichier Excel annuel à une feuille par mois, dont les anomalies (totaux faux, montants saisis en dur, dates hors du mois, NIU incohérents) ne peuvent plus se produire.

### UC-22 — Enregistrer un dossier au registre H.A.D

| **Identifiant** | UC-22 |
| --- | --- |
| **Nom** | Enregistrer un dossier au registre H.A.D |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (numéro de dossier, calculs) |
| **Priorité** | CRITIQUE — module Registre H.A.D |
| **Fréquence** | Une dizaine par mois |
| **Préconditions** | Droit « Créer » sur Registre H.A.D. Le client existe. |
| **Postconditions (succès)** | Le dossier TDM est créé (ou complété) et sa ligne figure au registre du mois. |
| **Postconditions (échec)** | Rien n'est enregistré. |

#### Scénario nominal

1. L'agent ouvre « Registre H.A.D » et clique sur « Ajouter un dossier ».
2. Le système propose le numéro interne suivant de l'année (ex. TDM 092). Le champ date est vide (RG-109) : l'agent tape seulement les chiffres, les barres s'ajoutent pendant la frappe (RG-118).
3. L'agent choisit le client ; le système reprend son NIU.
4. L'agent saisit le n° de dossier douane (DAU) ; le système propose 274 111 comme montant des H.A.D afférents, montant habituel modifiable (RG-110).
5. Le système affiche la retenue (5 %) et le reçu au fil de la saisie.
6. L'agent clique sur « Enregistrer le dossier » ; le système crée le dossier TDM et sa ligne au registre, puis met à jour les totaux.

#### Scénarios alternatifs

- **A1** Le dossier TDM existe déjà (créé par une cotation, UC-26) : l'agent le choisit, et seule la ligne H.A.D est ajoutée.
- **A2** Client sans NIU : le système avertit et propose de compléter la fiche client ; l'enregistrement reste possible, la ligne est marquée « NIU manquant ».

#### Scénarios d'exception

- **E1** Le dossier a déjà une ligne au registre : refus, le système ouvre la ligne existante.
- **E2** Date en dehors du mois affiché : le système demande confirmation et enregistre la ligne dans le mois de sa date.

#### Règles de gestion

- **RG-52** Le numéro interne du dossier suit le format « TDM 000 », attribué par le système ; la séquence repart à 1 le 1er janvier.
- **RG-53** Retenue = H.A.D afférents × 5 %, calculée au centime, sans arrondi au franc ; reçu = H.A.D afférents − retenue. Exemple : H.A.D 274 144 → retenue 13 707,20, reçu 260 436,80. Le reçu est le montant « HAD » du récapitulatif mensuel (UC-47).
- **RG-54** Le NIU est copié depuis la fiche client au moment de l'enregistrement ; il n'est jamais saisi à la main sur la ligne.
- **RG-55** Une ligne est rangée dans le mois de la date du dossier, pas dans celui du jour de saisie ; un même dossier n'a qu'une seule ligne au registre.
- **RG-56** Les montants H.A.D sont en FCFA, conservés au centime (2 décimales) et affichés sans zéro inutile (ex. 260 436,8 ; 304 669,75).
- **RG-109** La date d'une ligne H.A.D est celle du dossier : le champ n'est jamais prérempli avec la date du jour. La date de saisie est enregistrée à part, dans le journal.
- **RG-110** Le montant H.A.D proposé par défaut est 274 111 FCFA, modifiable sur la ligne ; l'administrateur change ce montant habituel dans les paramètres (UC-45).
- **RG-118** Dans tout l'outil, une date se saisit au clavier avec ses seuls chiffres : l'utilisateur tape 25, la barre s'ajoute ; il tape 07, la seconde barre s'ajoute ; il tape 2003, et le champ affiche 25/07/2003. Il ne tape jamais les séparateurs, et les dates s'affichent partout au format jj/mm/aaaa.

### UC-23 — Consulter le registre d'un mois

| **Identifiant** | UC-23 |
| --- | --- |
| **Nom** | Consulter le registre d'un mois |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (totaux) |
| **Priorité** | HAUTE |
| **Fréquence** | Hebdomadaire |
| **Préconditions** | Droit « Consulter » sur Registre H.A.D. |
| **Postconditions (succès)** | L'agent voit les lignes et les totaux du mois. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre le registre ; le système affiche l'onglet « Par mois » sur le mois en cours.
2. Le système affiche les indicateurs du mois : nombre de dossiers, H.A.D, retenue, reçu.
3. Le système liste les lignes : n° de dossier, date, client, NIU, n° DAU, H.A.D, retenue, reçu, puis la ligne de total.
4. L'agent change de mois avec les boutons du mois.

#### Règles de gestion

- **RG-57** Le total d'un mois est toujours la somme de ses lignes ; aucun total n'est saisi ni stocké.

### UC-24 — Consulter le récapitulatif annuel et exporter le registre

| **Identifiant** | UC-24 |
| --- | --- |
| **Nom** | Consulter le récapitulatif annuel et exporter le registre |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Administrateur ; Système (fichier Excel) |
| **Priorité** | HAUTE |
| **Fréquence** | Mensuelle |
| **Préconditions** | Droit « Consulter » sur Registre H.A.D. |
| **Postconditions (succès)** | Le récapitulatif est affiché ; le fichier Excel est téléchargé. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre l'onglet « Récapitulatif de l'année ».
2. Le système affiche par mois : nombre de dossiers, H.A.D, retenue, reçu, puis le total de l'année.
3. L'agent clique sur « Exporter en Excel ».
4. Le système génère un classeur : une feuille par mois au format du registre actuel, et une feuille récapitulative.

#### Règles de gestion

- **RG-58** Dans l'export Excel, les montants sont des nombres et les totaux sont des formules de somme, pour que le fichier reste juste s'il est retouché.

### UC-25 — Corriger une ligne du registre

| **Identifiant** | UC-25 |
| --- | --- |
| **Nom** | Corriger une ligne du registre |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (journal, cotation liée) |
| **Priorité** | MOYENNE |
| **Fréquence** | Rare |
| **Préconditions** | Droit « Modifier » sur Registre H.A.D. |
| **Postconditions (succès)** | La ligne est corrigée ; la correction est journalisée. |
| **Postconditions (échec)** | Ligne inchangée. |

#### Scénario nominal

1. L'agent clique sur une ligne du registre ; le système ouvre le formulaire prérempli.
2. L'agent corrige la date, le n° DAU ou le montant H.A.D.
3. Le système recalcule retenue et reçu ; l'agent enregistre.
4. Le système journalise les valeurs avant et après, et met à jour la cotation liée si elle n'est pas encore facturée (RG-65).

#### Scénarios d'exception

- **E1** La cotation liée est déjà facturée : le système avertit que la facture n'est pas modifiée et que l'écart doit être traité à part.

#### Règles de gestion

- **RG-59** Toute correction du registre est journalisée avec les valeurs avant et après, l'auteur et la date ; une ligne n'est jamais supprimée, seulement annulée par un administrateur.

### UC-47 — Éditer le récapitulatif mensuel des dossiers

| **Identifiant** | UC-47 |
| --- | --- |
| **Nom** | Éditer le récapitulatif mensuel des dossiers |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Administrateur ; Système (calcul, document Word) |
| **Priorité** | HAUTE |
| **Fréquence** | Une fois par mois |
| **Préconditions** | Droit « Consulter » sur Registre H.A.D. Le registre du mois contient au moins un dossier. |
| **Postconditions (succès)** | Le récapitulatif du mois est imprimé ou téléchargé ; l'export est journalisé. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Depuis le registre, l'agent clique sur « Récapitulatif du mois ».
2. Le système propose le mois en cours ; l'agent choisit le mois voulu.
3. Le système liste les dossiers du mois : N° (01, 02…), client et HAD, c'est-à-dire le montant reçu après la retenue douane.
4. Le système calcule le total et affiche le document A4 : date d'édition encadrée, titre « RECAPITULATIF DOSSIERS TRANSIT DES MONTAGNES » suivi du mois, tableau et ligne TOTAL.
5. L'agent ajuste si besoin la date imprimée (par défaut, la date du jour).
6. L'agent choisit Imprimer, PDF ou Word (.docx) ; le système génère le fichier.

#### Scénarios alternatifs

- **A1** Mois sans dossier : le système affiche « Aucun dossier enregistré ce mois-ci » et ne propose pas d'export.
- **A2** Une ligne est corrigée après l'édition (UC-25) : le récapitulatif réédité reprend la valeur corrigée ; l'ancien fichier n'est pas modifié.

#### Règles de gestion

- **RG-101** Le récapitulatif d'un mois liste les dossiers du registre dont la date tombe dans ce mois, lignes annulées exclues, numérotés 01, 02… dans l'ordre de leur date puis de leur n° de dossier. Colonnes : N°, CLIENT, HAD (montant reçu après retenue, RG-53).
- **RG-102** Le total est la somme des HAD des lignes affichées, calculée par le système, jamais saisie ; il est suivi de « FCFA ». Exemple de novembre 2026 : 12 dossiers, total 3 193 372,55 FCFA (le document fait à la main affichait 3 195 342,1, soit 1 969,55 de trop).
- **RG-103** Le document reproduit le modèle Word actuel : date encadrée en haut à droite (date d'édition par défaut, modifiable), titre et mois en majuscules soulignés, tableau à trois colonnes, ligne TOTAL ; nombres au format français (espace des milliers, virgule décimale).

## 7. Groupe Facture & Cotation

Une cotation chiffre un dossier TDM pour le client : débours (frais avancés) et prestations (frais de TDM). Elle est ensuite transformée en facture avec les mêmes lignes. Les deux s'impriment sur le modèle Word actuel de TDM.

### UC-26 — Établir une cotation

| **Identifiant** | UC-26 |
| --- | --- |
| **Nom** | Établir une cotation |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (reprise H.A.D, calculs, montant en lettres) |
| **Priorité** | CRITIQUE — module Facture & Cotation |
| **Fréquence** | Une par dossier |
| **Préconditions** | Droit « Créer » sur Facture & Cotation. Le client existe. |
| **Postconditions (succès)** | La cotation est enregistrée pour le dossier TDM. |
| **Postconditions (échec)** | Rien n'est enregistré. |

#### Scénario nominal

1. L'agent ouvre « Facture & Cotation », onglet « Cotation ».
2. Le système propose le lieu « Douala » (modifiable). L'agent saisit la date ; le système en déduit la date de la facture (date − 7 jours) et celle de la cotation (date + 14 jours), modifiables (RG-112). Il choisit le client (« Doit ») ; le système reprend son adresse et son NIU.
3. Il choisit le dossier TDM (ou en crée un) ; le système reprend les données déjà connues du dossier.
4. Il complète : total colis, désignation, poids volume, valeur imposable, navire ou vol, B/L, provenance, date d'arrivée, type de déclaration (IM4, IM5…).
5. Le système remplit les débours : droits de douane proposés à 12 108 698 (modifiables), puis taxe de débarquement, acconage, relevage vide, frais de dossier acconier, pesée des conteneurs, transport ville et divers à leurs valeurs enregistrées (RG-111) ; il ajoute la ligne « Avoir HAD », en déduction.
6. Le système remplit les prestations : frais de dossier à sa valeur enregistrée, « HAD » et commission transit ; la ligne « Com./Débours 2 % si préfinancé » reste vide et figure toujours sur le document (RG-62).
7. Le système calcule les totaux et écrit le montant en toutes lettres.
8. L'agent enregistre ; le système journalise.

#### Scénarios alternatifs

- **A1** Ajouter une ligne libre de débours ou de prestation : « + Ajouter une ligne ».
- **A2** Dossier sans ligne au registre H.A.D : les lignes « Avoir HAD » et « HAD » restent à 0, avec un avertissement.

#### Scénarios d'exception

- **E1** Poids absent : la commission transit ne peut pas être calculée ; le champ est signalé.

#### Règles de gestion

- **RG-60** Total débours = droits de douane + taxe de débarquement + acconage + relevage vide + frais de dossier acconier + pesée des conteneurs + transport ville + divers − Avoir HAD ; total prestations = frais de dossier + HAD + commission transit ; total général = débours + prestations.
- **RG-61** Commission transit = deux premiers chiffres du poids en kg × 629. Exemple : 24 790 kg → 24 × 629 = 15 096. Le 629 est un tarif fixé par le CDA, modifiable par l'administrateur (UC-45). Sous 10 000 kg, on prend le premier chiffre : 9 500 kg → 9 × 629 = 5 661.
- **RG-62** La ligne « Com./Débours 2 % si préfinancé » est vide par défaut et figure toujours sur la cotation et la facture exportées.
- **RG-63** Les montants de la cotation sont en FCFA, sans décimale ; seule la ligne « Avoir HAD » est négative.
- **RG-64** Le montant total est écrit en toutes lettres en français (ex. « Treize millions sept cent dix-neuf mille cent dix-neuf francs »).
- **RG-65** « Avoir HAD » (débours, négatif) et « HAD » (prestations) reprennent le reçu du dossier au registre H.A.D, arrondi au franc ; ils suivent ses corrections tant que la cotation n'est pas facturée.
- **RG-111** Les débours fixes (taxe de débarquement, acconage, relevage vide, frais de dossier acconier, pesée des conteneurs, transport ville, divers) et les frais de dossier sont enregistrés en base ; seul l'administrateur les modifie (UC-45). Valeurs actuelles : taxe de débarquement 99 897, acconage 298 000, relevage vide 26 235, frais de dossier acconier 38 850, pesée 11 925, transport ville 160 000, divers 150 000, frais de dossier 25 000. Les droits de douane sont proposés à 12 108 698 FCFA et restent modifiables sur chaque cotation.
- **RG-112** Le lieu proposé est « Douala ». À partir de la date saisie, la date de la facture vaut date − 7 jours et celle de la cotation date + 14 jours ; les deux restent modifiables et s'impriment en haut de la facture et de la cotation.

### UC-27 — Transformer une cotation en facture

| **Identifiant** | UC-27 |
| --- | --- |
| **Nom** | Transformer une cotation en facture |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Administrateur (signataire) ; Système (numérotation) |
| **Priorité** | CRITIQUE |
| **Fréquence** | Une par dossier |
| **Préconditions** | Droit « Modifier » sur Facture & Cotation. La cotation est enregistrée et non annulée. |
| **Postconditions (succès)** | La facture existe avec son numéro ; la cotation reste consultable. |
| **Postconditions (échec)** | La cotation reste une cotation. |

#### Scénario nominal

1. Sur la cotation, l'agent passe à l'onglet « Facture ».
2. Le système propose le numéro de facture, celui du dossier (RG-66), et la date de facture calculée à la cotation (RG-112), modifiable.
3. L'agent vérifie les lignes, reprises à l'identique, et confirme.
4. Le système enregistre la facture, fige ses montants et journalise.

#### Scénarios d'exception

- **E1** Le reçu H.A.D a changé depuis la cotation : le système met à jour les lignes HAD et affiche les nouveaux totaux avant confirmation.

#### Règles de gestion

- **RG-66** Numéro de facture : par défaut le numéro du dossier TDM (dossier TDM 092 → FACTURE N° 092), unique par année.
- **RG-67** Une facture émise reste modifiable par un utilisateur qui en a le droit ; chaque modification est journalisée (auteur, date, valeurs avant et après) et l'historique est visible dans le détail de la facture.

### UC-28 — Prévisualiser et exporter une cotation ou une facture

| **Identifiant** | UC-28 |
| --- | --- |
| **Nom** | Prévisualiser et exporter une cotation ou une facture |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (fichiers) |
| **Priorité** | HAUTE |
| **Fréquence** | À chaque document |
| **Préconditions** | Droit « Consulter » sur Facture & Cotation. |
| **Postconditions (succès)** | Le fichier est téléchargé ou imprimé ; l'export est journalisé. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent clique sur « Aperçu et export » et choisit « Cotation » ou « Facture ».
2. Le système affiche le document A4 : lieu et date, « Doit », titre, tableau du dossier, débours, prestations, totaux, montant en lettres, signataire.
3. L'agent choisit Imprimer, PDF ou Word (.docx) ; le système génère le fichier.

#### Règles de gestion

- **RG-68** Cotation et facture reproduisent exactement le document Word actuel de TDM ; le signataire (« LA DIRECTION » et son nom) vient des paramètres de l'entreprise (UC-45).

## 8. Groupe Référentiel — Clients, fournisseurs, produits

Ces fiches sont saisies une fois et reprises partout : factures, cotations, registre H.A.D, archivage, conteneurs et analyses SGS.

### UC-29 — Gérer les clients

| **Identifiant** | UC-29 |
| --- | --- |
| **Nom** | Gérer les clients |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (chiffrement, journal) |
| **Priorité** | CRITIQUE — module Référentiel |
| **Fréquence** | Hebdomadaire |
| **Préconditions** | Droit « Créer » ou « Modifier » sur Référentiel. |
| **Postconditions (succès)** | La fiche client est créée ou mise à jour. |
| **Postconditions (échec)** | Fiche inchangée. |

#### Scénario nominal

1. L'agent ouvre « Clients » ; le système affiche la liste (client, login OTP, téléphone, e-mail, NIU) et le nombre de clients.
2. L'agent clique sur « Ajouter un client ».
3. Il saisit le nom, le NIU, l'adresse, le téléphone, l'e-mail et, s'il les a, le mot de passe e-mail, le login OTP et le mot de passe OTP.
4. Il enregistre ; le système vérifie le NIU, chiffre les mots de passe et journalise.

#### Scénarios alternatifs

- **A1** Rechercher un client par nom, NIU ou login OTP.
- **A2** Imprimer ou télécharger la liste en PDF ou Excel (sans mots de passe, RG-70).
- **A3** Désactiver un client : il disparaît des listes de choix mais reste sur ses documents.

#### Scénarios d'exception

- **E1** NIU déjà utilisé par un autre client : refus avec le nom de ce client.
- **E2** Suppression d'un client déjà utilisé : refus, seule la désactivation est proposée.

#### Règles de gestion

- **RG-69** Le NIU est unique quand il est renseigné. Un NIU qui ne ressemble pas au format habituel (14 caractères, ex. M122316320487E) déclenche l'avertissement « Ce NIU semble inhabituel, vérifiez-le » avant confirmation, jamais un refus.
- **RG-70** Les mots de passe des clients (e-mail, OTP) sont chiffrés en base, masqués à l'écran, et n'apparaissent dans aucune liste ni aucun export.
- **RG-71** Un client utilisé dans un document ne peut pas être supprimé, seulement désactivé ; un client désactivé n'est plus proposé dans les nouveaux documents.

### UC-30 — Consulter la fiche d'un client

| **Identifiant** | UC-30 |
| --- | --- |
| **Nom** | Consulter la fiche d'un client |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (journal des affichages) |
| **Priorité** | HAUTE |
| **Fréquence** | Quotidienne |
| **Préconditions** | Droit « Consulter » sur Référentiel. |
| **Postconditions (succès)** | L'agent voit la fiche et l'activité du client. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre la fiche depuis la liste ou la recherche.
2. Le système affiche le nom, « Client depuis … », le nombre de dossiers, les informations et les accès (mots de passe masqués).
3. Le système liste les derniers dossiers : cotations et factures TDM, lignes H.A.D, archives, conteneurs.
4. L'agent peut imprimer la fiche, la télécharger en PDF ou la modifier (UC-29).

#### Scénarios alternatifs

- **A1** Afficher un mot de passe : l'agent clique sur l'œil à côté du champ ; le système l'affiche 30 secondes et journalise l'affichage.

#### Règles de gestion

- **RG-72** Afficher un mot de passe client demande le droit « Modifier » sur Référentiel ; chaque affichage est journalisé (qui, quand, quel champ) et le champ se masque après 30 secondes.

### UC-31 — Gérer les fournisseurs

| **Identifiant** | UC-31 |
| --- | --- |
| **Nom** | Gérer les fournisseurs |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (stockage du logo) |
| **Priorité** | CRITIQUE |
| **Fréquence** | Rare |
| **Préconditions** | Droit « Créer » ou « Modifier » sur Référentiel. |
| **Postconditions (succès)** | La fiche fournisseur est créée ou mise à jour. |
| **Postconditions (échec)** | Fiche inchangée. |

#### Scénario nominal

1. L'agent ouvre « Fournisseurs » ; le système liste les fournisseurs avec le pays, le nombre de proformas en cours, le reste à facturer et le montant restant.
2. L'agent clique sur « Ajouter un fournisseur ».
3. Il saisit le nom, le pays, l'adresse, les identifiants fiscaux, le téléphone, l'e-mail, envoie le logo et, s'il le connaît, indique le format de ses n° de facture avec un exemple (RG-21).
4. Le système montre l'en-tête de facture tel qu'il sera imprimé ; l'agent enregistre.

#### Scénarios d'exception

- **E1** Logo au mauvais format ou trop lourd : refus avec la règle.

#### Règles de gestion

- **RG-73** Le logo est un PNG ou un JPG de 2 Mo au plus.
- **RG-74** Les coordonnées du fournisseur et du client imprimées sur une facture sont figées à son enregistrement : modifier une fiche ne change pas les factures déjà établies.

### UC-32 — Consulter la fiche d'un fournisseur

| **Identifiant** | UC-32 |
| --- | --- |
| **Nom** | Consulter la fiche d'un fournisseur |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Hebdomadaire |
| **Préconditions** | Droit « Consulter » sur Référentiel et sur Facturation. |
| **Postconditions (succès)** | L'agent connaît l'état des proformas du fournisseur. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Le système affiche le logo et les informations du fournisseur.
2. Le système affiche les indicateurs : proformas en cours, reste à facturer (balles, kg), montant restant, déjà facturé.
3. Le système liste les proformas, onglets « En cours » et « Historique » : n°, date, client, statut, total, déduit, restant, avancement.
4. L'agent ouvre une proforma (UC-10).

#### Règles de gestion

- **RG-75** Sur la fiche fournisseur, « reste à facturer » additionne ce qui n'est pas encore facturé sur chacune de ses proformas en cours (balles, kg, montant) ; « déjà facturé » additionne ses factures commerciales non annulées. Exemple : deux proformas en cours avec 300 et 200 balles restantes → reste à facturer 500 balles.

### UC-33 — Gérer le catalogue de produits

| **Identifiant** | UC-33 |
| --- | --- |
| **Nom** | Gérer le catalogue de produits |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Rare |
| **Préconditions** | Droit « Créer » ou « Modifier » sur Référentiel. |
| **Postconditions (succès)** | Le produit est disponible dans les factures. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre « Produits » et clique sur « Ajouter un produit ».
2. Il saisit le libellé interne (ex. « Friperie mixte 3e choix »), la description imprimée en anglais et en français, le code SH et l'unité (bals, bales…) ; le prix se saisit sur chaque facture.
3. Il enregistre ; le produit apparaît dans la liste des marchandises des factures.

#### Règles de gestion

- **RG-76** Le libellé interne d'un produit est unique ; modifier un produit (description, code SH) ne change pas les lignes de factures déjà enregistrées, qui en gardent une copie.

### UC-48 — Gérer les modèles d'impression et les champs spécifiques d'un fournisseur

| **Identifiant** | UC-48 |
| --- | --- |
| **Nom** | Gérer les modèles d'impression et les champs spécifiques d'un fournisseur |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | Système (contrôle du fichier, aperçu, journal) |
| **Priorité** | HAUTE |
| **Fréquence** | À l'arrivée d'un nouveau fournisseur ou quand un fournisseur change sa présentation |
| **Préconditions** | Rôle administrateur. Le fournisseur existe (UC-31). |
| **Postconditions (succès)** | Les factures du fournisseur s'impriment avec le nouveau modèle et proposent ses champs spécifiques, sans aucune modification du code. |
| **Postconditions (échec)** | Le modèle actif et les champs restent inchangés. |

#### Scénario nominal

1. L'administrateur ouvre la fiche du fournisseur, onglet « Modèles d'impression » ; le système liste les modèles par type (proforma, commerciale) avec leur version, leur statut, leur date et leur auteur, et indique le modèle par défaut utilisé à défaut.
2. Il télécharge un point de départ (le modèle actif, celui d'un autre fournisseur ou le modèle par défaut) et la page « Balises disponibles ».
3. Il adapte la mise en page dans Word (logo, en-tête, cadre client, tableau, mentions) en plaçant les balises, puis téléverse le fichier.
4. Le système contrôle le fichier, crée une nouvelle version inactive et affiche un aperçu PDF rempli avec une facture réelle du fournisseur ou, à défaut, des données d'exemple.
5. L'administrateur active la version ; la précédente est désactivée et conservée ; l'action est journalisée.
6. Dans l'onglet « Champs spécifiques », il ajoute si besoin un champ : libellé, clé de balise, type (texte, nombre, date ou liste de valeurs), niveau facture ou ligne, obligatoire ou non. Le champ apparaît aussitôt dans la saisie des factures de ce fournisseur.

#### Scénarios alternatifs

- **A1** Revenir en arrière : l'administrateur réactive une version précédente.
- **A2** Nouveau fournisseur sans modèle : ses factures s'impriment avec le modèle par défaut jusqu'à l'activation de son propre modèle.
- **A3** Modèles généraux : depuis les paramètres (UC-45), l'administrateur gère de la même façon les modèles par défaut, et ceux de la cotation, de la facture TDM et du bulletin de paie.

#### Scénarios d'exception

- **E1** Fichier autre qu'un Word (.docx) ou de plus de 5 Mo : refus.
- **E2** Balise inconnue ou boucle mal fermée : l'aperçu échoue, le système indique la balise en cause ; la version reste inactive.
- **E3** Clé de champ déjà utilisée pour ce fournisseur, ou contenant autre chose que des minuscules, chiffres et \_ : refus.

#### Règles de gestion

- **RG-119** Une proforma ou une facture commerciale s'imprime avec le modèle actif de son fournisseur pour ce type, sinon avec le modèle par défaut du type. Un modèle est un fichier Word à balises téléversé par l'administrateur : ajouter un fournisseur ou changer sa présentation ne demande aucun développement.
- **RG-120** Les modèles sont versionnés : chaque téléversement crée une version inactive, que l'administrateur prévisualise puis active ; un seul modèle est actif par type et par fournisseur ; les anciennes versions sont conservées. Les calculs restent dans l'outil : un modèle affiche les valeurs, il ne les calcule pas.
- **RG-121** Un fournisseur peut avoir des champs spécifiques, au niveau de la facture ou de la ligne. Leurs valeurs sont enregistrées avec la facture et s'impriment par la balise {{ extra.\<clé> }}. Désactiver un champ le retire de la saisie sans effacer les valeurs déjà enregistrées.

## 9. Groupe RH — Utilisateurs, droits, paie

Chaque employé a une fiche qui sert à la fois de compte utilisateur et de dossier de paie. Les bulletins sont calculés chaque mois et imprimés sur le modèle actuel, sous la convention collective nationale des transporteurs maritimes, transitaires et auxiliaires de transport.

### UC-34 — Créer un utilisateur et régler ses droits

| **Identifiant** | UC-34 |
| --- | --- |
| **Nom** | Créer un utilisateur et régler ses droits |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | Système (mot de passe provisoire) |
| **Priorité** | CRITIQUE — socle et module RH |
| **Fréquence** | À chaque embauche |
| **Préconditions** | L'acteur est administrateur (ou a les droits sur Utilisateurs). |
| **Postconditions (succès)** | La fiche employé et le compte existent ; l'employé peut se connecter avec son mot de passe provisoire. |
| **Postconditions (échec)** | Rien n'est créé. |

#### Scénario nominal

1. L'administrateur ouvre « Utilisateurs » et clique sur « Nouvel utilisateur ».
2. Le système propose le matricule suivant.
3. L'administrateur saisit civilité, nom et prénoms, emploi, département, date d'embauche, n° de sécurité sociale, salaire de base mensuel, e-mail et téléphone.
4. Il choisit l'identifiant de connexion et le rôle (Utilisateur ou Administrateur).
5. Pour un Utilisateur, le système précoche les droits par défaut ; l'administrateur les ajuste module par module (Consulter, Créer, Modifier, Supprimer).
6. Il clique sur « Créer l'utilisateur » ; le système crée la fiche et le compte, génère un mot de passe provisoire et l'affiche une seule fois.

#### Scénarios alternatifs

- **A1** Employé sans accès à l'outil : l'administrateur décoche « Créer un compte » ; seule la fiche de paie est créée.
- **A2** Modifier les droits plus tard depuis la fiche (UC-35) : effet à la prochaine action de l'utilisateur.

#### Scénarios d'exception

- **E1** Identifiant déjà pris : refus.
- **E2** Retirer le rôle Administrateur au dernier administrateur actif : refus.

#### Règles de gestion

- **RG-77** Le matricule est un entier unique attribué dans l'ordre d'embauche ; l'identifiant de connexion est unique.
- **RG-78** Deux rôles existent : Administrateur, qui a tous les droits, et Utilisateur, dont les droits sont réglés par module avec quatre actions ; Créer, Modifier et Supprimer impliquent Consulter.
- **RG-79** Il reste toujours au moins un administrateur actif.
- **RG-80** Droits par défaut d'un Utilisateur : Consulter, Créer et Modifier sur Facturation, Facture & Cotation, Conteneurs, Registre H.A.D et Référentiel ; Consulter et Créer sur Archivage et Analyse SGS ; aucun droit sur Salaires et Utilisateurs ; jamais Supprimer.

### UC-35 — Consulter, modifier ou désactiver une fiche employé

| **Identifiant** | UC-35 |
| --- | --- |
| **Nom** | Consulter, modifier ou désactiver une fiche employé |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | Gestionnaire RH |
| **Priorité** | HAUTE |
| **Fréquence** | Mensuelle |
| **Préconditions** | Droit « Consulter » sur Utilisateurs (RH). |
| **Postconditions (succès)** | La fiche est affichée ou mise à jour. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'acteur ouvre la fiche depuis la liste des utilisateurs (matricule, nom, rôle, statut, salaire de base).
2. Le système affiche l'identité, le rôle, le statut, l'emploi, le département, l'ancienneté, le n° de sécurité sociale masqué, le salaire, la convention, l'horaire mensuel et la grille des droits.
3. L'acteur peut imprimer la fiche, la modifier, ouvrir ses bulletins (UC-37) ou la désactiver.

#### Scénarios alternatifs

- **A1** Désactiver : le compte ne peut plus se connecter (RG-04) ; la fiche et les bulletins restent consultables.
- **A2** Réinitialiser le mot de passe : même traitement que UC-02, pas 5 et 6.
- **A3** Consulter sa propre fiche : chaque employé ouvre « Mon espace » et voit sa fiche, sans droit RH (RG-114).

#### Règles de gestion

- **RG-81** L'ancienneté est calculée à partir de la date d'embauche, en années et mois (ex. « 3 an(s) et 5 mois »), à la date du jour ou à la fin de la période d'un bulletin.
- **RG-82** Le n° de sécurité sociale est chiffré en base et masqué à l'écran sauf ses premiers chiffres (ex. 356 10 •••• •••) ; il apparaît en entier sur le bulletin imprimé.
- **RG-113** Les modules RH (Utilisateurs, Salaires) se règlent comme les autres : l'administrateur peut accorder à un utilisateur Consulter, Créer, Modifier ou Supprimer.
- **RG-114** Chaque employé consulte sa propre fiche depuis « Mon espace », sans droit RH ; il ne voit pas celle des autres.

### UC-36 — Établir un bulletin de paie

| **Identifiant** | UC-36 |
| --- | --- |
| **Nom** | Établir un bulletin de paie |
| **Acteur principal** | Gestionnaire RH |
| **Acteurs secondaires** | Administrateur (validation) ; Système (cotisations) |
| **Priorité** | HAUTE — module Salaires |
| **Fréquence** | Un par employé et par mois |
| **Préconditions** | Droit « Créer » sur Salaires. Les taux de la période sont paramétrés (UC-38). |
| **Postconditions (succès)** | Le bulletin est enregistré en brouillon, puis validé. |
| **Postconditions (échec)** | Aucun bulletin. |

#### Scénario nominal

1. L'acteur ouvre « Salaires » et clique sur « Nouveau bulletin ».
2. Il choisit l'employé, la période (du, au), la date et le mode de paiement (virement, espèces, chèque).
3. Le système reprend le salaire de base et l'horaire, et calcule chaque cotisation avec les taux en vigueur.
4. Le système affiche le total brut, les charges salariales, les charges patronales et le net à payer.
5. L'acteur ajoute un commentaire si besoin et clique sur « Créer et voir le bulletin ».
6. Le système affiche le bulletin sur le modèle actuel ; l'acteur le valide.

#### Scénarios d'exception

- **E1** Un bulletin validé existe déjà pour cet employé et cette période : refus ; le système propose un bulletin rectificatif.
- **E2** Aucun taux en vigueur pour une cotisation à cette date : refus avec le nom de la cotisation.

#### Règles de gestion

- **RG-83** Chaque cotisation = base × taux, part salariale et part patronale séparées : crédit foncier (1 % / 1,5 %), Fonds national de l'emploi (0 / 1 %), pension vieillesse invalidité (4,2 % / 4,2 %), allocations familiales (0 / 7 %), risque professionnel (0 / 2,5 %) ; IRPP selon RG-116 ; CAC = 10 % de l'IRPP ; redevance audiovisuelle et taxe de développement local selon RG-117.
- **RG-84** Net à payer = total brut − charges salariales. Exemple de mars 2026 : brut 300 000, charges salariales 37 980, charges patronales 48 600, net 262 020.
- **RG-85** Un bulletin validé n'est plus modifiable ; une erreur se corrige par un bulletin rectificatif qui remplace l'original. Un seul bulletin validé par employé et par période.
- **RG-86** Les montants de paie sont en FCFA, arrondis au franc ; les taux sont lus à la date de fin de période.
- **RG-116** IRPP mensuel = \[(brut × 70 % − pension vieillesse salariale) × 12 − 500 000\] au barème annuel, divisé par 12 : 10 % jusqu'à 2 000 000, 15 % de 2 000 001 à 3 000 000, 25 % de 3 000 001 à 5 000 000, 35 % au-delà. Exemples des bulletins de mars 2026 : brut 300 000 → IRPP 15 573 ; brut 150 000 → IRPP 5 703.
- **RG-117** La redevance audiovisuelle et la taxe de développement local sont des montants mensuels fixes selon la tranche du brut (tableau ci-dessous). Les tranches sont datées et modifiables par l'administrateur (UC-38), comme les taux.

Barèmes mensuels de la redevance audiovisuelle (RAV) et de la taxe de développement local (TDL), en FCFA. Les tranches à 150 000 et 300 000 sont confirmées par les bulletins de mars 2026 ; les autres viennent du Code général des impôts et sont à faire vérifier par le comptable.

| Brut mensuel (RAV) | RAV |
| --- | --- |
| jusqu'à 50 000 | 0 |
| 50 001 à 100 000 | 750 |
| 100 001 à 200 000 | 1 950 |
| 200 001 à 300 000 | 3 250 |
| 300 001 à 400 000 | 4 550 |
| 400 001 à 500 000 | 5 850 |
| 500 001 à 600 000 | 7 150 |
| 600 001 à 700 000 | 8 450 |
| 700 001 à 800 000 | 9 750 |
| 800 001 à 900 000 | 11 050 |
| 900 001 à 1 000 000 | 12 350 |
| plus de 1 000 000 | 13 000 |

| Brut mensuel (TDL) | TDL |
| --- | --- |
| jusqu'à 62 000 | 0 |
| 62 001 à 75 000 | 250 |
| 75 001 à 100 000 | 500 |
| 100 001 à 125 000 | 750 |
| 125 001 à 150 000 | 1 000 |
| 150 001 à 200 000 | 1 250 |
| 200 001 à 250 000 | 1 500 |
| 250 001 à 300 000 | 2 000 |
| 300 001 à 500 000 | 2 250 |
| plus de 500 000 | 2 500 |

### UC-37 — Consulter les salaires du mois et imprimer les bulletins

| **Identifiant** | UC-37 |
| --- | --- |
| **Nom** | Consulter les salaires du mois et imprimer les bulletins |
| **Acteur principal** | Gestionnaire RH |
| **Acteurs secondaires** | Administrateur |
| **Priorité** | HAUTE |
| **Fréquence** | Mensuelle |
| **Préconditions** | Droit « Consulter » sur Salaires. |
| **Postconditions (succès)** | Les bulletins sont affichés, imprimés ou exportés. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'acteur ouvre « Salaires » ; le système affiche les bulletins du mois choisi : matricule, employé, brut, charges salariales, charges patronales, net, puis le total du mois.
2. L'acteur ouvre un bulletin, l'imprime ou l'exporte en PDF.
3. L'acteur clique sur « Imprimer tous les bulletins du mois » ; le système génère un seul PDF.

#### Scénarios alternatifs

- **A1** Onglet « Historique » : bulletins de chaque employé mois par mois, avec le cumul de l'année (brut, charges, net).

#### Règles de gestion

- **RG-87** Le total du mois et les cumuls annuels sont la somme des bulletins validés ; un brouillon n'y entre pas.

### UC-38 — Paramétrer les taux de cotisation

| **Identifiant** | UC-38 |
| --- | --- |
| **Nom** | Paramétrer les taux de cotisation |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | — |
| **Priorité** | MOYENNE |
| **Fréquence** | Quand la loi change |
| **Préconditions** | L'acteur est administrateur. |
| **Postconditions (succès)** | Le nouveau taux s'applique à partir de sa date d'effet. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'administrateur ouvre « Paramètres de paie » ; le système liste les cotisations avec leurs taux en vigueur.
2. Il choisit une cotisation et saisit le nouveau taux salarial, le nouveau taux patronal ou le montant fixe, ou les tranches d'un barème (IRPP, RAV, TDL), et la date d'effet.
3. Le système clôt l'ancien taux à la veille de cette date et enregistre le nouveau.

#### Règles de gestion

- **RG-88** Les taux sont datés : un changement prend effet à une date et ne modifie jamais un bulletin déjà validé ; deux taux d'une même cotisation ne se chevauchent pas.

## 10. Groupe Analyse SGS — D.I, RVC et comparaison

Le module lit un PDF de la SGS, reconnaît son type, extrait chaque article et regroupe les valeurs FOB par position tarifaire. Des contrôles signalent toute anomalie, sans jamais la masquer. La D.I et le RVC d'un même dossier sont reliés pour être comparés.

| **Point** | **D.I** | **RVC** |
| --- | --- | --- |
| Titre reconnu | DÉCLARATION D'IMPORTATION | RAPPORT SUR LA VALEUR ET LE CLASSEMENT TARIFAIRE |
| En-tête | D.I N°, date, date d'expiration, GU N° | N° D.I, n° de rapport, importateur et code, exportateur, commissionnaire, facture, devise, incoterm, expédition, conteneur, emballage, poids brut et net, opinion d'évaluation |
| Colonnes d'un article | Description, position, quantité, unité, FOB | N° de ligne, position, désignation, origine, quantité, unité, méthode d'évaluation, FOB |
| Format du code HS | 11 chiffres | 0000.00.00.000 |
| Référence d'une ligne | Page et rang dans la page | N° de ligne |
| Particularité de lecture | Description sur 1 à 5 lignes, code HS pas toujours aligné sur la première | Filigrane « COPY » à retirer du texte |

### UC-39 — Déposer un document SGS (D.I ou RVC)

| **Identifiant** | UC-39 |
| --- | --- |
| **Nom** | Déposer un document SGS (D.I ou RVC) |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (tâche de fond d'analyse, notification) |
| **Priorité** | CRITIQUE — module Analyse SGS |
| **Fréquence** | Plusieurs par semaine |
| **Préconditions** | Droit « Créer » sur Analyse SGS. |
| **Postconditions (succès)** | Le document est conservé et son analyse est lancée, puis terminée. |
| **Postconditions (échec)** | Le document est refusé, ou l'analyse est marquée « en échec » avec le motif. |

#### Scénario nominal

1. L'agent ouvre « Analyse D.I SGS » et dépose le PDF (ou clique sur « Choisir un fichier »).
2. Le système lit la première page, reconnaît le type et affiche le badge « D.I » ou « RVC détecté ».
3. Le système lit l'en-tête (n° de D.I, GU, dates, importateur) et rattache le document au client et au dossier s'il les reconnaît.
4. Le système lance l'analyse en tâche de fond et affiche l'avancement (« Extraction des lignes · page 87 sur 198 »).
5. L'agent peut quitter l'écran ; à la fin, le système le notifie (UC-06) et l'analyse apparaît dans « Analyses récentes ».

#### Scénarios alternatifs

- **A1** Fichier déjà déposé (même empreinte) : le système propose d'ouvrir l'analyse existante ou de la relancer (UC-44).
- **A2** Annuler pendant l'analyse : la tâche s'arrête ; le document reste conservé sans résultat.

#### Scénarios d'exception

- **E1** Le PDF n'est ni une D.I ni un RVC : refus avec « Type de document non reconnu ».
- **E2** Page sans texte (scannée) : l'analyse continue, la page est signalée en anomalie (RG-94).
- **E3** Erreur de lecture : l'analyse passe « en échec » avec la page et le motif.

#### Règles de gestion

- **RG-89** Le type est déterminé par le titre de la page : « DÉCLARATION D'IMPORTATION » (D.I) ou « RAPPORT SUR LA VALEUR ET LE CLASSEMENT TARIFAIRE » (RVC).
- **RG-90** Seuls les PDF numériques sont acceptés, 50 Mo au plus, sans limite de pages ; le PDF est conservé tel quel, avec son empreinte SHA-256.
- **RG-91** L'analyse tourne en tâche de fond ; l'avancement est mis à jour page par page.

### UC-40 — Consulter le résultat d'une analyse

| **Identifiant** | UC-40 |
| --- | --- |
| **Nom** | Consulter le résultat d'une analyse |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | — |
| **Priorité** | CRITIQUE |
| **Fréquence** | À chaque document |
| **Préconditions** | Droit « Consulter » sur Analyse SGS. L'analyse est terminée. |
| **Postconditions (succès)** | L'agent connaît la répartition des valeurs FOB par position. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Le système affiche l'en-tête (type, n° de D.I, GU, dates, fichier, date d'analyse) et le résumé : pages lues, lignes, positions, quantité totale, FOB total.
2. Le système affiche un bandeau s'il reste des anomalies (UC-41).
3. Onglet « Récap par position » : pour chaque code HS, le nombre d'apparitions, les n° de ligne (RVC) ou les pages (D.I) où il apparaît, la quantité, le FOB total et sa part.
4. L'agent clique sur une position ; le système déplie la liste de ses lignes, chacune avec son n° et son FOB.
5. Onglet « Détail » : chaque article avec sa page, son n° de ligne (RVC), sa description, son code HS, son origine (RVC), sa quantité, son unité, son FOB et son contrôle.

#### Scénarios alternatifs

- **A1** Filtrer sur une page, une position ou les lignes à vérifier ; chercher un code HS ou un mot de la description.
- **A2** RVC : onglet « Par origine », avec apparitions, FOB et part par pays.

#### Règles de gestion

- **RG-92** Quantités et FOB sont calculés en décimal exact ; le récap est trié par FOB total décroissant.
- **RG-93** Le code HS est ramené à 11 chiffres sans points (6402.99.00.000 → 64029900000) ; le code tel que lu est conservé.

### UC-41 — Traiter les anomalies d'une analyse

| **Identifiant** | UC-41 |
| --- | --- |
| **Nom** | Traiter les anomalies d'une analyse |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (contrôles) |
| **Priorité** | CRITIQUE |
| **Fréquence** | À chaque analyse avec anomalie |
| **Préconditions** | L'analyse est terminée. |
| **Postconditions (succès)** | Chaque anomalie est vérifiée et commentée. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent ouvre l'onglet « Contrôles » ; le système affiche chaque contrôle en vert (OK), orange (anomalie) ou gris (non applicable), avec son explication.
2. Pour une anomalie, l'agent clique sur « Voir la ligne » ; le système ouvre le détail filtré sur cette ligne.
3. L'agent compare avec le PDF et marque l'anomalie « vérifiée » avec un commentaire (ex. « FOB absent dans le PDF d'origine »).

#### Règles de gestion

- **RG-94** Contrôles effectués : code HS à 11 chiffres après normalisation ; quantité et FOB présents et numériques ; D.I : lignes extraites = codes HS trouvés, page par page ; RVC : numérotation continue sans trou ni doublon ; en-tête identique sur toutes les pages ; page sans texte signalée ; somme du récap = somme du détail ; FOB total = total de l'opinion d'évaluation quand il existe. Si la D.I porte un total général, le FOB total lui est comparé ; sinon ce contrôle est marqué « non applicable », sans anomalie.
- **RG-95** Une anomalie n'est jamais masquée ni supprimée : la ligne reste dans le détail, comptée à 0 si son FOB manque, et le bandeau reste affiché tant qu'une anomalie n'est pas marquée « vérifiée ».

### UC-42 — Comparer la D.I et le RVC d'un dossier

| **Identifiant** | UC-42 |
| --- | --- |
| **Nom** | Comparer la D.I et le RVC d'un dossier |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système |
| **Priorité** | HAUTE |
| **Fréquence** | Une fois par dossier |
| **Préconditions** | Une D.I et un RVC du même n° de D.I ont été analysés. |
| **Postconditions (succès)** | Les écarts et reclassements sont connus. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. Depuis le résultat du RVC (ou de la D.I), l'agent clique sur « Comparer avec la D.I ».
2. Le système affiche le nombre de positions identiques, d'écarts de FOB, de reclassements et de positions absentes d'un document.
3. Le système liste chaque position avec ses apparitions et son FOB côté D.I et côté RVC, et le résultat.
4. L'agent exporte la comparaison avec l'analyse (UC-43).

#### Scénarios d'exception

- **E1** L'autre document n'est pas encore analysé : le bouton propose de le déposer (UC-39).

#### Règles de gestion

- **RG-96** D.I et RVC sont reliés par le n° de D.I (ex. SGS-31555-12) ; la comparaison utilise la dernière analyse terminée de chacun. Il y a reclassement quand des articles déclarés sous une position dans la D.I figurent sous une autre dans le RVC.

### UC-43 — Exporter une analyse en Excel

| **Identifiant** | UC-43 |
| --- | --- |
| **Nom** | Exporter une analyse en Excel |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système (fichier) |
| **Priorité** | CRITIQUE |
| **Fréquence** | À chaque analyse |
| **Préconditions** | L'analyse est terminée. |
| **Postconditions (succès)** | Le classeur est téléchargé ; l'export est journalisé. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'agent clique sur « Exporter Excel » (ou sur « Excel » dans les analyses récentes).
2. Le système génère le classeur : Détail, Récap par position, Par origine (RVC), Comparaison (si disponible), Contrôles.
3. Le fichier est téléchargé, nommé d'après le type et le n° de D.I (ex. RVC\_SGS-31555-12.xlsx).

#### Règles de gestion

- **RG-97** Dans l'Excel, quantités et FOB sont de vrais nombres, chaque onglet a une ligne de total, et l'onglet Contrôles liste toutes les anomalies avec leur commentaire.

### UC-44 — Relancer une analyse

| **Identifiant** | UC-44 |
| --- | --- |
| **Nom** | Relancer une analyse |
| **Acteur principal** | Agent de transit |
| **Acteurs secondaires** | Système |
| **Priorité** | MOYENNE |
| **Fréquence** | Rare |
| **Préconditions** | Le document est conservé. |
| **Postconditions (succès)** | Une nouvelle version du résultat existe. |
| **Postconditions (échec)** | La version précédente reste affichée. |

#### Scénario nominal

1. Sur le résultat, l'agent clique sur « Relancer l'analyse » (par exemple après une amélioration du lecteur).
2. Le système relance la tâche sur le PDF conservé et crée une nouvelle version du résultat.
3. À la fin, le système affiche la nouvelle version et indique les différences de totaux avec la précédente.

#### Règles de gestion

- **RG-98** Chaque exécution est une version numérotée, avec la version du lecteur utilisé ; les versions précédentes sont conservées et consultables.

## 11. Groupe Administration — Paramètres et journal

### UC-45 — Gérer les paramètres de l'entreprise

| **Identifiant** | UC-45 |
| --- | --- |
| **Nom** | Gérer les paramètres de l'entreprise |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | — |
| **Priorité** | HAUTE |
| **Fréquence** | Rare |
| **Préconditions** | L'acteur est administrateur. |
| **Postconditions (succès)** | Les nouveaux paramètres s'appliquent aux documents établis ensuite. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'administrateur ouvre « Paramètres ».
2. Il met à jour les mentions de l'entreprise : raison sociale, RCCM, NIU, n° de sécurité sociale employeur, boîte postale, téléphone, e-mail.
3. Il met à jour le signataire des cotations et factures, le tarif CDA de la commission transit (629), les débours fixes et les frais de dossier de la cotation (RG-111), le montant H.A.D habituel (274 111), les échéances d'alerte d'arrivée des conteneurs (7, 3 et 1 jours, RG-106) et le délai d'alerte des conteneurs au port (5 jours).
4. Il enregistre ; le système journalise les valeurs avant et après.

#### Règles de gestion

- **RG-99** Les paramètres de l'entreprise forment une seule fiche ; un changement s'applique aux documents établis après lui, jamais aux documents déjà validés.

### UC-46 — Consulter le journal des actions

| **Identifiant** | UC-46 |
| --- | --- |
| **Nom** | Consulter le journal des actions |
| **Acteur principal** | Administrateur |
| **Acteurs secondaires** | — |
| **Priorité** | MOYENNE |
| **Fréquence** | En cas de doute ou de contrôle |
| **Préconditions** | L'acteur est administrateur. |
| **Postconditions (succès)** | L'administrateur sait qui a fait quoi et quand. |
| **Postconditions (échec)** | — |

#### Scénario nominal

1. L'administrateur ouvre « Journal » ; le système liste les actions, les plus récentes d'abord : date, utilisateur, action, objet.
2. Il filtre par utilisateur, par module, par type d'action ou par période.
3. Il ouvre une entrée ; le système affiche les valeurs avant et après.
4. Il exporte la sélection en Excel.

#### Règles de gestion

- **RG-100** Le journal est en ajout seul : aucune entrée ne peut être modifiée ni supprimée depuis l'outil ; il est conservé 5 ans. Sont journalisés : connexions, créations, modifications, annulations, exports, téléchargements d'archives et affichages de mots de passe clients.

## 12. Exports, modèles de documents et exigences non fonctionnelles

### 12.1 Documents produits

| **Document** | **Formats** | **Modèle** | **UC** |
| --- | --- | --- | --- |
| Proforma, facture commerciale | PDF, Word, image, impression | Modèle Word actif du fournisseur, sinon modèle par défaut ; téléversé par l'administrateur, sans code (UC-48) | UC-09 |
| Cotation, facture TDM | PDF, Word, impression | Document Word actuel de TDM | UC-28 |
| Bulletin de paie | PDF, impression | Bulletin actuel | UC-37 |
| Registre H.A.D | Excel | Une feuille par mois et un récapitulatif | UC-24 |
| Listes (conteneurs, clients) | PDF, Word, Excel | Tableau simple aux couleurs de TDM | UC-14, UC-29 |
| Analyse SGS | Excel | Détail, Récap, Par origine, Comparaison, Contrôles | UC-43 |
| Fiche client, fiche employé | PDF, impression | Fiche aux couleurs de TDM | UC-30, UC-35 |
| Journal | Excel | Tableau | UC-46 |
| Récapitulatif mensuel des dossiers (H.A.D) | Word, PDF, impression | Document Word actuel de TDM | UC-47 |

Les documents en anglais suivent le format de nombre anglais (14 458.40 €) ; l'interface et les documents en français suivent le format français (14 458,40 € ; dates jj/mm/aaaa). Fuseau horaire : Africa/Douala.

### 12.2 Exigences non fonctionnelles

| **Exigence** | **Cible** |
| --- | --- |
| Utilisateurs simultanés | Jusqu'à 15 |
| Ouverture d'un écran | Moins de 2 secondes sur le réseau du bureau |
| Analyse SGS | 200 pages en moins de 2 minutes, en tâche de fond |
| Disponibilité | Heures de bureau, du lundi au samedi |
| Sauvegardes | Base et fichiers chaque nuit, 30 jours gardés, une copie hors du bureau ; restauration testée chaque trimestre |
| Sécurité | HTTPS ; mots de passe en Argon2 ; secrets clients et n° de sécurité sociale chiffrés ; clé de chiffrement hors de la base ; droits vérifiés côté serveur à chaque requête |
| Navigateurs | Chrome et Edge récents, écran de 1 280 px de large et plus |
| Langue | Interface en français ; factures fournisseur en anglais ou en français |
| Pile technique | Next.js (interface), FastAPI (API), PostgreSQL (données), Alembic (migrations), tâches de fond pour l'analyse SGS, déploiement Docker Compose |
| Modularité | Un module s'ajoute sans modifier les autres : ses écrans, son routeur et ses tables sont séparés, et il ne dépend que du socle et du référentiel |

## 13. Glossaire — Règles de gestion

Récapitulatif des 124 règles citées dans les fiches. Le schéma de base de données v1.0 indique, pour chaque table, les règles qu'elle porte.

| **Réf.** | **Règle de gestion** | **UC** |
| --- | --- | --- |
| **RG-01** | Verrouillage 15 minutes après 5 échecs de connexion consécutifs. | UC-01 |
| **RG-02** | Session : 8 h d'inactivité, ou 30 jours avec « Rester connecté ». | UC-01 |
| **RG-03** | Toute tentative de connexion est journalisée (identifiant, IP, horodatage). | UC-01 |
| **RG-04** | Un compte désactivé ne se connecte plus ; ses données sont conservées. | UC-01, UC-35 |
| **RG-05** | Mot de passe provisoire : changement obligatoire avant tout accès. | UC-01, UC-03 |
| **RG-06** | Réinitialisation par un administrateur ; provisoire valable 72 h. | UC-02 |
| **RG-07** | Le message de réinitialisation ne révèle pas si l'identifiant existe. | UC-02 |
| **RG-08** | Mot de passe : 10 caractères minimum, une lettre, un chiffre, différent de l'actuel. | UC-03 |
| **RG-09** | Mots de passe des comptes en empreinte Argon2, jamais affichés. | UC-03 |
| **RG-10** | Menu et accueil limités aux modules consultables. | UC-04 |
| **RG-11** | Indicateurs de l'accueil recalculés à chaque ouverture, jamais saisis. | UC-04 |
| **RG-12** | Recherche globale dès 3 caractères, filtrée par droits, 8 résultats par type. | UC-05 |
| **RG-13** | Événements notifiés : retard, conteneur au port depuis N jours, analyse SGS, réinitialisation. | UC-06 |
| **RG-14** | Notifications dans l'outil, conservées 90 jours ; alertes d'arrivée des conteneurs aussi par e-mail et push. | UC-06 |
| **RG-15** | N° de proforma saisi tel que donné par le fournisseur ou le client, format libre. | UC-07 |
| **RG-16** | N° exigé dès le brouillon, unique par fournisseur. | UC-07 |
| **RG-17** | Ligne = poids × prix/kg, ou colis × prix/colis ; marchandises = somme ; CIF = marchandises + fret + assurance. | UC-07, UC-08 |
| **RG-18** | Une marchandise du catalogue remplit description, code SH et unité ; le prix est toujours saisi. | UC-07 |
| **RG-19** | Libellé imprimé des conteneurs : « 01 X 40' Container », « 03 x 40' Containers ». | UC-07 |
| **RG-20** | Montants dans la devise de la facture, 2 décimales, décimal exact. | UC-07 |
| **RG-21** | N° de facture commerciale saisi tel qu'imprimé par le fournisseur, unique par fournisseur ; format attendu facultatif = avertissement. | UC-08 |
| **RG-22** | Une commerciale découle d'une seule proforma en cours, même client, même fournisseur. | UC-08 |
| **RG-23** | Reste = total proforma − commerciales non annulées, en balles, kg et montant. | UC-08, UC-10 |
| **RG-24** | Enregistrement bloqué si une quantité dépasse le reste, vérifié à l'enregistrement. | UC-08 |
| **RG-25** | Un conteneur = une facture commerciale non annulée. | UC-08 |
| **RG-26** | Export identique au modèle du fournisseur. | UC-09 |
| **RG-27** | Un brouillon s'exporte avec le filigrane « BROUILLON ». | UC-09 |
| **RG-28** | Avancement = montant facturé ÷ total de la proforma. | UC-10 |
| **RG-29** | Proforma jamais clôturée d'office ; clôturée, elle n'accepte plus de facture et n'est plus proposée. | UC-11 |
| **RG-30** | Clôtures et réouvertures journalisées. | UC-11 |
| **RG-31** | Annulation logique ; facture et numéro conservés, motif journalisé. | UC-12 |
| **RG-32** | Proforma annulable seulement si ses commerciales sont annulées. | UC-12 |
| **RG-33** | N° de conteneur unique ; format hors ISO 6346 = avertissement, pas de refus. | UC-13 |
| **RG-34** | Date attendue d'origine conservée, jamais modifiée. | UC-13 |
| **RG-35** | Conteneur relié à une facture : client et proforma repris et figés. | UC-13 |
| **RG-36** | Retard = attendu et date attendue dépassée, en jours. | UC-14 |
| **RG-37** | Mois en cours : non sortis et sortis du mois ; historique : sortis avant. | UC-14 |
| **RG-38** | Date du statut en gras ; date d'origine barrée si reportée. | UC-14 |
| **RG-39** | Report possible seulement si « attendu », sans limite de nombre. | UC-15 |
| **RG-40** | Chaque report garde ancienne et nouvelle date, motif, auteur, date ; jamais supprimé. | UC-15 |
| **RG-41** | Statuts dans l'ordre ; arrivée ≤ aujourd'hui ; sortie ≥ arrivée. | UC-16 |
| **RG-42** | Retour à un statut précédent : administrateur, journalisé. | UC-16 |
| **RG-43** | Écart d'arrivée = arrivée − date d'origine, en jours. | UC-17 |
| **RG-44** | N° de BL unique parmi les dossiers archivés. | UC-18 |
| **RG-45** | Classement par la date saisie du dossier. | UC-18 |
| **RG-46** | Archives : PDF uniquement, 10 Mo maximum par fichier, nombre de fichiers illimité. | UC-18 |
| **RG-47** | Empreinte SHA-256 par fichier, pour détecter les doublons. | UC-18 |
| **RG-48** | Fichiers stockés hors base, jamais modifiés. | UC-18 |
| **RG-49** | Nom du .zip : n° de BL\_client\_date. | UC-20 |
| **RG-50** | Modifier ou retirer un fichier archivé : utilisateurs autorisés ; rien n'est effacé du stockage. | UC-20 |
| **RG-51** | Recherche d'archives sur toutes les années, sans casse ni accents. | UC-21 |
| **RG-52** | Dossier TDM numéroté « TDM 000 », séquence remise à 1 au 1er janvier. | UC-22 |
| **RG-53** | Retenue = H.A.D × 5 % au centime ; reçu = H.A.D − retenue (= « HAD » du récapitulatif). | UC-22 |
| **RG-54** | NIU copié de la fiche client, jamais saisi sur la ligne. | UC-22 |
| **RG-55** | Une ligne par dossier, rangée dans le mois de la date du dossier. | UC-22 |
| **RG-56** | Montants H.A.D en FCFA, au centime. | UC-22 |
| **RG-57** | Total du mois = somme des lignes, jamais saisi ni stocké. | UC-23 |
| **RG-58** | Export Excel : nombres réels et totaux en formules. | UC-24 |
| **RG-59** | Corrections du registre journalisées ; aucune ligne supprimée. | UC-25 |
| **RG-60** | Débours = frais listés − Avoir HAD ; prestations = frais de dossier + HAD + commission transit ; total = débours + prestations. | UC-26 |
| **RG-61** | Commission transit = 2 premiers chiffres du poids × 629 (1 seul sous 10 000 kg ; tarif CDA, paramétrable). | UC-26 |
| **RG-62** | Ligne « Com./Débours 2 % si préfinancé » vide par défaut, toujours imprimée. | UC-26 |
| **RG-63** | Cotation en FCFA sans décimale ; seul l'avoir HAD est négatif. | UC-26 |
| **RG-64** | Montant écrit en toutes lettres automatiquement. | UC-26 |
| **RG-65** | Lignes HAD reprises du registre tant que la cotation n'est pas facturée. | UC-26, UC-25 |
| **RG-66** | N° de facture TDM = n° du dossier, unique par année. | UC-27 |
| **RG-67** | Facture TDM modifiable avec le droit ; modifications journalisées, historique visible. | UC-27 |
| **RG-68** | Cotation et facture identiques au Word actuel ; signataire paramétré. | UC-28 |
| **RG-69** | NIU unique ; format inhabituel = avertissement, jamais de refus. | UC-29 |
| **RG-70** | Mots de passe clients chiffrés, masqués, absents des listes et exports. | UC-29 |
| **RG-71** | Client utilisé : désactivation seulement. | UC-29 |
| **RG-72** | Affichage d'un mot de passe client : droit Modifier, journalisé, 30 secondes. | UC-30 |
| **RG-73** | Logo fournisseur PNG ou JPG, 2 Mo maximum. | UC-31 |
| **RG-74** | Coordonnées imprimées figées à l'enregistrement de la facture. | UC-31 |
| **RG-75** | Reste à facturer d'un fournisseur = somme des restes de ses proformas en cours ; déjà facturé = ses commerciales non annulées. | UC-32 |
| **RG-76** | Libellé produit unique ; modifier un produit ne change pas les factures. | UC-33 |
| **RG-77** | Matricule et identifiant uniques. | UC-34 |
| **RG-78** | Deux rôles ; droits par module en 4 actions ; Créer/Modifier/Supprimer impliquent Consulter. | UC-34 |
| **RG-79** | Au moins un administrateur actif. | UC-34 |
| **RG-80** | Droits par défaut d'un Utilisateur (jamais Supprimer, rien en RH). | UC-34 |
| **RG-81** | Ancienneté calculée en années et mois depuis l'embauche. | UC-35 |
| **RG-82** | N° de sécurité sociale chiffré et masqué partiellement. | UC-35 |
| **RG-83** | Cotisations = base × taux, parts salariale et patronale. | UC-36 |
| **RG-84** | Net = brut − charges salariales. | UC-36 |
| **RG-85** | Bulletin validé non modifiable ; rectificatif ; un seul validé par période. | UC-36 |
| **RG-86** | Paie en FCFA arrondie ; taux lus à la fin de période. | UC-36 |
| **RG-87** | Totaux et cumuls sur les bulletins validés seulement. | UC-37 |
| **RG-88** | Taux datés, sans chevauchement, sans effet rétroactif. | UC-38 |
| **RG-89** | Type de document SGS déterminé par le titre. | UC-39 |
| **RG-90** | PDF numérique, 50 Mo maximum, pages illimitées, conservé avec son empreinte. | UC-39 |
| **RG-91** | Analyse en tâche de fond, avancement page par page. | UC-39 |
| **RG-92** | Décimal exact ; récap trié par FOB décroissant. | UC-40 |
| **RG-93** | Code HS ramené à 11 chiffres, code lu conservé. | UC-40 |
| **RG-94** | Liste des contrôles de l'analyse SGS. | UC-41 |
| **RG-95** | Anomalie jamais masquée ; bandeau tant qu'elle n'est pas vérifiée. | UC-41 |
| **RG-96** | D.I et RVC reliés par le n° de D.I ; définition du reclassement. | UC-42 |
| **RG-97** | Excel : vrais nombres, totaux, onglet Contrôles complet. | UC-43 |
| **RG-98** | Chaque analyse est une version conservée. | UC-44 |
| **RG-99** | Paramètres appliqués aux documents futurs seulement. | UC-45 |
| **RG-100** | Journal en ajout seul, conservé 5 ans. | UC-46 |
| **RG-101** | Récapitulatif mensuel : dossiers du mois hors annulés, numérotés 01, 02…, colonnes N°, CLIENT, HAD (reçu). | UC-47 |
| **RG-102** | Total du récapitulatif = somme des HAD affichés, calculé, jamais saisi. | UC-47 |
| **RG-103** | Récapitulatif identique au modèle Word actuel, nombres au format français. | UC-47 |
| **RG-104** | Facture modifiable tant qu'elle n'est pas annulée ; modifications journalisées, visibles par l'administrateur. | UC-07, UC-08 |
| **RG-105** | Conteneur : n°, taille et client obligatoires ; une autre information manquante donne un avertissement. | UC-13 |
| **RG-106** | Alertes d'arrivée des conteneurs à 7, 3 et 1 jours, par e-mail et push ; échéances paramétrables. | UC-14, UC-45 |
| **RG-107** | Modifications d'un conteneur journalisées, visibles dans son détail. | UC-15 |
| **RG-108** | Jours au port = sortie (ou aujourd'hui) − arrivée ; filtre et impression. | UC-14, UC-16 |
| **RG-109** | Date H.A.D = date du dossier, jamais la date du jour par défaut. | UC-22 |
| **RG-110** | Montant H.A.D proposé : 274 111, paramétrable. | UC-22, UC-45 |
| **RG-111** | Débours fixes et frais de dossier en base, modifiés par l'administrateur seul ; droits de douane proposés à 12 108 698. | UC-26, UC-45 |
| **RG-112** | Lieu « Douala » ; date de facture = date − 7 jours, date de cotation = date + 14 jours. | UC-26, UC-27 |
| **RG-113** | Droits RH accordables comme ceux des autres modules. | UC-34, UC-35 |
| **RG-114** | Chaque employé consulte sa propre fiche depuis « Mon espace ». | UC-35 |
| **RG-115** | Unité et code SH par ligne ; total des colis et des poids imprimé sous les lignes. | UC-07 |
| **RG-116** | IRPP = \[(brut × 70 % − pension) × 12 − 500 000\] au barème 10/15/25/35 %, ÷ 12. | UC-36 |
| **RG-117** | RAV et TDL : montant fixe selon la tranche du brut, barèmes datés et paramétrables. | UC-36, UC-38 |
| **RG-118** | Toute date se tape en chiffres seuls ; les barres s'ajoutent pendant la frappe (jj/mm/aaaa). | Tous les UC |
| **RG-119** | Impression avec le modèle actif du fournisseur, sinon le modèle par défaut ; nouveau fournisseur = aucun développement. | UC-48, UC-09 |
| **RG-120** | Modèles versionnés : aperçu puis activation, un seul actif par type et fournisseur ; le modèle affiche, ne calcule pas. | UC-48 |
| **RG-121** | Champs spécifiques par fournisseur (facture ou ligne), imprimés par {{ extra.\<clé> }}. | UC-48, UC-07, UC-08 |
| **RG-122** | Prix au kg (par défaut) ou par colis, choisi ligne par ligne. | UC-07, UC-08 |
| **RG-123** | Taille 20', 40' ou 40' HC ; n° de scellé facultatif, imprimé sur la facture. | UC-13, UC-08 |
| **RG-124** | Incoterm par facture (CIF par défaut) : fret et assurance comptés selon l'Incoterm ; colis totalisés par unité. | UC-07, UC-08 |

## 14. Perspectives (hors v1.0)

Les évolutions suivantes sont identifiées mais ne font pas partie de la version 1.0.

- Numérotation automatique des factures commerciales (UC-08, RG-21).
- Création ou liaison automatique du conteneur depuis la facture commerciale (UC-08 pas 9, UC-13 A1).
- Lien du conteneur avec sa proforma d'origine et avec un dossier TDM (UC-13 A2 et A3).
