# Turn-based dungeon simulation

Run a deterministic, single-monster dungeon encounter. Input contains W, H,
N, player cell index, player HP, monster cell index and monster HP, each on
its own line. Then read W × H tile integers in row-major order and N commands,
one integer per line. Dimensions are 3–32. The border is wall. Interior tiles
are wall (-1), floor (0), potion (1) or gold (2). Actors start on distinct
floor cells with HP 1–10. Commands are wait (0), north (1), east (2),
south (3) and west (4).

Each turn the player attempts the commanded move. A wall blocks movement.
Moving into the living monster attacks it for 2 HP instead. Killing it grants
1 gold. Entering a potion heals 3 HP up to 10, and entering gold grants 5 gold.
Either pickup becomes floor. Waiting leaves the player in place.

Afterward the living monster attacks for 1 HP if orthogonally adjacent.
Otherwise it tries one step toward the player horizontally, then vertically
if the horizontal step is unavailable. Steps cannot enter walls. Pickups
remain on the floor when the monster crosses them. If the player dies,
stop immediately after that turn.

Print turns completed, player HP, gold, player index, monster index, monster
HP, then the final tile grid in row-major order. The dead monster retains
its last index. Inputs are valid and actors remain inside the border.
