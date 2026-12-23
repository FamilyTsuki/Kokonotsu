# TODO

Avancement : 56 / 59 (95 %)

## Mise en place

- [x] Définir l'architecture et l'organisation des dossiers (app, serveur, CLI, MCP, code partagé)
- [x] Définir le modèle de données : projets, blocs, plugins
- [x] Définir le contrat entre le cœur et les plugins
- [x] Initialiser le projet Flutter (Android, Linux, Web)
- [x] Initialiser le serveur Dart avec `shelf`
- [x] Mettre en place PostgreSQL avec Docker pour le développement
- [x] Mettre en place le lint et le formatage Dart

## Serveur

- [x] Connexion à PostgreSQL et migrations
- [x] Authentification par mot de passe
- [x] Tokens d'API pour l'IA et les scripts
- [x] API REST : projets
- [x] API REST : blocs
- [x] API REST : mise à jour de l'avancement
- [x] Webhooks entrants

## Application

- [x] Écran de connexion
- [x] Liste des projets
- [x] Renommer et supprimer un projet
- [x] Description d'un projet
- [x] Écran « À faire » : les prochaines tâches de tous les projets
- [x] Détail d'un projet avec ses blocs
- [x] Ajout et retrait de blocs sur un projet
- [x] Bloc tâches : données et avancement
- [x] Bloc tâches : affichage
- [x] Renommer et supprimer une tâche
- [x] Bloc étapes
- [x] Bloc journal
- [x] Bloc liens
- [x] Thème sombre qui suit le système

## Hors ligne et synchronisation

- [x] Base locale sur l'appareil
- [x] Synchronisation avec le serveur
- [x] Gestion des conflits

## Widget Android

- [x] Widget d'écran d'accueil avec l'avancement des projets
- [x] Mise à jour du widget après une synchronisation

## Accès externe

- [x] CLI en Dart
- [x] Serveur MCP
- [x] Préparer puis créer un projet avec ses tâches, étapes et notes via MCP
- [x] Connecteur MCP distant avec consentement OAuth et PKCE

## Notifications

- [x] ntfy
- [x] Bureau Linux
- [x] Discord
- [x] Telegram
- [x] Échéances sur les tâches : rappel la veille et le jour même

## Déploiement

- [x] Image Docker du serveur
- [x] Hébergement sur la machine maison
- [x] Exposition via un tunnel

## Notes

- [x] Stocker et synchroniser chaque note séparément, y compris hors ligne
- [x] Conserver les archives et récupérer les notes actives après suppression du projet
- [x] Utiliser la première ligne comme titre dans le journal
- [x] Ajouter, ranger, modifier, archiver et restaurer des notes
- [x] Transformer une idée en tâche et pouvoir annuler
- [x] Exposer les notes via REST, la CLI et MCP

## Apparence

- [x] Fonds peints de la clairière, de jour et de nuit
- [x] Navigation en haut sur PC, en bas sur téléphone, avec le bouton Écrire
- [x] Projets sur des cartes, avec leurs tâches faites et leur avancement
- [x] Projet ouvert sur une feuille, avec son galet et un onglet par bloc
- [x] Choisir le thème clair ou sombre depuis l'app
- [ ] Widget Android aux couleurs de la clairière

## Conflits hors ligne

- [ ] Lot 1 bis — éviter qu’un ajout de tâche écrase celui d’un autre appareil dans le même bloc
- [ ] Éviter la même perte dans les blocs étapes, liens et journal
