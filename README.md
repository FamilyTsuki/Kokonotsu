# Kokonotsu

Une application pour suivre l'avancement de mes projets, sur téléphone comme sur PC.

Le serveur, l'application (Android, Linux, Web), la CLI et le serveur MCP sont utilisables. Il reste des blocs à ajouter, comme les métriques.

## Fonctionnalités

- Suivi de l'avancement de chaque projet.
- Écran « À faire » : les prochaines tâches de tous les projets, les plus urgentes d'abord.
- Projets modulaires : chaque projet est composé des blocs dont il a besoin (tâches, étapes, journal, liens).
- Système de plugins pour ajouter de nouveaux blocs sans toucher au cœur.
- Widget Android pour voir l'état de ses projets depuis l'écran d'accueil.
- Fonctionne hors ligne, avec synchronisation au retour du réseau.
- Mise à jour de l'avancement depuis l'extérieur : API REST, serveur MCP et CLI.
- Notifications via ntfy, le bureau Linux, Discord et Telegram.

## Plateformes

- Android
- Linux
- Web

## Stack

- Application : Flutter
- Serveur : Dart avec `shelf`
- Base de données : PostgreSQL

## Organisation du dépôt

| Dossier | Contenu |
| --- | --- |
| `apps/kokonotsu/` | Application Flutter |
| `server/` | API REST, connectée à PostgreSQL |
| `tools/cli/` | Commande `koko` |
| `tools/mcp/` | Serveur MCP |
| `packages/` | Code partagé : modèles, client de l'API, synchronisation, et un paquet par bloc |
| `scripts/` | Lint et publication de l'app Android |
| `docker/` | Préparation de PostgreSQL au premier démarrage |
| `docs/` | Architecture et décisions |

Le détail est dans `docs/ARCHITECTURE.md`.

## Lancer le serveur en local

Il faut Docker et le SDK Dart (fourni avec Flutter).

1. Copier la configuration et changer les deux mots de passe (base de données et `KOKONOTSU_PASSWORD`) :

   ```sh
   cp .env.example .env
   ```

2. Démarrer PostgreSQL :

   ```sh
   docker compose up -d
   ```

3. Lancer le serveur :

   ```sh
   set -a; . ./.env; set +a
   dart run server/bin/server.dart
   ```

Le serveur écoute sur `http://localhost:8080`. Les migrations sont appliquées au démarrage.

## Lancer le serveur avec Docker

Le serveur a aussi une image Docker, compilée en natif (environ 20 Mo). Avec le même `.env`, le profil `server` démarre la base et le serveur :

```sh
docker compose --profile server up -d --build
```

Le serveur écoute sur `http://localhost:8080` (`KOKONOTSU_PORT` pour en changer). Les rappels d'échéance suivent le fuseau `KOKONOTSU_TIMEZONE`, `Europe/Paris` par défaut.

Sans le profil, `docker compose up -d` ne démarre que la base, pour lancer le serveur avec `dart run` pendant le développement.

## Lancer l'application

Avec le serveur démarré :

```sh
cd apps/kokonotsu
flutter run -d linux
```

L'adresse du serveur se tape sur l'écran de connexion, avec le mot de passe. Sans `http://` ni `https://`, l'app utilise `https://`. L'adresse proposée au départ est `http://localhost:8080`, ou celle donnée à la compilation :

```sh
flutter run -d linux --dart-define=KOKONOTSU_SERVER_URL=http://192.168.1.20:8080
```

L'adresse et le token de session sont gardés dans le trousseau du système (gnome-keyring ou KWallet sous Linux).

L'application garde une copie des projets sur l'appareil. Elle reste utilisable sans réseau : les changements sont envoyés au serveur à la prochaine synchronisation.

Après une modification des tables locales (`lib/storage/local_database.dart`), régénérer le code de `drift` :

```sh
dart run build_runner build
```

## Apparence

L'app est posée sur une forêt peinte : une clairière au soleil en thème clair, une grotte au clair de lune en thème sombre. Elle suit le thème du système jusqu'à ce qu'on touche le bouton lune ou soleil de l'en-tête. Le choix est gardé dans le trousseau, à côté de la session.

La barre de navigation (Projets, À faire, Notes, Écrire) est en haut sur un PC et en bas sur un téléphone. Écrire ouvre une nouvelle note depuis n'importe quel écran.

Un projet ouvert montre un galet moussu qui grandit avec l'avancement, puis un onglet par bloc. Un projet fini fleurit en bonsaï.

