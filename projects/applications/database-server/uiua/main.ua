ReadOp ← |1.1 ⇌ [(parse &sc) (parse &sc) (parse &sc)] ⋅
Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Op ← |1.1 ⊡0 A
Key ← |1.1 ⊡1 A
Val ← |1.1 ⊡2 A

Live ← |1.1 ↙64 ↘1
Saved ← |1.1 ↘65
Active ← |1.1 ⊡0 B
Lookup ← |1.1 ⊡ ⊃(+1 Key) B
Mask ← |1.1 = ⊃(+1 Key) (⇡129 ⋅)
Put ← |1.1 + ⊃(× ⊃B (¬ Mask))(× ⊃(+1000001 Val) Mask)
Erase ← |1.1 × ⊃B (¬ Mask)

Insert ← |1.1 switch(B|Put) (=0 Lookup) .
Update ← |1.1 switch(B|Put) (≠0 Lookup) .
Delete ← |1.1 switch(B|Erase) (≠0 Lookup) .
Start ← |1.1 ⊂ 1 ⊂ ⊃(Live B)(Live B)
CommitState ← |1.1 ⊂ 0 ⊂ ⊃(Live B)(Saved B)
RollbackState ← |1.1 ⊂ 0 ⊂ ⊃(Saved B)(Saved B)
Begin ← |1.1 switch(B|Start) (=0 Active) .
Commit ← |1.1 switch(B|CommitState) Active .
Rollback ← |1.1 switch(B|RollbackState) Active .
StateUpdate ← |1.1 switch(Insert|Update|Delete|B|B|B|Begin|Commit|Rollback) Op .

Range ← |1.1 × ⊃(≥ ⊃Key (⇡64 ⋅))(≤ ⊃Val (⇡64 ⋅))
InsertResult ← |1.1 ⊂ ⊃(×2 ≠0 Lookup)(0 ⋅)
ModifyResult ← |1.1 ⊂ ⊃(=0 Lookup)(0 ⋅)
GetResult ← |1.1 ⊂ ⊃(=0)(× ⊃(≠0)(-1000001)) Lookup
CountResult ← |1.1 ⊂ 0 /+ × ⊃(≠0 Live B) Range
SumResult ← |1.1 ⊂ 0 /+ × ⊃(× ⊃(≠0 Live B)(-1000001 Live B)) Range .
BeginResult ← |1.1 ⊂ ⊃(×3 Active)(0 ⋅)
EndResult ← |1.1 ⊂ ⊃(×3 =0 Active)(0 ⋅)
Result ← |1.1 switch(InsertResult|ModifyResult|ModifyResult|GetResult|CountResult|SumResult|BeginResult|EndResult|EndResult) Op .

Apply ← |1.1 Pair ⊃A StateUpdate
Emit ← |1.0 ≡&p Result
Run ← |1.1 ⊃Emit B Apply Pair ReadOp .
◌ ⍥Run (parse &sc) ⊂ 0 ↯128 0
