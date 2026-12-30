import Foundation

/// The drawings of everything still on the seabed, lit from the upper left.
/// `GardenCoat` explains the letters.
nonisolated enum OrnamentArt {
    // MARK: Rocks

    static let boulder = """
        .........mmmmm...........
        ......mmmmmmmmmnn........
        .....mmmlmmmnmmmnnn......
        ....mmllllbnnbbnnbns.....
        ...mllllbbbbbbbbnbbss....
        ...llllbbbbbbbsbbbbsss...
        ..llllbbbbbbbbssbbbsss...
        ..lllbbbsbbbbbbsbbsssd...
        .lllbbbbssbbbbbbbbssssd..
        .llbbbbbbsbbbbbbbssssdd..
        lllbbbbbbbbbbllbbsssddd..
        llbbbsbbbbbbllbbssssdddd.
        lbbbssbbbbbbbbbsssssdddd.
        bbbsssssbbbbssssssddddddd
        ssssddsssssssssdddddddddd
        """

    static let outcrop = """
        .....mm..............
        ....mmmn.............
        ....llbnn............
        ...lllbbs............
        ...llbbbss...........
        ..lllbbbss...mm......
        ..llbbsbbs..mmmnn....
        ..llbbssbss.llbbnn...
        .lllbbbsbssllbbbbs...
        .llbbbbbbsslbbbbbss..
        .llbbsbbbsslbbsbbsss.
        lllbbssbbssbbbssbsssd
        llbbbbbbsssbbbbbsssdd
        bbbbbbssssdbbbsssdddd
        sssssssdddddssssddddd
        """

    static let rock = """
        ....mmmm.....
        ..mmllbmnn...
        .mlllbbbbns..
        .lllbbbbbbss.
        lllbbbsbbbsss
        llbbbbssbbssd
        bbbsbbbbsssdd
        ssssssssddddd
        """

    static let pebbles = """
        ..ll.......
        .llbs......
        .lbbss..ll.
        bbbssd.lbbs
        sssddd.bssd
        """

    // MARK: Corals

    static let branchingCoral = """
        .......l.........
        .l.....lb....l...
        .lb....lb...lb...
        ..b.l..bb...lb.l.
        ..bblb..b..lbs.lb
        l..bbb..bb.bb..bs
        lb..bbs.lb.bs.bb.
        .bb..bs.lbbbsbbs.
        ..bb.bbslbbsbbs..
        ...bbsbbbbssbs...
        ....bbsbbbsbs....
        .....bbbbbss.....
        ......bbbsd......
        ......bbssd......
        .....bbsssdd.....
        """

    static let fanCoral = """
        ......l.l.l......
        ...l.lblblbl.l...
        ..lblb.b.b.blbl..
        .l.b.bsblbsb.b.b.
        .bl.b.b.b.b.b.sb.
        l.bb.lb.b.bs.bb.s
        b..b.b.bbb.b.b..s
        .bb.bb..b..bs.bs.
        b..b.b.sbs.b.b..s
        .b..b.b.b.b.s..s.
        ..bb.b.bbb.s.ss..
        ....bbb.b.sss....
        .......bbs.......
        ........bs.......
        .......bbsd......
        ......bbssdd.....
        """

    static let brainCoral = """
        .....llllll.....
        ...lllsllsllb...
        ..llslbsbbslbb..
        .llsblbsblbsbbs.
        .lslbsbblsbbsbs.
        llsbbslsbbslbsbs
        lbslsbbbslbsbbss
        lbbsblsbbsbbsbsd
        bsbbsbbslbsbssdd
        .bssbsbsbssssdd.
        ..sssssssssddd..
        """

    static let tubeCoral = """
        ......lll......
        .....ldddb.....
        .lll.lbbbs.....
        ldddblbbss.....
        lbbbslbbss.lll.
        lbbsslbbssldddb
        lbbsslbbsslbbbs
        lbbsslbbsslbbss
        lbbsslbbsslbbss
        .bbsslbbsslbss.
        .bbssbbbssbbss.
        ..bbsbbssdbss..
        ...bbbssssdd...
        """

    // MARK: Small finds

    static let starfish = """
        ...l...
        ...b...
        llbbbbs
        .bblbs.
        ..bbb..
        .bs.bs.
        .s...s.
        """

    static let shell = """
        ..lll..
        .lslsl.
        lbslsbs
        lbsbsbs
        .bsbss.
        ..dsd..
        """

    /// An old jar. Its pointed foot is hidden in the sand.
    static let amphora = """
        ...llbbs...
        ...ddddd...
        .ll.lbs.ss.
        .b..lbs..s.
        .b..lbs..s.
        .bbllbbsss.
        ..llbbbbss.
        .llbbbbbbss
        .lbbbbbbbss
        .dsddsddsdd
        .llbbbbbbss
        ..lbbbbbss.
        ..llbbbbss.
        ...lbbbss..
        """
}
