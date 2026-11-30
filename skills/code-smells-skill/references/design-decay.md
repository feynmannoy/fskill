# D1–D8: Structural Debt

Report concrete change costs, not personal taste. Lower numbers come first. Seven entries draw from Davis (1988), as discussed by Robert C. Martin; D2 draws from reviews of generated code.

## D1 · Needless Complexity

- **Detect**: Single-implementation interfaces, unused flags and hooks, a new auth subsystem for a two-header requirement, or checksums and fallbacks with no consumer.
- **Fix**: Remove unused extension points. Wait for a second real consumer before extracting a shared abstraction.
- **Healthy signal**: Each abstraction serves a current variation point.
- **False positives**: Public extension points may have consumers outside the repository.

## D2 · Over-Protection

- **Detect**: Duplicate checks for values guaranteed non-null; empty catches; debug-logging a failure and continuing; converting errors to empty results; retries or fallbacks invisible to logs, metrics, and tests.
- **Fix**: Validate inputs at trust and system boundaries. At interior layers, rely on contracts and either handle a failure with an observable outcome or propagate it with context.
- **Healthy signal**: The caller can distinguish absence from failure and knows how failure is represented.
- **False positives**: Validate deserialized API responses and unknown input where the invariant is not guaranteed.

## D3 · Opacity

- **Detect**: Names such as `data`, `handle`, or `utils2` obscure intent; control flow crosses layers or is deeply nested; comments explain what an opaque statement does.
- **Fix**: Use domain names, simplify control flow with early returns, and turn useful intent into function names.
- **Healthy signal**: The interface makes the purpose and limits apparent.
- **False positives**: Consistent project-specific domain language is not opacity.

## D4 · Needless Repetition

- **Detect**: A business rule is copied into several places and drifts, such as price formatting with inconsistent rounding.
- **Fix**: Centralize the concept, not merely code with a similar shape.
- **Healthy signal**: A rule has one implementation, or review can readily spot a duplicate.
- **False positives**: Test setup and rules expected to diverge, such as pricing for different tenants.

## D5 · Fragility

- **Detect**: Fixing A breaks tests for unrelated B; hidden shared mutable state, ordering assumptions, or defaults mask upstream changes.
- **Fix**: Cut implicit coupling so the impact fits a testable change boundary.
- **Healthy signal**: You can predict and test the affected behavior.

## D6 · Rigidity

- **Detect**: One field change forces edits across many files, often to keep manually duplicated information in sync.
- **Fix**: Find the missing abstraction or unnecessary layer instead of patching each location independently.
- **Healthy signal**: Local requirements produce local changes.

## D7 · Viscosity

- **Detect**: The proper design path takes three edits when a shortcut takes one; slow builds, tests, or deploys make people skip verification.
- **Fix**: Make the correct route the easiest one, using templates or automation where useful. Provide a fast verification command.
- **Healthy signal**: The preferred design is easy to follow, and one command verifies it.

## D8 · Immobility

- **Detect**: Moving one useful component pulls in unrelated framework dependencies or circular imports.
- **Fix**: Point dependencies inward and separate reusable logic from frameworks and I/O.
- **Healthy signal**: The component can be moved and tested independently.

## False-positive reminders

D5 and D6 need a concrete cost for the next change, such as files touched or unrelated tests affected. Disposable prototypes may not warrant these findings. Do not merge D1 and D2: one removes unnecessary structure; the other places defenses at the right boundary.
