---
name: kaplinsky-wiki-clean-code
description: Refactoring moves and style rules for better software.
---

# Refactoring and Clean Code

Condensed from Martin Fowler, "Refactoring" (2nd ed., 2018) and Robert C.
Martin, "Clean Code" (2008). Verified 2026-12-22; re-verify before citing
exact wording or edition details.

## When and how to refactor (Fowler)

- Refactoring = small behavior-preserving transformations, each "too small
  to be worth doing", whose sum improves the design.
- Two hats: never add a feature and refactor in the same pass.
- Start from passing tests; run them after every small step.
- Refactor when you spot a smell, before adding a feature, before fixing a
  bug, in review — rule of three: the third time you do the same thing,
  refactor.
- Do not refactor code you neither understand nor touch; if a design is
  too far gone, rewrite it from tests instead.

## Names (Martin)

- Intention-revealing, pronounceable, searchable; no encodings (Hungarian
  notation, `m_` prefixes), no mental mapping, no cute names.
- Classes/objects are nouns; methods are verbs; one word per concept, no
  puns.
- Long names for long scopes; a name describes side effects too.
- Use explanatory variables and dedicated value objects instead of loose
  primitives and boolean flags.

## Functions (Martin)

- Small — a screen at most, ideally a handful of lines; do one thing; one
  level of abstraction per function; read top-down as a narrative.
- Prefer 0–2 arguments; 3 at most, more → wrap in an object. No flag
  (selector) arguments, no out/ref arguments, no hidden side effects.
- Static methods where no instance state is used.
- Extract try/catch bodies; one try-catch per task.

## Comments (Martin)

- A comment is a failure to express ourselves in code — try renaming or
  extracting first.
- Useful: why (intent, warning, consequence), legal headers, informative
  notes, TODOs, amplification of a subtle invariant, public-API docs.
- Delete: redundant or misleading comments, mandated/position comments,
  journal entries, noise, closing-brace comments, commented-out code.

## Objects and data (Martin)

- Hide data: data abstraction, encapsulation; tell, don't ask; law of
  Demeter — talk only to immediate friends.
- Data structures expose data and have no behavior; objects hide data and
  expose behavior. Don't mix the two.
- Avoid hybrids and feature envy; a method belongs with the data it uses.

## Classes (Martin)

- Small, one reason to change (SRP); high cohesion; few instance
  variables; a class does stuff or knows things, not both.
- Depend on abstractions; dependency injection separates construction
  from use; a class should not know about its derivatives.
- Boundaries: wrap third-party code, write learning tests, adapt at the
  edge.

## Conditionals (Fowler + Martin)

- Encapsulate and name conditions; prefer positive conditionals; guard
  clauses over nesting.
- Replace conditional with polymorphism; introduce Special Case (Null
  Object); assertion for invariants.

## Error handling (Martin)

- Exceptions over return codes; catch only what you can react to; fail
  fast; never swallow exceptions; no exceptions for control flow.
- Give context; define exception classes by the caller's needs. Don't
  return or pass null — use Special Case or throw.

## Tests (Martin)

- F.I.R.S.T.: Fast, Independent, Repeatable, Self-validating, Timely.
- One assert and one concept per test; tests are first-class: readable,
  no duplication.
- TDD: test first; then only enough production code to pass; cover edge
  cases and boundary conditions.

## Formatting and emergence (Martin)

- Newspaper metaphor: high-level first, details below, related code
  close together; variables near use; dependent functions close.
- Short lines, no alignment; indentation reveals hierarchy.
- Simple design: tests pass, no duplication, expresses intent, fewest
  classes and methods.
- Concurrency: one responsibility per thread, limited data scope, copies
  instead of shared state, independent threads.

## Code smells (Fowler)

- Bloaters: Long Function, Long Parameter List, Primitive Obsession, Data
  Clumps, Large Class.
- Change preventers: Divergent Change, Shotgun Surgery, Parallel
  Inheritance Hierarchies.
- Dispensables: Duplicate Code, Lazy Class, Data Class, Dead Code,
  Speculative Generality, Comments.
- Couplers: Feature Envy, Inappropriate Intimacy, Message Chains, Middle
  Man.
- OO abusers: Switch Statements, Temporary Field, Refused Bequest,
  Alternative Classes with Different Interfaces.
- Other: Global Data, Mutable Data, Incomplete Library Class.

## Refactoring catalog (Fowler, 2nd ed.)

- Composing functions: Extract Function, Inline Function, Extract
  Variable, Inline Variable, Change Function Declaration, Encapsulate
  Variable, Rename Variable, Introduce Parameter Object, Combine
  Functions into Class, Combine Functions into Transform, Split Phase.
- Encapsulation: Encapsulate Record, Encapsulate Collection, Replace
  Primitive with Object, Replace Temp with Query, Extract Class, Inline
  Class, Hide Delegate, Remove Middle Man, Substitute Algorithm.
- Moving features: Move Function, Move Field, Move Statements into
  Function, Move Statements to Callers, Replace Inline Code with Function
  Call, Slide Statements, Split Loop, Replace Loop with Pipeline, Remove
  Dead Code.
- Organizing data: Split Variable, Rename Field, Replace Derived Variable
  with Query, Change Reference to Value, Change Value to Reference,
  Replace Magic Literal.
- Simplifying conditionals: Decompose Conditional, Consolidate
  Conditional Expression, Replace Nested Conditional with Guard Clauses,
  Replace Conditional with Polymorphism, Introduce Special Case, Introduce
  Assertion, Replace Control Flag with Break.
- Refactoring APIs: Separate Query from Modifier, Parameterize Function,
  Remove Flag Argument, Preserve Whole Object, Remove Setting Method,
  Replace Constructor with Factory Function, Replace Function with
  Command, Replace Command with Function, Replace Error Code with
  Exception, Replace Exception with Precheck, Replace Parameter with
  Query, Replace Query with Parameter, Return Modified Value.
- Inheritance: Pull Up Field, Pull Up Method, Pull Up Constructor Body,
  Push Down Method, Push Down Field, Replace Type Code with Subclasses,
  Remove Subclass, Extract Superclass, Collapse Hierarchy, Replace
  Subclass with Delegate, Replace Superclass with Delegate.

## Sources

- Fowler's official catalog: https://refactoring.com/catalog/
- Refactoring (2nd ed.) page: https://martinfowler.com/books/refactoring.html
- Refactoring.Guru (RU): https://refactoring.guru/ru/refactoring
- Fowler cheat sheet notes: https://github.com/bgk0018/refactoring-cheat-sheet
- Clean Code cheat sheet (Urs Enzler): https://github.com/fritzmark/CleanCodeCheatSheetJson
- Clean Code notes (first 13 chapters): https://github.com/trin94/clean-code-cheat-sheet
