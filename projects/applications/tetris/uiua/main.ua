# Deterministic Tetris. Board is a flat 20x10 array; pose is [rotation-index x y].
Shapes ← [[0 0 1 0 2 0 3 0] [0 0 0 1 0 2 0 3] [0 0 1 0 2 0 3 0] [0 0 0 1 0 2 0 3] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 0 1 1 1] [0 0 1 0 2 0 1 1] [1 0 0 1 1 1 1 2] [1 0 0 1 1 1 2 1] [0 0 0 1 1 1 0 2] [1 0 2 0 0 1 1 1] [0 0 0 1 1 1 1 2] [1 0 2 0 0 1 1 1] [0 0 0 1 1 1 1 2] [0 0 1 0 1 1 2 1] [1 0 0 1 1 1 0 2] [0 0 1 0 1 1 2 1] [1 0 0 1 1 1 0 2] [0 0 0 1 1 1 2 1] [0 0 1 0 0 1 0 2] [0 0 1 0 2 0 2 1] [1 0 1 1 0 2 1 2] [2 0 0 1 1 1 2 1] [0 0 0 1 0 2 1 2] [0 0 1 0 2 0 0 1] [0 0 1 0 1 1 1 2]]
Turns ← [1 2 3 0 5 6 7 4 9 10 11 8 13 14 15 12 17 18 19 16 21 22 23 20 25 26 27 24]
Pair ← |2.1 [⊓□□]
FirstPart ← |1.1 °□ first
SecondPart ← |1.1 °□ pick 1
BoardPart ← |1.1 FirstPart
PosePart ← |1.1 SecondPart
Shape ← |1.1 ↯4_2 ⊡ ⊃∘(⋅Shapes)
Cells ← |1.1 + ⊃(Shape ⊡0)(¤ ↘1)
Bounds ← |1.1 /× ♭ × ⊃(¬ <0)(<¤10_20)
Indices ← |1.1 ≡(/+ × [1 10]) Cells PosePart
ClearCells ← |1.1 =0 /+ ⊏ ⊃(Indices)(BoardPart)
Fits ← |1.1 switch(⋅0|ClearCells) Bounds Cells PosePart .
TurnIndex ← |1.1 ⊡ ⊃∘(⋅Turns)
TurnPose ← |1.1 ⊂ ⊃(TurnIndex ⊡0)(↘1)
CommandCode ← |1.1 + ⊃(= @L FirstPart)(+ ⊃(×2 = @R FirstPart)(×3 = @C FirstPart))
CandidatePose ← |1.1 switch(PosePart SecondPart|+ [0 ¯1 0] PosePart SecondPart|+ [0 1 0] PosePart SecondPart|TurnPose PosePart SecondPart) CommandCode .
CandidateState ← |1.1 Pair ⊃(BoardPart SecondPart)(CandidatePose)
Try ← |1.1 switch(SecondPart|FirstPart) Fits FirstPart .
Move ← |1.1 Try Pair ⊃CandidateState SecondPart
DownCandidate ← |1.1 Pair ⊃BoardPart (+ [0 0 1] PosePart)
Down ← |1.1 Try Pair ⊃DownCandidate ∘
Loop ← |1.1 switch(SecondPart|Loop Pair ⊃(↘1 FirstPart)(Move Pair ⊃(first FirstPart)SecondPart)) >0 ⧻ FirstPart .
PieceIndex ← |1.1 ×4 first where = "IOTSZJL"
Spawn ← |1.1 Pair ⊃(BoardPart SecondPart)(⊂ ⊃(PieceIndex first FirstPart)(⋅[3 0]))
Process ← |1.1 ⍥Down 20 Loop Pair ⊃(↘2 FirstPart)Spawn
Lock ← |1.1 + ⊃BoardPart (∊ ⊃Indices (⋅(⇡200)))
Kept ← |1.1 ▽ ⊃(¬ ≡(/×))∘ ↯20_10
ClearBoard ← |1.1 ♭ ⇌ ⬚0 ↙20_10 ⇌ Kept
GameOk ← |1.1 Pair ⊃(ClearBoard Lock Process)(+ [1 0] SecondPart SecondPart)
FailGame ← |1.1 Pair ⊃(BoardPart SecondPart)(+ [0 1] SecondPart SecondPart)
Active ← |1.1 switch(FailGame|GameOk) Fits Spawn .
Step ← |1.1 switch(Active|SecondPart) ⊡1 SecondPart SecondPart .
RunStep ← |1.1 Step Pair ⊃(&sc)∘
Lines ← |1.1 ÷10 - ⊃(/+ BoardPart)(×4 ⊡0 SecondPart)
Header ← |1.1 ⊂ ⊃(⊡0 SecondPart)(⊂ ⊃Lines (⊡1 SecondPart))
BoardRows ← |1.1 ≡(/+ × [1 2 4 8 16 32 64 128 256 512]) ↯20_10 BoardPart
Result ← |1.1 ⊂ ⊃Header BoardRows
≡&p Result ⍥RunStep (parse &sc) (Pair (↯200 0) [0 0])