Les peintures et la planche de galets sont dans `apps/kokonotsu/assets/forest`, les polices Fraunces et Nunito et leurs licences dans `apps/kokonotsu/assets/fonts`.

## Notes et journal

Le bouton Notes de la barre de navigation ouvre les notes actives. Avec +, saisir le texte et choisir éventuellement un type et un projet. Sans projet, la note reste dans la boîte de réception. Toucher une note pour la modifier ou la ranger. Le bouton Archives donne accès aux notes archivées et permet de les restaurer.

Sur une idée rangée, « Transformer en tâche » ajoute le texte au premier bloc tâches du projet et archive l’idée. « Annuler » retire la tâche et restaure l’idée. Si le projet est supprimé, les notes actives reviennent dans la boîte de réception et les archives restent archivées.

Le journal reste l’historique du projet, alimenté aussi par les webhooks. Dans sa fenêtre de saisie, la première ligne sert de titre si le titre est vide.

## Installer l'app sur Linux

```sh
cd apps/kokonotsu
flutter build linux --release
mkdir -p ~/.local/opt/kokonotsu ~/.local/share/icons/hicolor/256x256/apps
rsync -a --delete build/linux/x64/release/bundle/ ~/.local/opt/kokonotsu/
cp linux/icons/kokonotsu.png ~/.local/share/icons/hicolor/256x256/apps/
```

Le fichier `~/.local/share/applications/kokonotsu.desktop` lance `~/.local/opt/kokonotsu/kokonotsu` avec `Icon=kokonotsu` et `StartupWMClass=com.familytsuki.kokonotsu`. Après une mise à jour du code, refaire les deux premières commandes : l'app lancée depuis le menu ne suit pas `flutter run`.

## Installer l'app sur Android sans câble

Le serveur garde la dernière version de l'app. Le téléphone l'installe et la met à jour par le réseau.

### Première installation

1. Sur le téléphone, ouvrir `https://<adresse du serveur>/app/android/kokonotsu.apk` dans le navigateur.
2. Ouvrir le fichier téléchargé. Android demande d'autoriser le navigateur à installer des applications, une seule fois.
3. Lancer Kokonotsu, taper l'adresse du serveur et le mot de passe.

### Publier une nouvelle version

1. Augmenter la version dans `apps/kokonotsu/pubspec.yaml` (par exemple `0.2.0+2`) et dans `apps/kokonotsu/lib/app_version.dart`. Un test vérifie que les deux sont pareilles, et le numéro après `+` doit augmenter à chaque fois.
2. Publier avec un token d'API :

   ```sh
   export KOKONOTSU_SERVER_URL=https://<adresse du serveur>
   export KOKONOTSU_TOKEN=koko_...
   ./scripts/publish_android.sh
   ```

Le script construit l'APK pour les téléphones récents (arm64), le signe et l'envoie au serveur. Au lancement suivant, l'app affiche un point sur ⚙ : Réglages > « Installer la version ... » télécharge la mise à jour et Android demande de confirmer. La première fois, Android demande aussi d'autoriser Kokonotsu à installer des applications.

### Clé de signature

Android n'installe une mise à jour que si elle est signée avec la même clé que la version installée. La clé est dans `~/.config/kokonotsu/` (`android-release.jks` et `android-key.properties`, avec son mot de passe), hors du dépôt. Il faut garder une copie de ce dossier en lieu sûr : sans lui, il faudra désinstaller l'app avant d'en installer une nouvelle. Pour une clé rangée ailleurs, indiquer son fichier avec `KOKONOTSU_ANDROID_KEY_PROPERTIES`.

## Widget Android

Le widget affiche l'avancement d'un projet choisi sur l'écran d'accueil.

Pour tester sur un téléphone branché en USB, avec le serveur démarré sur le PC :

```sh
adb reverse tcp:8080 tcp:8080
cd apps/kokonotsu
flutter run -d <téléphone>
```

1. Se connecter dans l'application : la liste des projets est envoyée au widget.
2. Ajouter le widget « Kokonotsu » sur l'écran d'accueil, puis choisir le projet à suivre.

Le widget se met à jour après chaque synchronisation dans l'application, et en arrière-plan toutes les 15 minutes quand le réseau est disponible. Sans réseau, il montre la dernière copie gardée sur le téléphone.

## Notifications

Le serveur envoie les notifications sur les canaux activés dans `.env`. Un canal sans variable reste désactivé.

