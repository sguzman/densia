# Split a parenthesized expression into its immediate child token arrays.
Tokens ← ♭ regex "[^\\s()]+|[()]"
Change ← - ⊃(≍")" °□)(≍"(" °□)
Depth ← \+ ≡Change
Inner ← ↘1 ↘¯1
# Start a new child whenever the preceding token depth is zero.
Groups ← -1 \+ =0 ↘¯1 ⊂0 Depth
Children ← ⊕□ ⊃Groups∘
# A recursive evaluator over token slices, without host eval.
Atom ← parse °□ first
Op ← + ⊃(+ ⊃(≍"-")(×2 ≍"*"))(+ ⊃(×3 ≍"<")(×4 ≍"="))
Apply ← switch(+|-|×|<|=)
# Each child is a boxed token array. Put the operator index above right and left operands.
# Select a child before evaluating it, so the other branch is never evaluated.
Binary ← |1.1 Apply ⊃(Op °□ first °□ first)(⊃(Eval °□ pick 2)(Eval °□ pick 1))
Conditional ← |1.1 Eval °□ pick +2 =0 Eval °□ pick 1 .
Compound ← |1.1 switch(Binary|Conditional) ≍"if" °□ first °□ first .
Eval ← |1.1 switch(Atom|Compound Children Inner) >1 ⧻ .
⍥(&p Eval Tokens &sc) 19
