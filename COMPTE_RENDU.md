# Compte rendu — Real Pacman

Projet de développement mobile — M1 Informatique, 2026–2027

## Objectif

L’objectif était de créer un Pac-Man dans le monde réel, en conservant le plus
possible les principes du jeu original : ramasser des pastilles, éviter les
fantômes et terminer le parcours. Le joueur devient lui-même Pac-Man : ses
déplacements remplacent les touches, et les rues et les chemins deviennent son
labyrinthe.

Le projet répond au sujet fondé sur OpenStreetMap, avec des parcours fournis par
un serveur et des statistiques consultables. Geometry Dash a inspiré les menus :
gros boutons colorés, défilement des parcours et progression visible.

## Fonctionnement du jeu

L’application iPhone propose quatre modes, selon les possibilités de la carte :

| Mode | Principe |
| --- | --- |
| Explore | Ramasser les pastilles sans limite de temps. |
| Timed | Terminer avant la fin du compte à rebours. |
| Ghosts | Éviter les fantômes avec trois vies. |
| Timed + Ghosts | Combiner le chronomètre et les fantômes. |

Chaque mode disponible possède une démo contrôlée avec des flèches à l’écran.
Elle permet de découvrir le jeu et de vérifier les parcours sans marcher.
Les démos ne créent pas de résultats réels et ne débloquent pas de succès.

Une pastille est collectée à moins de **8 mètres**. Son identifiant unique évite
qu’elle rapporte plusieurs fois des points. Le jeu accepte les positions GPS
avec une précision de 20 mètres ou mieux et datant de moins de 10 secondes.
Il rejette les déplacements dépassant 12 m/s pour limiter les sauts de position.

Les fantômes suivent les chemins de la carte. L’algorithme **Dijkstra** calcule
le plus court chemin vers le joueur. Ils avancent à 0,9 m/s et retirent un cœur
à moins de 8 mètres. Des périodes de protection évitent les pertes de vies
immédiatement répétées.

Le chronomètre utilise `ContinuousClock` et mesure le temps réellement écoulé
entre deux mises à jour. Il ne suppose pas que chaque réveil dure exactement
200 ms. La pause arrête le décompte. Les statistiques et les huit succès sont
calculés à partir des parties enregistrées sur l’appareil. Une nouvelle
synchronisation ne débloque donc pas plusieurs fois le même succès.

## Organisation et choix techniques

Le projet comprend trois applications :

- **Le jeu iPhone**, écrit en Swift et SwiftUI. CoreLocation fournit le GPS et
  MapLibre affiche la carte. `GameStore` rassemble l’état du jeu et les actions,
  tandis que les règles, les fantômes et les sauvegardes ont leurs propres fichiers.
- **Le serveur**, écrit en Swift avec Vapor. Il fournit les cartes, gère les
  comptes et enregistre les résultats. Fluent permet d’accéder à PostgreSQL.
- **Le Map Builder**, une application macOS SwiftUI indépendante, qui crée et
  modifie les cartes sans modifier le code du jeu.

Les cartes utilisent un fichier JSON contenant les chemins, les pastilles et les
règles. Le fond de carte se charge séparément. Chaque parcours possède un
identifiant et un numéro de version. Une publication ajoute une version sans
écraser les anciennes, pour que les résultats restent liés au parcours joué.

**PostgreSQL** permet de relier les joueurs, les versions des cartes et les
résultats, et d’empêcher les doublons. La base est séparée du serveur : les
données restent disponibles après un redéploiement. SQLite sert uniquement aux
tests isolés, pas au stockage de production.

## Serveur et échanges

Le téléphone exécute la partie. Il ne contacte pas le serveur à chaque mouvement.
L’API échange des données JSON par HTTP, avec HTTPS pour le service hébergé.

