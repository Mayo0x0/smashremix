// Private fighter Results display and snapshot routines.
scope PrivateMatchResults {
    // Results column and KO lookups; private command indices and sprite scale
    include "PrivateResultsColumnsAndPorts.asm"
    // Results placement sprites, port lookup, native gates and title selection
    include "PrivateResultsPlacementAndCallbacks.asm"
    // Match event bridge, result sprite resource, presentation and P5 snapshot entry
    include "PrivateResultsEventsAndP5Snapshot.asm"
}
