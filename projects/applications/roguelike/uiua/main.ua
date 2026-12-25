Header ← ⇌ [(parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc)]
W ← ⊡0 Header
H ← ⊡1 Header
N ← ⊡2 Header
Set ← |3.1 ⍜⊡(◌)
Turns ← |1.1 ⊡1
Hp ← |1.1 ⊡2
Gold ← |1.1 ⊡3
P ← |1.1 ⊡4
E ← |1.1 ⊡5
Eh ← |1.1 ⊡6
Tile ← |2.1 ⊡ +7
Offsets ← [0 (¯ W) 1 W ¯1]
Dest ← |1.1 + ⊃P (⊡ ⊃(⊡0)(Offsets ⋅))
DestTile ← |1.1 Tile ⊃Dest ∘
IsEnemy ← |1.1 × ⊃(= ⊃Dest E)(>0 Eh)
Choice ← |1.1 + ⊃IsEnemy (× 2 × ⊃(≠¯1 DestTile)(¬ IsEnemy))
SetP ← |2.1 Set 4
SetE ← |2.1 Set 5
SetEh ← |2.1 Set 6
SetHp ← |2.1 Set 2
SetGold ← |2.1 Set 3
Kill ← |1.1 SetGold ⊃∘ (+1 Gold)
Hit ← |1.1 SetEh ⊃∘ (↥0 -2 Eh)
AfterHit ← |1.1 switch(∘|Kill) (=0 Eh) .
Attack ← |1.1 AfterHit Hit
MoveP ← |1.1 SetP ⊃∘ Dest
Here ← |1.1 Tile ⊃P ∘
Clear ← |1.1 Set ⊃(+7 P)(⊃∘ (0 ⋅))
Potion ← |1.1 Clear SetHp ⊃∘ (↧10 +3 Hp)
Treasure ← |1.1 Clear SetGold ⊃∘ (+5 Gold)
Pickup ← |1.1 switch(∘|Potion|Treasure) Here .
Enter ← |1.1 Pickup MoveP
Player ← |1.1 switch(∘|Attack|Enter) Choice .
Col ← |1.1 ◿ W
Row ← |1.1 ⌊ ÷ W
DX ← |1.1 - ⊃(Col E)(Col P)
DY ← |1.1 - ⊃(Row E)(Row P)
Distance ← |1.1 + ⊃(⌵ DX)(⌵ DY)
Horiz ← |1.1 + ⊃E (± DX)
Vert ← |1.1 + ⊃E (× W ± DY)
CanH ← |1.1 × ⊃(≠0 DX)(≠¯1 Tile ⊃Horiz ∘)
CanV ← |1.1 × ⊃(≠0 DY)(≠¯1 Tile ⊃Vert ∘)
Route ← |1.1 + ⊃(× 2 CanH)(× ⊃(¬ CanH) CanV)
GoH ← |1.1 SetE ⊃∘ Horiz
GoV ← |1.1 SetE ⊃∘ Vert
Chase ← |1.1 switch(∘|GoV|GoH) Route .
Strike ← |1.1 SetHp ⊃∘ (↥0 -1 Hp)
EnemyChoice ← |1.1 × ⊃(>0 Eh)(+1 =1 Distance)
Enemy ← |1.1 switch(∘|Chase|Strike) EnemyChoice .
Inc ← |1.1 Set 1 ⊃(∘)(+1 Turns)
Turn ← |1.1 Inc Enemy Player
Run ← |1.1 switch(∘|Turn) (>0 Hp) .
ReadRun ← |1.1 ↘1 Run ⊂ ⊃(parse &sc ⋅)(∘)
ReadCell ← |1.1 ⊂ ⊃(parse &sc ⋅)(∘)
Cells ← ⇌ ⍥ReadCell (× W H) []
Selected ← |1.1 ⊏ [4 3 5 6]
WithGold ← |1.1 ⊂ ⊃(↙1)(⊂ ⊃(0 ⋅)(↘1))
Stats ← |1.1 ⊂ ⊃(0 ⋅)(WithGold Selected)
Initial ← ⊂ Stats Header Cells
≡&p ⍥ReadRun N Initial
