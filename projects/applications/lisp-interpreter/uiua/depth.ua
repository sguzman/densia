# Compute nesting depth after every token.
Tokens ← ♭ regex "[^\\s()]+|[()]"
Change ← - ⊃(≍")" °□)(≍"(" °□)
≡&p \\+ ≡Change Tokens &sc