| Canal | Variables |
| --- | --- |
| ntfy | `KOKONOTSU_NTFY_URL` (par exemple `https://ntfy.sh/mon-topic`), `KOKONOTSU_NTFY_TOKEN` si le topic est protégé |
| Discord | `KOKONOTSU_DISCORD_WEBHOOK_URL` (Paramètres du salon > Intégrations > Webhooks) |
| Telegram | `KOKONOTSU_TELEGRAM_BOT_TOKEN` (donné par @BotFather) et `KOKONOTSU_TELEGRAM_CHAT_ID` |

Le serveur garde aussi chaque notification. L'app Linux les récupère après chaque synchronisation (toutes les 5 minutes quand elle est ouverte) et les affiche sur le bureau avec `notify-send` (paquet `libnotify`). Au premier lancement, elle n'affiche pas les anciennes.

Le serveur prévient aussi des échéances : pour chaque tâche pas encore faite, un rappel la veille et un le jour même, à partir de 8 h (heure locale du serveur, à changer avec `KOKONOTSU_REMINDER_HOUR`). Chaque rappel n'est envoyé qu'une fois.

Au démarrage, le serveur affiche les canaux actifs. Pour essayer :

```sh
curl -X POST -H "Authorization: Bearer koko_..." localhost:8080/notifications -d '{"title": "Test", "message": "Ça marche"}'
```

## Utiliser l'API

Toutes les routes, sauf la connexion, les webhooks et le téléchargement de l'app, demandent un token dans l'en-tête `Authorization`.

Se connecter avec le mot de passe défini dans `KOKONOTSU_PASSWORD` :

```sh
curl -X POST localhost:8080/auth/login -d '{"password": "..."}'
```

La réponse contient un token de session. Il s'utilise ainsi :

```sh
curl -H "Authorization: Bearer koko_..." localhost:8080/projects
```

Pour un script ou une IA, mieux vaut créer un token d'API dédié, révocable à tout moment :

```sh
curl -X POST -H "Authorization: Bearer koko_..." localhost:8080/tokens -d '{"name": "claude"}'
```

Le secret n'est affiché qu'une seule fois, à la création.

Un script peut suivre l'avancement sans toucher au JSON des blocs. Par exemple, cocher la tâche 2 d'un projet :

```sh
curl -X PATCH -H "Authorization: Bearer koko_..." localhost:8080/projects/<id>/tasks/2 -d '{"done": true}'
```

Les tâches, étapes et notes ajoutées par ces routes vont dans le premier bloc du bon type, créé s'il n'existe pas. Une création répond `201` avec l'adresse de la nouvelle ressource dans l'en-tête `Location`.

### Routes

