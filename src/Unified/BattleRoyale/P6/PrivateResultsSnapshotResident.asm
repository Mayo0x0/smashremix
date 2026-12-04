// Private fighter KO/stock and P5 snapshot continuation span.
scope PrivateMatchResults {
    // Private KO credit, damage owner, match reset and port identity
    include "PrivateResultsCreditAndDamage.asm"
    // P5 sprite, bitmap, palette and pixel copying; existing allocation guard
    include "PrivateP5SnapshotCopy.asm"
}
