scope VersusModeState {
    subpage_is_br: // 0 = original Tug/Tag Tug subpage; 1 = BR/DK/WANTED subpage
    dw 0
    draft_selected: // set for Draft King; gameplay hooks check this flag and BR-active guard
    dw 0
    wanted_selected: // dedicated WANTED: Bounty Rush mode flag
    dw 0
    // Live WANTED All Guns variant selection, preserved across CSS transitions.
    all_guns_selected:
    reserved: // legacy alias
    dw 0

    // Superseded two-row selectors, table, and duplicated constructors retired.
    // Menu owner: 805B5310..5733; All Guns return: 805B5734..5757;
    // DK safety gate state: 805B5758..576F; reserved tail: 805B5770..577F.
    // Existing four mode words at 805B5300..805B530F remain unchanged.

}
