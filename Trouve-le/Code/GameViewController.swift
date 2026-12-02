// GameViewController.swift
// L'écran de l'application. Son seul rôle : créer une vue SpriteKit
// et y afficher notre scène de jeu (GameScene).

import UIKit
import SpriteKit

class GameViewController: UIViewController {

    // On crée nous-mêmes la vue SpriteKit (pas besoin du storyboard).
    override func loadView() {
        view = SKView()
    }

    // Appelé quand la vue connaît sa taille réelle (et les zones à éviter :
    // encoche, barre du bas). On lance le jeu une seule fois, à ce moment-là.
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let vueJeu = view as? SKView, vueJeu.scene == nil else { return }

        let scene = GameScene(size: vueJeu.bounds.size)
        scene.scaleMode = .resizeFill
        vueJeu.ignoresSiblingOrder = true
        vueJeu.presentScene(scene)
    }

    // Le jeu est uniquement en mode portrait.
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    // On cache l'heure et la batterie en haut de l'écran.
    override var prefersStatusBarHidden: Bool {
        return true
    }
}
