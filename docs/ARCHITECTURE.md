# Architecture

## Vue d'ensemble

Kokonotsu est un monorepo Dart. L'application, le serveur, la CLI et le serveur MCP partagent les mêmes modèles de données, ce qui évite de les écrire plusieurs fois.

```text
apps/
  kokonotsu/          Application Flutter (Android, Linux, Web)
server/               API REST avec shelf, connectée à PostgreSQL
tools/
  cli/                Commande koko
  mcp/                Serveur MCP
packages/
  core/               Modèles partagés et contrat des blocs
  client/             Client de l'API REST, partagé par l'app, la CLI et le MCP
  actions/            Actions sur les projets, partagées par la CLI et le MCP
  sync/               Protocole de synchronisation
  blocks/
    tasks/            Bloc tâches
    milestones/       Bloc étapes
    journal/          Bloc journal
    links/            Bloc liens
docs/                 Documentation
```

Les paquets sont reliés avec les workspaces Dart (`workspace:` dans le `pubspec.yaml` racine).

## Qui parle à qui

```text
  Application Flutter ──┐
  CLI koko ─────────────┤
  Serveur MCP ──────────┼──> API REST (server/) ──> PostgreSQL
  Webhooks entrants ────┘            │
                                     └──> Notifications (ntfy, Discord, Telegram)
```

Seul le serveur parle à la base de données. La CLI et le serveur MCP passent par l'API REST, avec un token, à travers le même client que l'application (`packages/client/`).

Les notifications bureau Linux sont affichées par l'application elle-même.

## Projets et blocs

Un projet n'a presque rien en propre : un identifiant, un nom, une date de création. Tout le reste vient des blocs qu'on lui ajoute.

Un bloc est une instance d'un type de bloc (tâches, étapes, journal...) rattachée à un projet. Ses données sont stockées en JSON, avec le numéro de version du format, pour que chaque type de bloc puisse faire évoluer ses données sans toucher au schéma de la base.

```text
project
  id, name, created_at, updated_at

block
  id, project_id, type, position, schema_version, data (JSONB), updated_at
```

Chaque bloc peut fournir un avancement entre 0 et 1. L'avancement d'un projet est calculé à partir de celui de ses blocs.

## Plugins

Un type de bloc est un paquet Dart dans `packages/blocks/`. Il implémente l'interface définie dans `packages/core/` :

- son identifiant de type (`tasks`, `journal`...)
- la lecture et l'écriture de ses données JSON
- le calcul de son avancement

Ces paquets ne contiennent que du Dart pur, sans Flutter, pour que le serveur puisse s'en servir lui aussi. Ce qu'ils ont en commun, comme les dates sans heure (`DueDate`), se trouve dans `packages/core/`, pour qu'un bloc ne dépende jamais d'un autre.

Chaque programme a son propre contrat de bloc et une seule liste de blocs. Un bloc qui n'est pas dans la liste d'un programme y est inconnu ; il n'y a rien d'autre à brancher.

| Programme | Contrat | Liste | Ce que le bloc apporte |
| --- | --- | --- | --- |
| Serveur | `ServerBlock` | `serverBlocks` (`server/lib/src/block_types/server_blocks.dart`) | Son type et ses routes |
| Application | `AppBlock` | `appBlocks` (`apps/kokonotsu/lib/blocks/app_blocks.dart`) | Son type et sa vue |
| CLI | `CliBlock` | `cliBlocks` (`tools/cli/lib/src/cli_blocks.dart`) | Son type, ses commandes et sa partie de `koko show` |
| MCP | `McpBlock` | `mcpBlocks` (`tools/mcp/lib/src/mcp_blocks.dart`) | Son type, ses outils et sa partie de `get_project` |

Dans chaque programme, ce qui appartient à un bloc est rangé dans un dossier à son nom : `server/lib/src/block_types/<nom>/`, `apps/kokonotsu/lib/blocks/<nom>/`, `tools/cli/lib/src/blocks/<nom>/` et `tools/mcp/lib/src/blocks/<nom>/`. Le registre de chaque programme est construit à partir de sa liste. Le cadre commun d'un bloc dans l'app (nom, avancement, retrait) est fourni par `BlockFrame`.

`ProjectDetails`, dans `packages/actions/`, garde les blocs du projet tels quels. Chaque type a sa fonction de lecture (`readTasks`, `readLinks`...), utilisée par la CLI et le MCP.

### Ajouter un bloc

1. Créer le paquet `packages/blocks/<nom>/` avec son `BlockType`, ses données et ses tests.
2. Serveur : créer `server/lib/src/block_types/<nom>/` avec ses routes et son `ServerBlock`, puis l'ajouter à `serverBlocks`.
3. Application : créer `apps/kokonotsu/lib/blocks/<nom>/` avec sa vue et son `AppBlock`, puis l'ajouter à `appBlocks`.
4. Actions : ajouter ce que la CLI et le MCP peuvent faire sur le bloc dans `packages/actions/`.
5. CLI et MCP : créer le dossier du bloc avec son `CliBlock` et son `McpBlock`, puis les ajouter à `cliBlocks` et `mcpBlocks`.
6. Ajouter le paquet aux dépendances des programmes qui s'en servent et au workspace.