| Route | Rôle |
| --- | --- |
| `GET /health` | Vérifier le service et l’accès à la base. |
| `GET /api/v1/routes` | Récupérer les dernières versions des cartes. |
| `POST /api/v1/auth/register` et `/api/v1/auth/login` | Créer un compte et se connecter. |
| `GET /api/v1/auth/me` et `POST /api/v1/auth/logout` | Vérifier le compte et fermer la session. |
| `GET /api/v1/results` et `POST /api/v1/results` | Lire les confirmations du joueur et envoyer un résultat. |
| `GET /api/v1/admin/routes/:routeID` | Vérifier les droits de publication et la dernière version. |
| `POST /api/v1/admin/routes` | Publier une carte. |

La connexion fournit un jeton, conservé dans le trousseau de l’iPhone. Les mots de
passe sont protégés avec bcrypt. La publication demande aussi que l’identifiant
du compte figure dans `MAP_PUBLISHER_IDS`, une variable d’environnement du serveur.
Cette variable contient des identifiants, pas des mots de passe.

Le serveur vérifie les résultats et recalcule les points. Chaque partie a un
identifiant unique : renvoyer le même résultat après une réponse perdue ne crée
pas une seconde partie. `GET /results` fournit des confirmations et des scores,
mais ne restaure pas tout l’historique local.

Le déploiement décrit dans `render.yaml` utilise Docker sur Render et une base
PostgreSQL séparée. Les migrations mettent la structure de la base à jour avant
le démarrage du service. La configuration et les étapes sont dans le
[README du serveur](Server/README.md).

## Hors ligne et création des cartes

Les noms des parcours peuvent être présents dans l’application, mais les données
jouables viennent du serveur. Un aperçu ne constitue pas un téléchargement.
Pour jouer hors ligne, il faut télécharger explicitement **le JSON du parcours
et le pack MapLibre**, correspondant à la même carte et à la même version.
Les résultats restent enregistrés localement en cas d’échec d’envoi, puis peuvent
être synchronisés avec le serveur.

Le Map Builder importe une zone OpenStreetMap en XML ou une carte JSON existante.
Son aperçu dessine les chemins sans charger un fond de carte réseau. Il permet
de placer les pastilles précisément ou d’en générer un nombre choisi au hasard,
avec un espacement minimal. L’export laisse choisir le fichier de destination.
Le bouton **Add to Game** publie par l’API. Le bouton **Refresh parcours** du jeu
récupère ensuite les nouvelles cartes sans mise à jour de l’application, tant
que leur format reste compatible.

## Problèmes rencontrés et solutions

| Problème | Solution |
| --- | --- |
| Créer et modifier les cartes à la main était difficile. | Développer le Map Builder avec édition visuelle, import et export JSON. |
| La publication nécessitait un contrôle d’accès. | Ajouter une connexion et réserver les envois aux comptes présents dans `MAP_PUBLISHER_IDS`. |
| Le chargement des cartes devait respecter le fonctionnement demandé. | Distinguer les données reçues du serveur et le téléchargement volontaire pour le hors ligne. |

## Bilan et limites

Le projet réunit le jeu, son serveur et un outil de création de cartes. Les tests
présents couvrent notamment les règles, la sauvegarde, les comptes, les résultats
et la compatibilité des cartes. Ce compte rendu ne remplace pas un essai sur
appareil : les parcours, la précision GPS et le hors ligne doivent aussi être
vérifiés sur le terrain. Le parcours du Verney conserve son statut de brouillon
non vérifié. Le nombre de cartes réellement disponibles dépend des publications
sur le serveur. Les contrôles des résultats ne prouvent pas une marche réelle
et ne constituent pas un système anti-triche complet.

L’hébergement de cours est temporaire et peut demander un délai de réveil.
L’historique et les succès restent locaux à l’appareil. Leur restauration complète
depuis le serveur serait une amélioration possible.

Ce cours m’a permis d’explorer les limites de l’IA et de comprendre comment
l’utiliser comme un véritable outil. Elle m’a aidé à avancer, mais il fallait
comprendre ses propositions, les tester et vérifier les résultats.
