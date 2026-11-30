# Real Pacman — Installation et mode d’emploi

## Prérequis

- Un Mac avec Xcode et le SDK iOS 26.5 ou une version ultérieure.
- Une connexion Internet pour récupérer le projet et ses dépendances.
- Pour une installation sur iPhone : iOS 26.5 ou une version ultérieure, un compte
  Apple et un câble permettant de connecter l’iPhone au Mac.

## Récupérer le projet

Clonez le dépôt, puis ouvrez le projet dans Xcode :

```sh
git clone https://github.com/TheRealRyle/Real-PacMan.git
cd Real-PacMan
open "Real Pacman.xcodeproj"
```

Si vous disposez déjà du projet, ouvrez directement `Real Pacman.xcodeproj`.
Laissez Xcode terminer le téléchargement des dépendances, notamment MapLibre.

## Installer sur un iPhone

1. Branchez l’iPhone au Mac et déverrouillez-le.
2. Acceptez « Faire confiance à cet ordinateur » si cette demande apparaît.
3. Dans Xcode, ouvrez Window → Devices and Simulators ou Device Hub, selon votre
   version, et sélectionnez l’iPhone pour effectuer le jumelage.
4. Sur l’iPhone, activez Réglages → Confidentialité et sécurité → Mode développeur.
   Redémarrez l’appareil si nécessaire et confirmez l’activation.
5. Dans Xcode, sélectionnez le projet dans la barre latérale, puis la cible
   **Real Pacman** et l’onglet **Signing & Capabilities**.
6. Cochez **Automatically manage signing** et sélectionnez votre équipe dans
   **Team**. Pour ajouter votre compte Apple, utilisez Xcode → Settings → Accounts.
7. Sélectionnez le schéma **Real Pacman**, puis votre iPhone comme destination
   d’exécution dans la barre supérieure.
8. Appuyez sur **Cmd-R** pour compiler, installer et lancer l’application.
9. Débranchez le câble et ouvrez l’application depuis l’écran d’accueil pour
   vérifier l’installation.

Si l’iPhone affiche « Développeur non approuvé », ouvrez Réglages → Général →
VPN et gestion de l’appareil, sélectionnez votre profil de développeur et
accordez-lui votre confiance.

