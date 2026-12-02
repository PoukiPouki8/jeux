// GameScene.swift
// Le cœur du jeu : affichage, chronomètre, touches, écran "Perdu".
//
// Rappel SpriteKit : le point (0, 0) est en BAS à gauche de l'écran,
// et y augmente vers le HAUT.

import SpriteKit

class GameScene: SKScene {

    // MARK: - État du jeu

    private enum Etat {
        case enJeu
        case perdu
    }

    private var etat: Etat = .enJeu
    private var manche = 1                 // numéro de la manche en cours
    private var tempsTotal: Double = 3     // temps accordé pour cette manche
    private var tempsRestant: Double = 3   // temps qu'il reste
    private var dernierInstant: TimeInterval?

    private let nombreEmojis = 15
    private var emojiCible = ""
    private var emojisDuBas: [SKLabelNode] = []

    // MARK: - Éléments affichés

    private let cibleLabel = SKLabelNode()
    private let mancheLabel = SKLabelNode()
    private let barreTemps = SKSpriteNode(color: .systemGreen, size: .zero)
    private var ecranPerdu: SKNode?
    private var boutonRejouer: SKShapeNode?
    private var rejouerAutorise = false

    // MARK: - Mise en page (calculée une fois au démarrage)

    private var zoneJeu = CGRect.zero      // rectangle où apparaissent les 15 emojis
    private let colonnes = 4               // la zone est découpée en 4 x 5 = 20 cases
    private let lignes = 5
    private var tailleEmoji: CGFloat = 40

