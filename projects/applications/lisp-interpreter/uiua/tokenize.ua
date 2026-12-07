# Regex returns one boxed match per row, including a singleton group axis.
Tokens ← ≡⊢ regex "[^\\s()]+|[()]"
≡&p ≡°□ Tokens &sc
