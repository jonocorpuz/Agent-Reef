import Foundation

/// The drawings of the seaweeds. Every row is centered on the stalk, so all rows of a kind are equally wide.
/// `GardenCoat` explains the letters.
nonisolated enum SeaweedArt {
    static let ribbonKelp = SeaweedSpecies.Anatomy(
        tip: """
            .....l.....
            ....ll.....
            ....lb.....
            ....lb.....
            .....b..l..
            .....b.ll..
            """,
        middle: """
            .....bllb..
            .l...bbb...
            .ll..bs....
            .lbl.b.....
            ..lbbb.....
            ...sbb.....
            .....s...l.
            .....b..ll.
            .....b.lbb.
            .....bbbb..
            .....bbs...
            .....b.....
            """,
        foot: """
            .....s.....
            ....ss.....
            """)

    static let seaGrass = SeaweedSpecies.Anatomy(tip: "l\nl\nb", middle: "b", foot: "s\ns\nd")

    static let broadleaf = SeaweedSpecies.Anatomy(
        tip: """
            ..l..
            .lb..
            .lbb.
            """,
        middle: """
            bblbs
            bblss
            """,
        foot: """
            .bls.
            .bls.
            ..s..
            ..s..
            """)

    static let redFern = SeaweedSpecies.Anatomy(
        tip: """
            ...l...
            ...l...
            .l.b...
            ..lb.l.
            ...bl..
            """,
        middle: """
            l..b...
            .l.b..l
            ..bb.l.
            ...bb..
            """,
        foot: """
            ...s...
            ...s...
            ...d...
            """)
}
