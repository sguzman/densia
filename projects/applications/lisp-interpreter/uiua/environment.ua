# Boxed lexical bindings, newest first. Test heterogeneous row representation.
# The two entries are boxed strings and boxed numbers.
&p °□ pick 1 °□ first [□ [□"x" □7] □ [□"x" □3]]
&p °□ pick 1 °□ pick 1 [□ [□"x" □7] □ [□"x" □3]]
# Extract boxed names, locate the first match and retrieve its value.
Env ← [□ [□"x" □7] □ [□"y" □11] □ [□"x" □3]]
Names ← ≡(first °□)
Value ← °□ pick 1 °□
Lookup ← Value pick ⊃(first where ≡(≍□"x") Names)∘
&p Lookup Env
&p Value pick ⊃(first where ≡(≍□"y") Names)∘ Env
# Dynamic lookup: name above environment; explicitly reshape the scalar name to the names vector shape before row comparison.
Index ← first where ≡(≍) ⊃(reshape ⊃(⋅shape Names)∘)(⋅Names)
# Preserve environment while finding the matching index.
Dynamic ← Value pick ⊃Index(⋅∘)
&p Dynamic □"x" Env
&p Dynamic □"y" Env
# Newest binding shadows prior entries.
Extended ← ⊂ □ [□"x" □42] Env
&p Dynamic □"x" Extended
&p Dynamic □"y" Extended
