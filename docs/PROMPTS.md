# Prompts pour Claude Code

À lancer depuis le dossier `TDM-APP/` (`claude` dans le terminal).

---

## 0. Prompt unique — mode autonome (tout le projet d'un coup)

Avant de lancer : premier commit fait, `docker compose up -d db` qui tourne,
`.env` rempli à partir de `.env.example`. Dans Claude Code, active l'acceptation
automatique des modifications (Maj+Tab) ; `.claude/settings.json` autorise déjà
les commandes utiles et bloque `git push`, `samples/` et le module SGS.

```
Tu es le seul développeur de TDM-APP et tu travailles en mode autonome
jusqu'à la fin de la v1.0. Je ne suis pas là pour répondre en cours de route.

PRÉPARATION
1. Lis CLAUDE.md en entier, puis docs/ROADMAP.md, docs/specification.md,
   docs/modele-donnees.md, docs/sql/tdm_schema.sql et docs/maquettes/index.html.
2. Lis docs/JOURNAL.md : s'il contient déjà des entrées, tu reprends un travail
   interrompu ; continue au premier ticket non coché, sans refaire le reste.
3. Vérifie la branche courante. Crée `develop` depuis `main` si elle n'existe pas.
   Ne travaille jamais sur `main` (CLAUDE.md §9).

BOUCLE — pour chaque lot de L0 à L9 : crée `feature/LX-<module>` depuis `develop`
(si elle n'existe pas), puis pour chaque ticket non coché du lot, dans l'ordre :
a. Relis les UC et RG cités par le ticket.
b. Écris les tests des règles de gestion, puis le code.
c. Lance ruff check, ruff format --check, pytest (et npm run lint && npm run build
   si le frontend est touché). Corrige jusqu'à ce que tout passe.
d. Coche le ticket dans docs/ROADMAP.md, ajoute 3 lignes dans docs/JOURNAL.md
   (date, branche, ticket, ce qui est fait, prochain ticket), puis fais un commit
   sur la branche du lot : « LX-NN: résumé (RG-xx) ».
e. À la fin de chaque lot, ajoute dans docs/validation/LX.md la procédure que je
   suivrai pour le tester avec de vraies données (étapes, résultats attendus,
   cas de contrôle de CLAUDE.md), fusionne la branche du lot dans `develop`
   (merge --no-ff, tests au vert), puis passe au lot suivant sans m'attendre.

CONTEXTE ET REPRISE
- Si ta conversation est résumée ou reprend après une pause, applique CLAUDE.md §10
  avant tout : relis CLAUDE.md, la fin de docs/JOURNAL.md, git status, branche courante.

RÈGLES QUAND TU ES BLOQUÉ
- Règle ambiguë : choisis l'interprétation la plus prudente et la plus proche
  de la spécification, note la question et ton hypothèse dans docs/QUESTIONS.md,
  marque-la « // HYPOTHÈSE Q-NN » dans le code, et continue.
- Tâche qui exige mes comptes ou mes accès (GitHub distant, Vercel, Supabase,
  SMTP, déploiement, données réelles) : prépare tout ce qui peut l'être (fichiers
  de config, scripts, documentation), décris ce qu'il me reste à faire dans
  docs/QUESTIONS.md sous « À FAIRE PAR ELIE », coche le ticket avec la mention
  (partiel) et continue.
- Test qui échoue malgré 3 tentatives de correction : note le problème dans
  docs/QUESTIONS.md, marque le test xfail avec la raison, et continue.
- Ne modifie jamais un cas de contrôle de CLAUDE.md pour faire passer un test.

INTERDITS (rappel)
- Lot L10 (SGS) : n'y touche pas. Ton travail s'arrête à la fin de L9.
- Jamais de git push, jamais de lecture de samples/ ni de .env, aucun secret
  dans le code, aucun fournisseur codé en dur.

FIN
Quand L0 à L9 sont cochés, écris docs/BILAN.md :
- ce qui est fait, lot par lot ;
- la liste des RG avec le test qui couvre chacune, et celles sans test ;
- les hypothèses prises (docs/QUESTIONS.md) et les tâches « À FAIRE PAR ELIE » ;
- les commandes exactes pour lancer l'application en local et la tester ;
- l'ordre conseillé pour notre recette ensemble.
Puis arrête-toi et dis-moi que c'est prêt.
```