| Méthode | Chemin | Rôle |
| --- | --- | --- |
| `POST` | `/auth/login` | Se connecter |
| `POST` | `/auth/logout` | Révoquer le token utilisé |
| `GET` | `/tokens` | Lister les tokens d'API |
| `POST` | `/tokens` | Créer un token d'API |
| `DELETE` | `/tokens/<id>` | Révoquer un token d'API |
| `GET` | `/notes` | Lister les notes, archives comprises. Filtres facultatifs `project_id` et `status` (`inbox`, `filed`, `archived`) |
| `POST` | `/notes` | Ajouter une note. Seul `text` est obligatoire. Exemple `{"text":"Planter du thym","kind":"idea"}` |
| `GET` | `/notes/<id>` | Lire une note |
| `PATCH` | `/notes/<id>` | Modifier `text`, `kind`, `source`, `status` ou `project_id`. Un projet à `null` remet la note en boîte de réception |
| `DELETE` | `/notes/<id>` | Marquer la note supprimée sur tous les appareils |
| `GET` | `/projects` | Lister les projets |
| `POST` | `/projects` | Créer un projet |
| `GET` | `/projects/<id>` | Lire un projet |
| `PATCH` | `/projects/<id>` | Renommer un projet (`{"name": "..."}`) |
| `DELETE` | `/projects/<id>` | Supprimer un projet |
| `GET` | `/projects/<id>/blocks` | Lister les blocs d'un projet |
| `POST` | `/projects/<id>/blocks` | Ajouter un bloc (`{"type": "..."}`) |
| `PATCH` | `/blocks/<id>` | Modifier les données ou la position d'un bloc |
| `DELETE` | `/blocks/<id>` | Supprimer un bloc |
| `GET` | `/projects/<id>/progress` | Lire l'avancement d'un projet et de chacun de ses blocs |
| `GET` | `/projects/<id>/tasks` | Lister les tâches d'un projet |
| `POST` | `/projects/<id>/tasks` | Ajouter une tâche (`{"title": "...", "due": "AAAA-MM-JJ"}`) |
| `GET` | `/projects/<id>/tasks/<id>` | Lire une tâche |
| `PATCH` | `/projects/<id>/tasks/<id>` | Renommer une tâche, la cocher ou changer son échéance (`{"title": "...", "done": true, "due": null}`) |
| `DELETE` | `/projects/<id>/tasks/<id>` | Supprimer une tâche |
| `GET` | `/projects/<id>/milestones` | Lister les étapes d'un projet |
| `POST` | `/projects/<id>/milestones` | Ajouter une étape (`{"title": "...", "target": "AAAA-MM-JJ"}`) |
| `GET` | `/projects/<id>/milestones/<id>` | Lire une étape |
| `PATCH` | `/projects/<id>/milestones/<id>` | Valider une étape ou changer sa date cible (`{"reached": true}`) |
| `GET` | `/projects/<id>/journal` | Lire le journal, de la note la plus récente à la plus ancienne |
| `POST` | `/projects/<id>/journal` | Écrire une note (`{"title": "...", "text": "..."}`) |
| `GET` | `/projects/<id>/journal/<id>` | Lire une note |
| `GET` | `/projects/<id>/links` | Lister les liens |
| `POST` | `/projects/<id>/links` | Ajouter un lien (`{"title": "...", "url": "..."}`, `https://` est ajouté s'il manque) |
| `DELETE` | `/projects/<id>/links/<id>` | Supprimer un lien |
| `POST` | `/notifications` | Envoyer une notification (`{"message": "...", "title": "..."}`) |
| `GET` | `/notifications?after=<numéro>` | Lire les notifications envoyées après un numéro |
| `POST` | `/sync` | Envoyer ses changements et recevoir ceux des autres appareils (voir `docs/ARCHITECTURE.md`) |
| `GET` | `/webhooks` | Lister les webhooks |
| `POST` | `/webhooks` | Créer un webhook (`{"name": "...", "project_id": "...", "notify": true, "format": "plain"}`) |
| `GET` | `/webhooks/<id>` | Lire un webhook |
| `DELETE` | `/webhooks/<id>` | Supprimer un webhook |
| `GET` | `/app/android` | Dernière version de l'app Android (sans token) |
| `GET` | `/app/android/kokonotsu.apk` | Télécharger l'APK (sans token) |
| `PUT` | `/app/android?version=<nom>&build=<numéro>` | Publier un nouvel APK, plus récent que le précédent |
| `POST` | `/hooks/<id>` | Appel d'un service extérieur, avec l'en-tête `X-Webhook-Secret` ou la signature GitHub |

## Webhooks entrants

Un webhook laisse un autre service (CI, script de sauvegarde, cron...) écrire dans le journal d'un projet sans token d'API. On le crée pour un projet :

```sh
curl -X POST -H "Authorization: Bearer koko_..." localhost:8080/webhooks -d '{"name": "CI", "project_id": "<id>", "notify": true}'
```

La réponse donne l'adresse à appeler (`path`) et un secret, affiché une seule fois. Le service appelle ensuite cette adresse avec le secret dans l'en-tête `X-Webhook-Secret` :

```sh
curl -X POST -H "X-Webhook-Secret: koko_..." -H "Content-Type: application/json" localhost:8080/hooks/<id> -d '{"title": "Build réussi", "text": "main, 3 min"}'
```

Chaque appel ajoute une note au journal du projet. Sans titre, la note prend le nom du webhook. Un corps qui n'est pas du JSON devient le texte de la note. Avec `"notify": true`, chaque appel envoie aussi une notification.

### GitHub

Un webhook créé avec `"format": "github"` comprend les événements GitHub. Dans le dépôt, Settings > Webhooks > Add webhook :

- Payload URL : l'adresse publique du serveur suivie du `path` du webhook ;
- Content type : `application/json` ;
- Secret : le secret donné à la création ;
- événements : Pushes, Pull requests et Releases.

GitHub signe chaque appel avec ce secret (`X-Hub-Signature-256`), et le serveur refuse ceux dont la signature est fausse. Il écrit dans le journal :

| Événement | Note |
| --- | --- |
| Push sur une branche | Nombre de commits et branche, avec la première ligne de chaque commit |
| Pull request fusionnée | Numéro, titre et lien |
| Release publiée | Version, nom et lien |

Les autres événements, comme le ping envoyé à la création, sont acceptés sans rien écrire.

## Utiliser la CLI

La commande `koko` passe par l'API REST avec un token d'API (voir plus haut pour en créer un) :

```sh
export KOKONOTSU_TOKEN=koko_...
dart run tools/cli/bin/koko.dart projects
```

L'adresse du serveur se change avec `KOKONOTSU_SERVER_URL` (par défaut `http://localhost:8080`).

Pour avoir `koko` partout :

```sh
dart pub global activate --source path tools/cli
```

| Commande | Rôle |
| --- | --- |
| `koko projects` | Lister les projets avec leur avancement |
| `koko next [--limit <nombre>] [--all]` | Afficher les prochaines tâches de tous les projets, les plus urgentes d'abord (15 par défaut) |
| `koko show <projet>` | Afficher l'avancement, les tâches, les étapes, les liens et le journal d'un projet |
| `koko create <nom>` | Créer un projet |
| `koko rename <projet> <nouveau nom>` | Renommer un projet |
| `koko describe <projet> <texte\|->` | Écrire la description d'un projet, `-` pour l'effacer |
| `koko delete <projet>` | Supprimer un projet et ses blocs, conserver ses notes |
| `koko task add [--due <date>] <projet> <titre>` | Ajouter une tâche, avec une échéance `AAAA-MM-JJ` si besoin |
| `koko task done <projet> <id>` | Marquer une tâche comme faite |
| `koko task undo <projet> <id>` | Remettre une tâche à faire |
| `koko task due <projet> <id> <date\|aucune>` | Changer ou enlever l'échéance d'une tâche |
| `koko task rename <projet> <id> <titre>` | Renommer une tâche |
| `koko task remove <projet> <id>` | Supprimer une tâche |
| `koko milestone add [--target <date>] <projet> <titre>` | Ajouter une étape, avec une date cible si besoin |
| `koko milestone reach <projet> <id>` | Marquer une étape comme atteinte |
| `koko milestone reopen <projet> <id>` | Remettre une étape à atteindre |
| `koko milestone target <projet> <id> <date\|aucune>` | Changer ou enlever la date cible d'une étape |
| `koko journal add [--text <texte>] <projet> <titre>` | Écrire une note datée de maintenant dans le journal |
| `koko link add <projet> <adresse> <titre>` | Ajouter un lien (dépôt, doc, maquettes...) |
| `koko link remove <projet> <id>` | Supprimer un lien |
| `koko note [--project <projet>] [--kind note\|idea\|task] <texte>` | Ajouter une note, par défaut en boîte de réception |
| `koko note --list [--project <projet>] [--status inbox\|filed\|archived]` | Lister les notes et leurs identifiants |
| `koko note --file <id> --project <projet>` | Ranger une note |
| `koko notify [--title <titre>] <message>` | M'envoyer une notification |

Un projet se désigne par son id ou par son nom, sans tenir compte des majuscules.

## Brancher une IA avec MCP

Le serveur MCP donne à une IA des outils pour suivre et mettre à jour les projets : `list_projects`, `get_project`, `get_next_tasks`, `create_project`, `rename_project`, `set_project_description`, `delete_project`, `add_task`, `complete_task`, `reopen_task`, `set_task_due`, `rename_task`, `remove_task`, `add_milestone`, `reach_milestone`, `reopen_milestone`, `set_milestone_target`, `write_journal_entry`, `add_link`, `remove_link`, et `notify` pour m'envoyer un message.

Les outils `add_note` (texte `text`, options `project` et `kind`), `list_notes` (filtres `project` et `status`) et `file_note` (`id` et `project`) utilisent les notes indépendantes du journal.

Il se lance en local et parle par stdio. Le compiler une fois :

```sh
dart compile exe tools/mcp/bin/kokonotsu_mcp.dart -o ~/.local/bin/kokonotsu_mcp
```

Puis l'ajouter à Claude Code, avec un token d'API dédié :

```sh
claude mcp add kokonotsu -e KOKONOTSU_TOKEN=koko_... -- ~/.local/bin/kokonotsu_mcp
```

Comme pour la CLI, `KOKONOTSU_SERVER_URL` change l'adresse du serveur.

### Connecter Claude sur Android et le Web

Le serveur expose les mêmes outils sur `/mcp` en HTTP avec réponses JSON.
Docker Compose utilise `https://kokonotsu.tsuki-dev.fr` comme origine publique.
Pour un autre domaine, définir `KOKONOTSU_MCP_ORIGIN` dans `.env` avec une origine HTTPS sans barre finale.
Une valeur vide désactive le connecteur. Hors Compose, cette variable doit être définie pour l’activer.
Le proxy doit transmettre `/mcp`, `/oauth/*` et `/.well-known/oauth-*` au même serveur, sans mise en cache.

1. Dans les [connecteurs de Claude](https://claude.ai/settings/connectors), ajouter un connecteur Web personnalisé.
2. Saisir `https://kokonotsu.tsuki-dev.fr/mcp` ou l’adresse correspondant au domaine configuré.
3. Choisir OAuth puis « Votre propre client OAuth ». Utiliser `kokonotsu` comme identifiant et laisser le secret vide.
4. Sur le domaine Kokonotsu, vérifier les droits et entrer le mot de passe de l’application.
5. Avec le même compte sur Android, activer le connecteur et demander la liste des projets.

Le client public utilise PKCE S256 et revient exclusivement sur
`https://claude.ai/api/mcp/auth_callback`. Le serveur émet un code à usage unique
valable une minute. Les jetons MCP ne donnent aucun accès direct aux routes REST.
Le connecteur permet de lire, modifier et supprimer des projets et d’envoyer des
notifications. Activer la confirmation avant chaque écriture dans le client si nécessaire.

Un jeton d’accès dure une heure. Le renouvellement remplace les deux jetons
et conserve la limite initiale de 30 jours. La révocation par `POST /oauth/revoke`
invalide les deux jetons. Les sessions restent en mémoire sur une seule instance.
Après un redémarrage du serveur, reconnecter le compte.

Pour vérifier le déploiement sans identifiants, la première commande doit renvoyer
la ressource et la seconde un statut 401 avec un en-tête `WWW-Authenticate`
indiquant le chemin de découverte OAuth.

```sh
curl -fsS https://kokonotsu.tsuki-dev.fr/.well-known/oauth-protected-resource/mcp
curl -i https://kokonotsu.tsuki-dev.fr/mcp
```

### Créer un projet à partir d’une description

Consigne à enregistrer dans le client MCP connecté à Kokonotsu

> Quand je te décris un nouveau projet, laisse-moi finir et demande-moi les précisions indispensables. Propose un nom, des étapes et des tâches concrètes. Garde mes idées en notes et n’invente aucune échéance.
>
> Appelle `create_project_plan` avec `confirmed` à `false`. Montre-moi l’aperçu et attends mon accord explicite. Si je demande des changements, présente le nouvel aperçu. Après mon accord, renvoie le dernier plan à l’identique avec `confirmed` à `true`. Vérifie le résultat avec `get_project` et `list_notes` en utilisant l’identifiant reçu. En cas de doute, vérifie les projets existants avant de réessayer.

Exemple d’aperçu sans écriture

```json
{
  "name": "Potager du balcon",
  "milestones": [{"title": "Bacs installés", "target": "2027-03-15"}],
  "tasks": [{"title": "Mesurer le balcon", "due": "2027-03-01"}],
  "notes": [{"text": "Essayer des tomates cerises", "kind": "idea"}],
  "confirmed": false
}
```

Le nom et au moins une tâche, une étape ou une note sont nécessaires.
Les tâches et les étapes forment deux listes indépendantes. Les dates sont facultatives.
Les notes acceptent les types `note` (par défaut), `idea` et `task`.

Sans `confirmed`, l’outil renvoie un aperçu. Le client recueille l’accord de
l’utilisateur. Un appel avec `confirmed` à `true` suffit pour enregistrer le
projet et son contenu en une transaction, même sans aperçu préalable.
L’outil vérifie avant l’écriture qu’aucun projet actif ne porte déjà ce nom.

## Tests

```sh
set -a; . ./.env; set +a
dart test packages/core
dart test packages/blocks/tasks
dart test packages/blocks/milestones
dart test packages/blocks/journal
dart test packages/blocks/links
dart test packages/sync
dart test packages/client
dart test packages/actions
dart test tools/cli
dart test tools/mcp
(cd server && dart test)
(cd apps/kokonotsu && flutter test)
```

Avant de commiter, vérifier le formatage et l'analyse de tous les paquets (les règles communes sont dans `analysis_options.yaml`, à la racine) :

```sh
./scripts/lint.sh
```

Sans la variable `KOKONOTSU_TEST_DB_NAME`, les tests qui ont besoin de PostgreSQL sont ignorés.
