// Difficulte.swift
// Toutes les règles de difficulté sont ici, au même endroit.
// Pour régler le jeu, c'est ce fichier qu'il faut modifier.

import CoreGraphics

enum Difficulte {

    // MARK: - Temps

    static let tempsDepart: Double = 3.0
    static let tempsMinimum: Double = 1.0
    static let mancheParPalier = 3         // le temps baisse toutes les 3 manches
    static let paliersRapides = 2          // les 2 premières baisses valent 0,3 s
    static let baisseRapide: Double = 0.3
    static let baisseLente: Double = 0.2   // les suivantes valent 0,2 s

    /// Temps accordé (en secondes) pour une manche donnée.
    /// Manches 1-3 : 3,0 s | 4-6 : 2,7 s | 7-9 : 2,4 s | 10-12 : 2,2 s | ... | minimum 1,0 s
    static func tempsPourManche(_ manche: Int) -> Double {
        let nombreDeBaisses = max(0, (manche - 1) / mancheParPalier)
        var temps = tempsDepart
        if nombreDeBaisses > 0 {
            for numero in 1...nombreDeBaisses {
                temps -= (numero <= paliersRapides) ? baisseRapide : baisseLente
            }
        }
        // Arrondi au dixième pour éviter les petites erreurs de calcul (2.6999999...)
        temps = (temps * 10).rounded() / 10
        return max(tempsMinimum, temps)
    }

    // MARK: - Rotations

    /// Les 4 rotations possibles : 0°, 90°, 180°, 270° (en radians).
    static let angles: [CGFloat] = [0, .pi / 2, .pi, 3 * .pi / 2]

    /// À partir de la manche 6, les emojis du bas sont tournés.
    static func rotationEnBas(manche: Int) -> Bool {
        return manche >= 6
    }

    /// À partir de la manche 9, l'emoji cible du haut est tourné aussi.
    static func rotationEnHaut(manche: Int) -> Bool {
        return manche >= 9
    }
}
