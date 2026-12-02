// Emojis.swift
// La réserve d'emojis du jeu.
// 40 emojis tous différents. On a évité :
// - les emojis trop symétriques (⚽, ⭐...) : la rotation ne se verrait pas ;
// - les emojis qui se ressemblent trop (🐶 et 🐕, par exemple).

enum Emojis {
    static let reserve: [String] = [
        // Animaux (18)
        "🐶", "🐱", "🐸", "🐷", "🐵", "🦊", "🐻", "🐼", "🐔",
        "🐧", "🐢", "🐙", "🦀", "🐌", "🦋", "🐝", "🐳", "🦒",
        // Nourriture (10)
        "🍎", "🍌", "🍇", "🍓", "🍉", "🍕", "🍔", "🌽", "🥕", "🍄",
        // Plantes (2)
        "🌵", "🌻",
        // Transports (5)
        "🚗", "🚀", "✈️", "🚲", "⛵",
        // Objets (5)
        "🏠", "🎸", "🔑", "✏️", "☂️"
    ]
}
