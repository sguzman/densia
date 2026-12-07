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
Names ← ≡(first °□)
Value ← °□ pick 1 °□
Index ← first where ≡(≍) ⊃(reshape ⊃(⋅shape Names)∘)(⋅Names)
Dynamic ← Value pick ⊃Index(⋅∘)
# State is [boxed token vector, boxed environment].
Pack ← [⊓□□]
Expr ← °□ first
EnvOf ← °□ pick 1
Child ← °□ pick ⊓∘(Children Inner Expr)
WithChild ← Pack ⊃Child(⋅EnvOf)
IsNumber ← >0 ⧻ regex "^-?[0-9]+$" °□ first Expr
AtomState ← switch(Dynamic ⊃(first Expr)EnvOf|Atom Expr) IsNumber .
# Recursive calls consume one state; lexical scope is immutable.
# Compound dispatch: arithmetic, conditional, let.
Kind ← + ⊃(≍"if")(×2 ≍"let") °□ first Child 0
Eval ← |1.1 switch(AtomState|switch(
  Apply ⊃(Op °□ first Child 0)(⊃(Eval WithChild 2)(Eval WithChild 1))
| Eval WithChild +2 =0 Eval WithChild 1 .
| Eval Pack ⊃(Child 3)(⊂ ⊃(□ [⊓∘□] ⊃(first Child 1)(Eval WithChild 2))EnvOf)
) Kind .) >1 ⧻ Expr .
⍥(&p Eval Pack Tokens &sc []) 7