    // MARK: - Démarrage

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.97, green: 0.95, blue: 0.89, alpha: 1)
        construireInterface()
        commencerPartie()
    }

    private func construireInterface() {
        // Zones à éviter (encoche en haut, barre d'accueil en bas)
        let marges = view?.safeAreaInsets ?? .zero
        let haut = size.height - marges.top
        let bas = marges.bottom

        // Numéro de manche, en petit, en haut à gauche
        mancheLabel.fontName = "AvenirNext-DemiBold"
        mancheLabel.fontSize = 18
        mancheLabel.fontColor = .darkGray
        mancheLabel.horizontalAlignmentMode = .left
        mancheLabel.verticalAlignmentMode = .top
        mancheLabel.position = CGPoint(x: 20, y: haut - 10)
        addChild(mancheLabel)

        // L'emoji à trouver, en grand, en haut au centre
        cibleLabel.fontSize = 80
        cibleLabel.horizontalAlignmentMode = .center
        cibleLabel.verticalAlignmentMode = .center
        cibleLabel.position = CGPoint(x: size.width / 2, y: haut - 75)
        addChild(cibleLabel)

        // Barre de temps : un fond gris + une barre colorée par-dessus
        let margeBarre: CGFloat = 30
        let largeurBarre = size.width - 2 * margeBarre
        let hauteurBarre: CGFloat = 14
        let yBarre = haut - 145

        let fondBarre = SKSpriteNode(color: SKColor(white: 0.82, alpha: 1),
                                     size: CGSize(width: largeurBarre, height: hauteurBarre))
        fondBarre.position = CGPoint(x: size.width / 2, y: yBarre)
        addChild(fondBarre)

        // anchorPoint x = 0 : la barre rétrécit vers la gauche
        barreTemps.anchorPoint = CGPoint(x: 0, y: 0.5)
        barreTemps.size = CGSize(width: largeurBarre, height: hauteurBarre)
        barreTemps.position = CGPoint(x: margeBarre, y: yBarre)
        addChild(barreTemps)

        // Zone des 15 emojis : tout l'espace sous la barre
        let basZone = bas + 10
        let hautZone = yBarre - 25
        zoneJeu = CGRect(x: 10, y: basZone, width: size.width - 20, height: hautZone - basZone)

        // Taille des emojis : environ 60 % de la plus petite dimension d'une case
        let largeurCase = zoneJeu.width / CGFloat(colonnes)
        let hauteurCase = zoneJeu.height / CGFloat(lignes)
        tailleEmoji = min(largeurCase, hauteurCase) * 0.6
    }

    // MARK: - Déroulement d'une partie

    private func commencerPartie() {
        ecranPerdu?.removeFromParent()
        ecranPerdu = nil
        boutonRejouer = nil
        manche = 1
        etat = .enJeu
        nouvelleManche()
    }

    private func nouvelleManche() {
        // 1. On enlève les emojis de la manche précédente
        for emoji in emojisDuBas {
            emoji.removeFromParent()
        }
        emojisDuBas.removeAll()

        // 2. On tire 15 emojis différents. Comme ils sont tous différents,
        //    la cible (choisie parmi eux) est présente UNE seule fois.
        let choisis = Array(Emojis.reserve.shuffled().prefix(nombreEmojis))
        emojiCible = choisis.randomElement()!

        // 3. On place chaque emoji
        let positions = positionsAleatoires()
        let tournerEnBas = Difficulte.rotationEnBas(manche: manche)
        var indiceRotationBonEmoji = 0

        for (numero, emoji) in choisis.enumerated() {
            let label = SKLabelNode(text: emoji)
            label.fontSize = tailleEmoji
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.position = positions[numero]
            label.name = emoji

            if tournerEnBas {
                let indice = Int.random(in: 0..<Difficulte.angles.count)
                label.zRotation = Difficulte.angles[indice]
                if emoji == emojiCible {
                    indiceRotationBonEmoji = indice
                }
            }

            addChild(label)
            emojisDuBas.append(label)
        }

        // 4. L'emoji cible en haut
        cibleLabel.text = emojiCible
        if Difficulte.rotationEnHaut(manche: manche) {
            // Une rotation au hasard, mais jamais la même que le bon emoji du bas
            let autresIndices = Difficulte.angles.indices.filter { $0 != indiceRotationBonEmoji }
            cibleLabel.zRotation = Difficulte.angles[autresIndices.randomElement()!]
        } else {
            cibleLabel.zRotation = 0
        }

        // 5. On remet le chronomètre à zéro
        tempsTotal = Difficulte.tempsPourManche(manche)
        tempsRestant = tempsTotal
        dernierInstant = nil
        mancheLabel.text = "Manche \(manche)"
    }

    /// Découpe la zone de jeu en 20 cases, en choisit 15 au hasard,
    /// et place un emoji dans chacune avec un petit décalage aléatoire.
    /// Un emoji ne peut jamais sortir de sa case : donc aucun chevauchement.
    private func positionsAleatoires() -> [CGPoint] {
        let largeurCase = zoneJeu.width / CGFloat(colonnes)
        let hauteurCase = zoneJeu.height / CGFloat(lignes)

        // Décalage maximal autorisé depuis le centre de la case
        let encombrement = tailleEmoji * 1.15
        let decalageX = max(0, (largeurCase - encombrement) / 2)
        let decalageY = max(0, (hauteurCase - encombrement) / 2)

        let toutesLesCases = Array(0..<(colonnes * lignes))
        let casesChoisies = toutesLesCases.shuffled().prefix(nombreEmojis)

        return casesChoisies.map { numeroCase in
            let colonne = numeroCase % colonnes
            let ligne = numeroCase / colonnes
            let centreX = zoneJeu.minX + (CGFloat(colonne) + 0.5) * largeurCase
            let centreY = zoneJeu.minY + (CGFloat(ligne) + 0.5) * hauteurCase
            return CGPoint(x: centreX + CGFloat.random(in: -decalageX...decalageX),
                           y: centreY + CGFloat.random(in: -decalageY...decalageY))
        }
    }

    // MARK: - Chronomètre (appelé environ 60 fois par seconde)

    override func update(_ currentTime: TimeInterval) {
        guard etat == .enJeu else { return }

        if let precedent = dernierInstant {
            tempsRestant -= currentTime - precedent
        }
        dernierInstant = currentTime

        let fraction = max(0, tempsRestant / tempsTotal)
        barreTemps.xScale = CGFloat(fraction)
        if fraction > 0.5 {
            barreTemps.color = .systemGreen
        } else if fraction > 0.25 {
            barreTemps.color = .systemOrange
        } else {
            barreTemps.color = .systemRed
        }

        if tempsRestant <= 0 {
            perdre()
        }
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touche = touches.first else { return }
        let point = touche.location(in: self)

        switch etat {
        case .enJeu:
            toucherPendantLaManche(point)
        case .perdu:
            toucherEcranPerdu(point)
        }
    }

    private func toucherPendantLaManche(_ point: CGPoint) {
        // On cherche l'emoji le plus proche du doigt
        var plusProche: SKLabelNode?
        var distanceMin = CGFloat.greatestFiniteMagnitude
        for emoji in emojisDuBas {
            let distance = hypot(emoji.position.x - point.x, emoji.position.y - point.y)
            if distance < distanceMin {
                distanceMin = distance
                plusProche = emoji
            }
        }

        // Toucher dans le vide ne compte pas
        guard let emojiTouche = plusProche, distanceMin < tailleEmoji * 0.7 else { return }

        if emojiTouche.name == emojiCible {
            manche += 1
            nouvelleManche()
        } else {
            perdre()
        }
    }

    private func toucherEcranPerdu(_ point: CGPoint) {
        guard rejouerAutorise, let bouton = boutonRejouer else { return }
        if bouton.contains(point) {
            commencerPartie()
        }
    }

    // MARK: - Écran "Perdu"

    private func perdre() {
        guard etat == .enJeu else { return }
        etat = .perdu
        afficherEcranPerdu(manchesReussies: manche - 1)
    }

    private func afficherEcranPerdu(manchesReussies: Int) {
        let ecran = SKNode()
        ecran.zPosition = 100   // au-dessus de tout le reste
        let centre = CGPoint(x: size.width / 2, y: size.height / 2)

        // Voile sombre semi-transparent
        let voile = SKSpriteNode(color: SKColor(white: 0, alpha: 0.65), size: size)
        voile.position = centre
        ecran.addChild(voile)

        let titre = SKLabelNode(text: "Perdu !")
        titre.fontName = "AvenirNext-Bold"
        titre.fontSize = 52
        titre.fontColor = .white
        titre.position = CGPoint(x: centre.x, y: centre.y + 110)
        ecran.addChild(titre)

        let score = SKLabelNode(text: "Manches réussies : \(manchesReussies)")
        score.fontName = "AvenirNext-DemiBold"
        score.fontSize = 26
        score.fontColor = .white
        score.position = CGPoint(x: centre.x, y: centre.y + 40)
        ecran.addChild(score)

        let bouton = SKShapeNode(rectOf: CGSize(width: 220, height: 64), cornerRadius: 16)
        bouton.fillColor = .systemBlue
        bouton.strokeColor = .clear
        bouton.position = CGPoint(x: centre.x, y: centre.y - 60)
        ecran.addChild(bouton)

        let texteBouton = SKLabelNode(text: "Rejouer")
        texteBouton.fontName = "AvenirNext-Bold"
        texteBouton.fontSize = 28
        texteBouton.fontColor = .white
        texteBouton.verticalAlignmentMode = .center
        bouton.addChild(texteBouton)

        addChild(ecran)
        ecranPerdu = ecran
        boutonRejouer = bouton

        // Petite pause avant d'accepter "Rejouer", pour éviter de relancer
        // la partie par accident avec un tapotement de trop.
        rejouerAutorise = false
        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.run { [weak self] in self?.rejouerAutorise = true }
        ]))
    }
}