Une étape peut être sautée : un bloc sans `CliBlock` n'a simplement pas de commande dans `koko`.

Le bloc liens ouvre les adresses sans paquet externe : `xdg-open` sur Linux, une intent Android passée par le canal `kokonotsu/links`, et `window.open` sur le web.

Les plugins sont compilés avec l'application. Android ne permet pas de charger du code Dart téléchargé après coup.

## Synchronisation hors ligne

Chaque appareil garde une copie locale des données dans SQLite. L'application lit et écrit toujours dans cette base locale, puis se synchronise avec le serveur quand le réseau est disponible.

Règle de conflit : le dernier gagne, champ par champ. Les champs sont le nom d'un projet, la position d'un bloc et les données d'un bloc (le JSON entier). Chacun garde sa date de modification (`name_updated_at`, `position_updated_at`, `data_updated_at`). Quand deux appareils modifient le même champ, la modification la plus récente est gardée. Quand ils modifient des champs différents, les deux sont gardées.

Une suppression est enregistrée comme une marque de suppression, pas comme un effacement. Elle peut ainsi se propager aux autres appareils, et elle gagne toujours : un élément supprimé le reste.

La fusion se trouve dans `packages/sync/`, en Dart pur, pour que le serveur et l'application appliquent exactement la même règle.

Le serveur donne un numéro croissant à chaque écriture d’un projet, d’un bloc ou d’une note (`change_number`, une séquence PostgreSQL commune aux trois tables). Un appareil retient le dernier numéro reçu plutôt qu'une date, ce qui évite les soucis d'horloge entre appareils.

Déroulement d'une synchronisation (`POST /sync`) :

1. L'appareil envoie ses changements depuis la dernière synchronisation, avec le dernier numéro reçu (`since`).
2. Le serveur vérifie les blocs avec leur type, puis fusionne chaque changement avec la version stockée.
3. Le serveur renvoie tout ce qui a changé après `since`, suppressions comprises, et le nouveau numéro (`change_number`).
4. L'appareil enregistre ces versions et retient le nouveau numéro.

Côté application (`apps/kokonotsu/lib/storage/` et `lib/sync/`) :

- La copie locale est une base `drift`. Chaque projet et chaque bloc y est rangé en JSON, avec une marque « en attente » tant que le serveur ne l'a pas reçu.
- Les écrans lisent seulement la copie locale. Un changement est d'abord enregistré en local, marqué en attente, puis une synchronisation part.
- Une synchronisation a lieu à l'ouverture d'un écran, après chaque changement, au retour de l'app au premier plan et toutes les 5 minutes. Sans réseau, les changements restent en attente, un bandeau le signale, et une nouvelle tentative part toutes les 30 secondes.
- Sur Android, une tâche `workmanager` synchronise aussi la copie locale toutes les 15 minutes, app fermée, puis met le widget à jour avec cette copie.
- La base est rangée dans le dossier de données de l'app (`~/.local/share/com.familytsuki.kokonotsu/` sous Linux).
- Quand le serveur renvoie un élément encore en attente sur l'appareil, les deux versions sont fusionnées avec la même règle, et l'élément reste en attente pour le prochain envoi.

### Notes

Chaque note possède un UUID v4 et sa propre ligne JSON dans SQLite et PostgreSQL. Chaque champ modifiable a son horodatage. La suppression d’une note est définitive pour la fusion. L’archivage est un changement d’état réversible. Lors de la suppression d’un projet, ses notes perdent leur rattachement. Les archives restent archivées. Le serveur applique aussi cette règle aux notes reçues après la suppression.

Les clients récents envoient `notes` et `notes_since` à `POST /sync`. Le second curseur commence à zéro après la migration SQLite pour récupérer les notes antérieures à la mise à jour. Les anciens clients continuent de recevoir uniquement les projets, les blocs et `change_number`. PostgreSQL sérialise les échanges dans une transaction pour éviter que le curseur dépasse une écriture en cours.

La création de la tâche et l’archivage de l’idée partagent une transaction locale. La lecture des éléments en attente est elle aussi transactionnelle. Le bloc tâches reste synchronisé en entier, comme les étapes, les liens et le journal. Deux ajouts hors ligne au même bloc peuvent donc encore se remplacer.

## Authentification

Il n'y a qu'un seul utilisateur.

- L'application se connecte avec un mot de passe et reçoit un token de session.
- L'IA, la CLI et le MCP utilisent des tokens d'API, créés et révoqués depuis l'application.
- Chaque webhook entrant a son propre secret, qui ne permet que d'écrire dans le journal de son projet.

## Dépendances envisagées

À valider avant de les ajouter.

| Usage | Paquet |
| --- | --- |
| Serveur HTTP | `shelf`, `shelf_router` |
| PostgreSQL | `postgres` |
| Base locale (Android, Linux, Web) | `drift` |
| Widget Android | `home_widget` |
| Mise à jour du widget en arrière-plan | `workmanager` |
| Arguments de la CLI | `args` |
| Serveur MCP | `dart_mcp` |
| Requêtes sortantes du serveur (notifications) | `http` |
| Notifications bureau | `flutter_local_notifications` |
