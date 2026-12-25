Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Op ← |1.1 ⊡0 A
Arg ← |1.1 ⊡1 A
Stack ← |1.1 B
Const ← |1.1 × ⊃Arg (=[0 1 2 3 4 5 6 7 8] 0 ⋅)
X ← |1.1 [0 1 0 0 0 0 0 0 0] ⋅
Conv ← |2.1 ↙9 ⊕/+ ⊃(♭ ⊞+ ⇡9 ⇡9 ⋅⋅)(♭ ⊞×)
Der ← |1.1 ⊂ ⊃(× [1 2 3 4 5 6 7 8] ↘1)(0 ⋅)
Eval ← |2.1 /+ × ⊙(ⁿ ⇡9)
PushConst ← |1.1 ⊂ ⊃Const Stack
PushX ← |1.1 ⊂ ⊃X Stack
Top ← |1.1 ⊡0 Stack
Second ← |1.1 ⊡1 Stack
BinAdd ← |1.1 ⊂ ⊃(+ ⊃Top Second)(↘2 Stack)
BinSub ← |1.1 ⊂ ⊃(- ⊃Top Second)(↘2 Stack)
BinMul ← |1.1 ⊂ ⊃(Conv ⊃Top Second)(↘2 Stack)
Diff ← |1.1 ⊂ ⊃(Der Top)(↘1 Stack)
EvalConst ← |1.1 × ⊃(Eval ⊃Top Arg)(=[0 1 2 3 4 5 6 7 8] 0 ⋅)
Evaluate ← |1.1 ⊂ ⊃EvalConst (↘1 Stack)
Apply ← |1.1 switch(PushConst|PushX|BinAdd|BinSub|BinMul|Diff|Evaluate) Op .
ReadOp ← |1.1 ⇌ [(parse &sc) (parse &sc)] ⋅
Run ← |1.1 Apply Pair ReadOp .
≡&p ⊡0 ⍥Run (parse &sc) ↯0_9 0
