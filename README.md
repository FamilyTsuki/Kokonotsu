# Kokonotsu

Une application pour suivre l'avancement de mes projets, sur téléphone comme sur PC.

Le projet est en tout début de développement : rien n'est encore utilisable.

## Fonctionnalités prévues

- Suivi de l'avancement de chaque projet.
- Projets modulaires : chaque projet est composé des blocs dont il a besoin (tâches, étapes, journal, liens, métriques...).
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

À venir.

## Lancer le serveur en local

Il faut Docker et le SDK Dart (fourni avec Flutter).

1. Copier la configuration et changer le mot de passe :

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

## Tests

```sh
set -a; . ./.env; set +a
dart test packages/core
(cd server && dart test)
```

Sans la variable `KOKONOTSU_TEST_DB_NAME`, les tests qui ont besoin de PostgreSQL sont ignorés.
