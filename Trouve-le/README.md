# Trouve-le

Mini-jeu iOS en Swift + SpriteKit : trouve l'emoji affiché en haut parmi les 15 du bas avant la fin du temps.

## Ce qu'il te faut

- Un **Mac** avec **Xcode** (gratuit sur le Mac App Store). Xcode ne fonctionne pas sous Windows ni sous Linux.
- Pour l'iPhone : un câble USB et un **identifiant Apple** (gratuit).

## Étape 1 — Créer le projet dans Xcode

1. Ouvre Xcode → **Create New Project…** (ou *File → New → Project…*).
2. En haut, choisis l'onglet **iOS**, puis le modèle **Game**, puis **Next**.
3. Remplis :
   - **Product Name** : `TrouveLe`
   - **Team** : laisse vide pour l'instant (on le règle à l'étape 4)
   - **Organization Identifier** : par exemple `com.tonprenom` (sans espaces ni accents)
   - **Interface/Game Technology** : **SpriteKit**
   - **Language** : **Swift**
   - Décoche les tests s'ils sont proposés.
4. **Next**, choisis un dossier, **Create**.

## Étape 2 — Mettre le code du jeu

Dans la colonne de gauche d'Xcode (le navigateur de fichiers), dans le dossier jaune `TrouveLe` :

1. **Remplace le contenu** de `GameScene.swift` par celui de `Code/GameScene.swift` (sélectionne tout avec ⌘A, colle avec ⌘V).
2. **Remplace le contenu** de `GameViewController.swift` par celui de `Code/GameViewController.swift`.
3. **Ajoute** les deux fichiers `Code/Emojis.swift` et `Code/Difficulte.swift` : glisse-les depuis le Finder dans le dossier jaune `TrouveLe`. Dans la fenêtre qui s'ouvre, coche **Copy items if needed** et vérifie que la cible `TrouveLe` est cochée.
4. (Facultatif mais conseillé) Supprime `GameScene.sks` et `Actions.sks` : clic droit → *Delete* → *Move to Trash*. Notre code ne les utilise pas.
5. Ne touche pas à `AppDelegate.swift`.

## Étape 3 — Lancer sur le simulateur

1. En haut au centre d'Xcode, clique sur le nom de l'appareil et choisis un simulateur, par exemple **iPhone 16**.
2. Appuie sur **▶** (ou ⌘R). La première fois, ça peut prendre une minute.
3. Dans le simulateur, un clic de souris = un toucher du doigt.

Si Xcode affiche des erreurs en rouge, copie le message exact et envoie-le-moi.

## Étape 4 — Lancer sur ton iPhone

1. Xcode → **Settings…** (⌘,) → onglet **Accounts** → **+** → *Apple ID* → connecte-toi.
2. Clique sur le projet (icône bleue tout en haut à gauche) → cible **TrouveLe** → onglet **Signing & Capabilities** → **Team** : choisis ton nom (*Personal Team*).
3. Branche l'iPhone en USB, déverrouille-le, accepte **Faire confiance à cet ordinateur**.
4. Sur l'iPhone : **Réglages → Confidentialité et sécurité → Mode développeur** → active-le, l'iPhone redémarre. (L'option apparaît seulement après avoir branché l'iPhone à Xcode.)
5. Dans Xcode, choisis ton iPhone en haut au centre, puis **▶**.
6. Si l'iPhone refuse d'ouvrir l'app : **Réglages → Général → VPN et gestion de l'appareil** → ton identifiant Apple → **Faire confiance**. Relance avec ▶.

⚠️ Avec un identifiant Apple gratuit, l'app **cesse de s'ouvrir après 7 jours**. Il suffit de la relancer depuis Xcode pour la réinstaller. Pour éviter ça, il faut le programme développeur payant (99 €/an).

## Les fichiers, expliqués simplement

| Fichier | Rôle |
|---|---|
| `GameViewController.swift` | L'écran de l'app. Il crée une « vue SpriteKit » (une toile où le jeu se dessine) et y place la scène du jeu. Il bloque aussi le mode portrait. |
| `GameScene.swift` | Le jeu lui-même : dessine l'emoji cible, la barre de temps, les 15 emojis ; fait tourner le chronomètre ; réagit à tes touches ; affiche « Perdu ». |
| `Emojis.swift` | La liste des 40 emojis possibles. Tu peux en changer, mais garde-en au moins 15. |
| `Difficulte.swift` | Toutes les règles de difficulté : temps par manche, manche où commencent les rotations. C'est le fichier à modifier pour régler le jeu. |

### Comment marche `GameScene.swift`

- `didMove(to:)` : appelé une fois au démarrage. Construit l'interface et lance la partie.
- `nouvelleManche()` : mélange les 40 emojis, en prend 15 (tous différents, donc la cible n'apparaît qu'une fois), choisit la cible parmi eux, les place, applique les rotations, remet le chrono à zéro.
- `positionsAleatoires()` : découpe la zone du bas en une grille invisible de 4 × 5 = 20 cases, en choisit 15 au hasard et place un emoji dans chacune, légèrement décalé. Un emoji ne sort jamais de sa case, donc **aucun chevauchement possible**.
- `update(_:)` : appelé ~60 fois par seconde. Retire le temps écoulé, rétrécit la barre (verte → orange → rouge). À 0 → perdu.
- `touchesBegan(_:with:)` : quand tu touches l'écran. Pendant une manche, on prend l'emoji le plus proche du doigt : bon → manche suivante, mauvais → perdu. Toucher dans le vide ne fait rien.
- `afficherEcranPerdu(...)` : voile sombre, « Perdu ! », nombre de manches réussies, bouton « Rejouer » (actif après 0,5 s pour éviter un relancement accidentel).

## Tableau des temps

| Manches | Temps |
|---|---|
| 1 à 3 | 3,0 s |
| 4 à 6 | 2,7 s |
| 7 à 9 | 2,4 s |
| 10 à 12 | 2,2 s |
| 13 à 15 | 2,0 s |
| 16 à 18 | 1,8 s |
| 19 à 21 | 1,6 s |
| 22 à 24 | 1,4 s |
| 25 à 27 | 1,2 s |
| 28 et + | 1,0 s |

Rotations : emojis du bas tournés dès la manche 6 ; emoji du haut tourné dès la manche 9, toujours avec un angle différent de celui du bon emoji en bas.
