# Deterministic Tetris. Board is a flat 20x10 array; pose is [rotation-index x y].
Shapes ← [[0 0 1 0 2 0 3 0] [0 0 0 1 0 2 0 3] [0 0 1 0 2 0 3 0] [0 0 0 1 0 2 0 3] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 2 0 1 1] [1 0 0 1 1 1 1 2] [1 0 0 1 1 1 2 1] [0 0 0 1 1 1 0 2] [1 0 2 0 0 1 1 1] [0 0 0 1 1 1 1 2] [1 0 2 0 0 1 1 1] [0 0 0 1 1 1 1 2] [0 0 1 0 1 1 2 1] [1 0 0 1 1 1 0 2] [0 0 1 0 1 1 2 1] [1 0 0 1 1 1 0 2] [0 0 0 1 1 1 2 1] [0 0 1 0 0 1 0 2] [0 0 1 0 2 0 2 1] [1 0 1 1 0 2 1 2] [2 0 0 1 1 1 2 1] [0 0 0 1 0 2 1 2] [0 0 1 0 2 0 0 1] [0 0 1 0 1 1 1 2]]
Turns ← [1 2 3 0 5 6 7 4 9 10 11 8 13 14 15 12 17 18 19 16 21 22 23 20 25 26 27 24]
Pair ← [⊓□□]
FirstPart ← °□ first
SecondPart ← °□ pick 1
BoardPart ← FirstPart
PosePart ← SecondPart
Shape ← ↯4_2 ⊡ ⊃∘(⋅Shapes)
Cells ← + ⊃(Shape ⊡0)(¤ ↘1)
Bounds ← /× ♭ × ⊃(¬ <0)(<10_20) .
Indices ← ≡(/+ × [1 10]) Cells PosePart
ClearCells ← =0 /+ ⊏ ⊃(Indices)(BoardPart)
Fits ← switch(0|ClearCells) Bounds Cells PosePart .
TurnIndex ← ⊡ ⊃∘(⋅Turns)
TurnPose ← ⊂ ⊃(TurnIndex ⊡0)(↘1)
CommandCode ← + ⊃(= @L FirstPart)(+ ⊃(×2 = @R FirstPart)(×3 = @C FirstPart))
CandidatePose ← switch(PosePart SecondPart|+ [0 ¯1 0] PosePart SecondPart|+ [0 1 0] PosePart SecondPart|TurnPose PosePart SecondPart) CommandCode .
CandidateState ← Pair ⊃(BoardPart SecondPart)(CandidatePose)
Try ← switch(SecondPart|FirstPart) Fits FirstPart .
Move ← Try Pair ⊃CandidateState SecondPart
DownCandidate ← Pair ⊃BoardPart (+ [0 0 1] PosePart)
Down ← Try Pair ⊃DownCandidate ∘
Loop ← |1.1 switch(SecondPart|Loop Pair ⊃(↘1 FirstPart)(Move Pair ⊃(first FirstPart)SecondPart)) >0 ⧻ FirstPart .
PieceIndex ← ×4 first where = "IOTSZJL"
Spawn ← Pair ⊃(BoardPart SecondPart)(⊂ (PieceIndex first FirstPart) [3 0])
Process ← ⍥Down 20 Loop Pair ⊃(↘2 FirstPart)Spawn
Lock ← + ⊃BoardPart (∊ ⊃Indices (⋅⇡200))
Kept ← ▽ ⊃(¬ ≡(/×))∘ ↯20_10
ClearBoard ← ♭ ⇌ ⬚0 ↙20_10 ⇌ Kept
GameOk ← Pair ⊃(ClearBoard Lock Process)(+ [1 0] SecondPart SecondPart)
FailGame ← Pair ⊃(BoardPart SecondPart)(+ [0 1] SecondPart SecondPart)
Active ← switch(FailGame|GameOk) Fits Spawn .
Step ← switch(Active|SecondPart) ⊡1 SecondPart SecondPart .
RunStep ← Step ⊃(&sc)∘
Lines ← ÷10 - (/+ BoardPart) (×4 ⊡0 SecondPart)
Header ← ⊂ ⊃(⊡0 SecondPart)(⊂ ⊃Lines (⊡1 SecondPart))
BoardRows ← ≡(/+ × [1 2 4 8 16 32 64 128 256 512]) ↯20_10 BoardPart
Result ← ⊂ ⊃Header BoardRows
≡&p Result ⍥RunStep (parse &sc) (Pair (↯200 0) [0 0])
