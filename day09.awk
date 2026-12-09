BEGIN {
    ports["|"] = "UD"; ports["-"] = "LR"; ports["F"] = "DR"
    ports["7"] = "DL"; ports["L"] = "UR"; ports["J"] = "UL"
    split("U R D L", direction); split("D L U R", opposite)
    dr[1] = -1; dc[2] = 1; dr[3] = 1; dc[4] = -1
    split("2 3 5 7 11 13", costs)
    for (i = 1; i <= 6; i++) price[substr("|-F7LJ", i, 1)] = costs[i]
}
{
    sub(/\r$/, "")
    if (!$0) next
    row++
    for (col = 1; col <= length($0); col++) {
        tile = substr($0, col, 1)
        domain[row, col] = tile == "." ? "|-F7LJ" : tile
    }
}
function supported(r, c, tile, d, key, choices, j, wanted) {
    key = (r + dr[d]) SUBSEP (c + dc[d])
    choices = key in domain ? domain[key] : "#"
    wanted = index(ports[tile], direction[d]) > 0
    for (j = 1; j <= length(choices); j++)
        if ((index(ports[substr(choices, j, 1)], opposite[d]) > 0) == wanted) return 1
    return 0
}
END {
    do {
        changed = 0
        for (key in domain) {
            old = domain[key]
            if (length(old) == 1) continue
            split(key, cell, SUBSEP); keep = ""
            for (i = 1; i <= length(old); i++) {
                tile = substr(old, i, 1)
                for (d = 1; d <= 4; d++)
                    if (!supported(cell[1], cell[2], tile, d)) break
                if (d == 5) keep = keep tile
            }
            if (keep != old) { domain[key] = keep; changed = 1 }
        }
    } while (changed)
    for (key in domain) if (length(domain[key]) == 1) {
        split(key, cell, SUBSEP)
        total += price[domain[key]] * (cell[1] + 1000 * (cell[2] - 1))
    }
    printf "%.0f\n", total
}