Avec une équipe personnelle gratuite (**Personal Team**), le profil de
provisionnement expire après sept jours. Reconnectez alors l’iPhone et relancez
l’installation avec Cmd-R.
[Informations Apple sur les équipes personnelles](https://developer.apple.com/help/account/basics/about-your-developer-account)

## Lancer dans le simulateur

1. Dans Xcode, sélectionnez le schéma **Real Pacman**.
2. Choisissez un simulateur iPhone avec iOS 26.5 ou une version ultérieure.
3. Appuyez sur **Cmd-R**.

Pour utiliser le clavier de votre Mac avec la même disposition, activez dans le
menu du simulateur **I/O → Keyboard → Use the Same Keyboard Language as macOS**.

## Configuration après l’installation

1. Ouvrez **Settings** dans l’application.
2. Vérifiez que le champ **Route server** contient :

   ```text
   https://real-pacman-api-o256.onrender.com
   ```

3. Ouvrez **Player Account** pour créer un compte ou vous connecter si vous
   souhaitez synchroniser vos résultats.
4. Ouvrez **Play**, puis **Refresh parcours** pour actualiser les parcours.
5. Pour jouer hors ligne, téléchargez la carte du parcours et attendez que son état
   indique **Downloaded · Ready offline**.
6. Lors du premier lancement d’une marche, autorisez l’accès à la localisation
   pendant l’utilisation et activez la position exacte pour collecter les pastilles.

Le serveur peut mettre environ une minute à répondre après une période
d’inactivité. Attendez son réveil, puis réessayez si nécessaire.

## Mettre à jour l’application

Récupérez les dernières modifications de votre branche, puis relancez
l’installation avec Cmd-R dans Xcode. Utilisez la même équipe de signature et le
même identifiant d’application (`coconut-factory.Real-Pacman`) pour conserver la
progression existante.


## Mode d’emploi

### Choisir un parcours et un mode

Depuis l’accueil, ouvrez **Play**, puis **Refresh parcours** pour obtenir les
cartes du serveur. Choisissez un parcours disponible, puis un mode :

| Mode | Objectif |
| --- | --- |
| Explore | Ramasser les pastilles sans limite de temps. |
| Timed | Terminer avant la fin du compte à rebours. |
| Ghosts | Éviter les fantômes avec trois vies. |
| Timed + Ghosts | Jouer avec les fantômes et une limite de temps. |

Les modes proposés dépendent du parcours. La liste affiche uniquement les cartes
publiées par le serveur et les cartes téléchargées pour jouer hors ligne.

### Marcher ou tester avec une démo

- **Walk** lance une vraie partie. Autorisez la localisation précise, puis
  déplacez-vous pour ramasser les pastilles à moins de 8 mètres.
- **Demo** lance une partie d’essai. Utilisez les flèches à l’écran pour vous
  déplacer sans marcher. Les démos ne comptent pas dans les statistiques et
  ne débloquent aucun succès.

Utilisez **Pause** pour interrompre la partie et le chronomètre. Selon le mode,
la partie se termine lorsque toutes les pastilles sont collectées, que le temps
est écoulé ou qu’il ne reste plus de vie. Une partie réelle arrêtée peut aussi
être conservée dans l’historique. Consultez les parcours avant de marcher :
le parcours du Verney est un brouillon dont l’accès et le tracé restent à vérifier
sur le terrain. Regardez votre environnement pendant vos déplacements.

### Préparer une partie hors ligne

Téléchargez le parcours avec une connexion Internet et attendez
**Downloaded · Ready offline**. Le téléchargement prépare les données du parcours
et son fond de carte. Un simple aperçu ne suffit pas. Sans téléchargement,
l’ouverture d’une carte nécessite le serveur. Le GPS reste nécessaire pour une
vraie partie hors ligne.

Pour retirer une carte, utilisez **Remove download** sur sa fiche et confirmez.
Cela retire uniquement le téléchargement de cette version. Les parties
sauvegardées, résultats et succès restent conservés. Pour un téléchargement en
cours, utilisez d’abord **Pause download**. La carte pourra être téléchargée à
nouveau depuis le serveur. Les ressources partagées avec d’autres cartes ne sont
pas supprimées par MapLibre.

### Consulter et envoyer les résultats

Ouvrez **Statistics** pour consulter les parties enregistrées et **Achievements**
pour voir les huit succès. Cette progression reste enregistrée sur l’appareil.
Pour envoyer les résultats au serveur, connectez-vous dans **Player Account** et
utilisez la synchronisation disponible dans l’application. Si un envoi échoue,
les résultats restent sauvegardés pour une prochaine tentative. Se connecter
sur un autre appareil ne restaure pas tout l’historique ni les succès.

### Ajouter une carte avec le Map Builder

Le Map Builder est un projet macOS séparé. Son README explique comment importer
une zone OpenStreetMap, modifier un JSON, placer des pastilles et exporter une carte.
Pour la publier, utilisez **Add to Game** avec un compte autorisé par le serveur.
Dans le jeu, utilisez ensuite **Refresh parcours** pour voir les nouveautés.
Une nouvelle carte compatible ne demande pas de réinstaller l’application.

## Serveur et déploiement

Le [README du serveur](Server/README.md) décrit le lancement local avec PostgreSQL,
la configuration, le déploiement Docker sur Render et les droits de publication
avec `MAP_PUBLISHER_IDS`. Le fichier `render.yaml` décrit le déploiement du projet.
Le serveur doit être disponible pour charger une carte non téléchargée et pour
échanger les comptes et les résultats.

## Compte rendu

Le [compte rendu](COMPTE_RENDU.md) présente le projet, son fonctionnement,
les choix techniques, les problèmes rencontrés et les limites actuelles.