**Limite d'utilisation atteinte** : dans l'application de bureau Claude Code, coche
« auto-continue » quand la limite est atteinte : le travail reprend tout seul à la
réinitialisation. Dans le terminal, il faut relancer toi-même.

**Si la session s'arrête quand même** (terminal fermé, ordinateur éteint) :
relance `claude` dans `TDM-APP/` et colle simplement :

```
Reprends le mode autonome : relis docs/PROMPTS.md §0 et docs/JOURNAL.md,
puis continue au premier ticket non coché.
```

---

Les prompts ci-dessous servent au **mode guidé** (un ticket à la fois, avec ta
validation), à utiliser si tu préfères garder la main sur un lot précis.

---

## 1. Première session (une seule fois)

```
Tu es le développeur de TDM-APP, l'outil interne de Transit des Montagnes.

1. Lis CLAUDE.md en entier, puis docs/ROADMAP.md.
2. Parcours docs/specification.md, docs/modele-donnees.md et docs/sql/tdm_schema.sql,
   et regarde docs/maquettes/index.html pour avoir l'ensemble en tête.
3. Fais-moi un résumé en 10 lignes maximum : ce que tu as compris du projet,
   l'architecture, et les règles que tu dois respecter (dont le lot L10 SGS verrouillé
   et l'interdiction de coder un fournisseur en dur).
4. Liste les questions ou incohérences que tu as relevées entre ces documents.

N'écris aucun code dans cette session.
```

---

## 2. Prompt de travail (à chaque session)

```
Lis CLAUDE.md et docs/ROADMAP.md.
Prends le premier ticket non coché (hors L10, verrouillé).

Avant de coder :
- cite le ticket, les UC et RG concernés (relis-les dans docs/specification.md) ;
- donne ton plan : fichiers créés ou modifiés, tests prévus ;
- attends mon « ok ».

Ensuite :
- écris d'abord les tests des règles de gestion, puis le code ;
- lance ruff check, ruff format --check et pytest (et npm run lint && npm run build
  si tu touches au frontend) jusqu'à ce que tout passe ;
- coche le ticket dans docs/ROADMAP.md ;
- résume ce que tu as fait en 5 lignes et propose le message de commit.

Ne commite pas, ne pousse pas. Si une règle est ambiguë, arrête-toi et demande.
```

Variante plus autonome, quand le lot est simple (CRUD, écrans de liste) :

```
Enchaîne les tickets non cochés du lot L2, un par un, en suivant CLAUDE.md.
Après chaque ticket : tests au vert, ticket coché, message de commit proposé.
Arrête-toi à la fin du lot ou à la première question, et fais-moi un bilan.
```

---

## 3. Fin de lot (point 🔍 Validation)

```
Le lot LX est terminé de ton côté.
1. Vérifie que tous ses tickets sont cochés et que toute la suite de tests passe.
2. Liste les RG du lot et le test qui couvre chacune ; signale celles sans test.
3. Écris dans docs/validation/LX.md la procédure que je dois suivre pour valider
   le lot avec de vraies données (étapes, résultats attendus, cas de contrôle de CLAUDE.md).
```

---

## 4. Corriger un écart trouvé pendant la validation

```
Pendant la validation de LX, j'ai constaté : <ce que tu as vu, valeurs attendues / obtenues>.
Écris d'abord un test qui reproduit l'écart, vérifie qu'il échoue, puis corrige.
Ne modifie pas les cas de contrôle de CLAUDE.md. Tests au vert, puis résumé.
```

---

## 5. Déverrouiller le lot SGS (seulement à la fin)

```
L0 à L9 sont validés. On déverrouille L10.
Relis la partie SGS de docs/specification.md (UC-39 à UC-44, RG-89 à RG-98)
et propose ton plan pour L10-01. Les PDF de test sont dans samples/ :
ne les copie pas, ne les commite pas, n'en mets aucun extrait dans les tests
(fixtures anonymisées uniquement).
```
