# Native Uiua interpreter design

Target Uiua 0.18.1. Do not use &eval or execute translated host code. Implement in independently testable layers:

1. Tokenize with parenthesis separation and boxed whitespace-separated tokens; preserve negative integers and symbols. Build a prefix tree via recursive Parse(tokens,index)->(boxed node,next index). Nodes are boxed atom strings or boxed arrays of child nodes. Check nested parentheses, negative integers and trailing cursor.
2. Evaluate with explicit boxed environment rows [name,value], most recent first. Values tagged 0 integer or 1 closure; closure payload is parameter, boxed body, captured environment. Local scoped bindings avoid global mutation. Recursive evaluator dispatches by operator; if must select branch before recursion; let extends environment; call evaluates argument in caller then body in captured environment. Arithmetic/predicate evaluation produces tagged integers. Native parse of numeric atoms allowed; host eval forbidden.
3. Read lines until EOF, tokenize, parse, evaluate from empty environment and print one integer each. Run all existing six fixtures unchanged.

Uiua 0.18 supports scoped local bindings and recursive functions; see https://github.com/uiua-lang/uiua/blob/main/changelog.md. Verify recursion, boxed heterogeneous nodes, and loop signatures in small probes before integrating. This is a design, not an implementation or benchmark entry.

Tokenizer candidate in tokenize.ua, with input and expected output. Run `uiua run tokenize.ua < tokenize.input` and compare against tokenize.expected. The probe is not registered as a completed interpreter. Parenthesis expansion uses a boxed character-to-string mapping followed by concatenation and whitespace partitioning.
