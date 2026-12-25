X ← parse &sc
N ← parse &sc
Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
ReadNode ← |1.1 ⊂ ⊃(□ ⇌ [(parse &sc) (parse &sc)] ⋅)(∘)
Data ← ⍥ReadNode N []
Node ← |1.1 A
Op ← |1.1 ⊡0 Node
Arg ← |1.1 ⊡1 Node
Stack ← |1.1 B
Push ← |2.1 ⊂ □
Literal ← |1.1 Push ⊃(↯1 Arg) Stack
Load ← |1.1 Push ⊃(↯1 ¯5 ⋅) Stack
Left ← |1.1 °□ ⊡0 Stack
Right ← |1.1 °□ ⊡1 Stack
Opcode ← |1.1 - ⊃Op (1 ⋅)
Combine ← |1.1 Push ⊃(⊂ ⊃(⊂ ⊃Left Right) Opcode)(↘2 Stack)
Negate ← |1.1 Push ⊃(⊂ ⊃Left (¯4 ⋅))(↘1 Stack)
Apply ← |1.1 switch(Literal|Load|Combine|Combine|Combine|Negate) Op .
Step ← |1.1 Pair ⊃(↘1 A)(Apply Pair ⊃(°□ ⊡0 A) B)
Compiled ← ⍥Step N (Pair Data [])
Code ← °□ ⊡0 B Compiled
Instr ← |1.1 ⊡0 A
VmPush ← |1.1 ⊂ ⊃Instr Stack
VmX ← |1.1 ⊂ ⊃(X ⋅) Stack
VmAdd ← |1.1 ⊂ ⊃(+ ⊃(⊡0 Stack)(⊡1 Stack))(↘2 Stack)
VmSub ← |1.1 ⊂ ⊃(- ⊃(⊡0 Stack)(⊡1 Stack))(↘2 Stack)
VmMul ← |1.1 ⊂ ⊃(× ⊃(⊡0 Stack)(⊡1 Stack))(↘2 Stack)
VmNeg ← |1.1 ⊂ ⊃(× ¯1 ⊡0 Stack)(↘1 Stack)
Dispatch ← |1.1 ↥0 × ¯1 Instr
Execute ← |1.1 switch(VmPush|VmAdd|VmSub|VmMul|VmNeg|VmX) Dispatch .
Run ← |1.1 Pair ⊃(↘1 A) Execute
Result ← ⊡0 B ⍥Run (⧻ Code) (Pair Code [])
&p Result
