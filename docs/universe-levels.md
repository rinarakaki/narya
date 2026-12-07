# Universe levels: specification

This describes the type theory that Narya implements with the experimental flag `-universe-levels`, and the requirements that the implementation must meet.  It is a specification for reviewing and guiding the implementation, not user documentation, and not a proof of anything: no model or consistency proof of the theory is given here.

The levels follow Conor McBride's "crude but effective stratification", as implemented by the [mugen](https://github.com/redPRL/mugen) library (see Favonia, Angiuli and Mullanix, "An Order-Theoretic Analysis of Universe Polymorphism", POPL 2023).

## 1. Levels

Each top-level definition is checked at a single implicit *level variable* `i`.  A *level* is `i + n` for a natural number `n`, ordered by `n`.  There is also an internal *top* level `⊤`, above every other level, which users cannot write (section 2).

Users write levels relative to the level variable:

- `Type^n` is the universe `U(i + n)`, and `Type` is `Type^0`.
- `c^n` is the constant `c` *displaced* by `n`: every level in its definition raised by `n` (section 6).  So definitions are polymorphic in the level variable, but no definition can quantify over levels.

## 2. Types and the sort of types

There are two judgements about types:

- `Γ ⊢ A type`: `A` is a type of some level.  Its *level* is the least level `ℓ` such that `A : U(ℓ)`, or *unknown* if `A` contains an unsolved hole (section 7).
- `Γ ⊢ a : A`, for a type `A`.

Narya checks `A type` by checking `A` against the *sort of types*, a value represented as a universe at the top level, `U(⊤)`, and recognised by its shape.  The sort of types is only an expectation to check against, not a type, and the implementation must keep it so:

- **S1.** Users cannot write it.
- **S2.** It has no type: asking for one is an internal error.
- **S3.** It is never the type of a definition or term in a compiled file.
- It can appear in memory only as the type of a hole where any type is allowed, whose goal is displayed as "a type"; as the codomain of the type of a match motive, which is only checked against; and as the recorded level `⊤` of a function type that contains such a hole (section 7).

Error messages say "a type", never `Type^⊤`.

## 3. Universes and cumulativity

- **Formation.** `U(ℓ) : U(ℓ + 1)` for every finite level `ℓ`.
- **Identity types.** The higher-dimensional universes are formed as without levels, at the same level: for `A B : U(ℓ)`, `Id U(ℓ) A B`, written `Type⁽ᵉ⁾ A B` when `ℓ = i`, belongs to `U(ℓ + 1)`, and the identity type of a type in `U(ℓ)` belongs to `U(ℓ)`.
- **Cumulativity.** `U(ℓ)` is a subtype of `U(ℓ′)` when `ℓ ≤ ℓ′`, and so is each of its instantiations, at the same dimension and equal arguments: `Type⁽ᵉ⁾ A B` is a subtype of `Type^1⁽ᵉ⁾ A B`.  There is no subtyping under other type formers: `A → Type` is not a subtype of `A → Type^1`.
- **Equality.** `U(ℓ) ≡ U(ℓ′)` if and only if `ℓ = ℓ′`.

## 4. Function types

A function type `(x : A) → B` is formed in one of three ways.

- **Checked against a universe `U(ℓ)`** with `ℓ` finite: `A` and `B` are checked against `U(ℓ)`, and the function type records the level `ℓ`.
- **Checked against the sort of types:** `A` and `B` are checked against it, and the function type records the larger of their levels, or `⊤` if either is unknown.
- **Synthesising**, as in `def T ≔ A → B` or `echo A → B`: as against the sort of types, but an unknown level is an error (E0400, "function type whose universe depends on a hole").  It synthesises `U(ℓ)`, where `ℓ` is its level.

A function type with recorded level `ℓ` belongs to `U(ℓ)`.  The recorded level need not be the least one: `def G : Type^1 ≔ A → A` records `i + 1` although `A → A : Type`, and substituting a small type for a variable of type `Type^1` leaves the recorded level of a function type at `i + 1`.

Two function types are equal when their domains and codomains are; their recorded levels are ignored, as cumulativity requires.  The higher-dimensional function types that identity types of function types compute to follow the same rules.

## 5. Other types

- **Declared types.** A record type, datatype or codatatype declared at `Type^n`, or as a family ending in `Type^n`, has its field types, constructor argument types and indices checked against `U(i + n)`.
- **Anonymous types.** A record type, datatype, codatatype or match checked where a type is expected is given the larger of the levels of its parts, each checked as a type.
- **Parameters.** The parameters of a definition are checked as types, and the definition's type is the function type over them, at the larger of their levels and the level of its result type.
- **Recording levels.** The levels of the parts of a type checked against the sort of types are collected while checking it, in a stack of frames (`lib/core/formation.ml`): each part records its level in the innermost frame, a part that synthesises a universe records that universe's level, and a hole records an unknown level.  The domains and codomain of a function type, the types of the fields of a record type or codatatype and the types of the arguments of a constructor are each checked as a type of their own, in a frame of their own, whose level is then recorded in the frame of the type they are part of.

Requirement:

- **C1.** The level collected for a type is at least the level of each of its parts.  A part whose level is missed would give the type too small a universe, so a missed part must be an error, not a smaller level.  Every way of checking a term against the sort of types either fails or records a level, so a type checked as a type of its own that records none is an internal error.  So is one whose collected level is below the level of the universe that its value belongs to, which for a type that synthesises is the same level computed a second time, by evaluation rather than by synthesis.

These checks are not independent for every type former.  For a record type, datatype, codatatype or match, the universe that its value belongs to is the collected level itself, so the second check is circular there.  What is checked independently is that each type of a field or of a constructor argument is checked as a type of its own, with both checks.  The branches of a match that produces a type are covered only by the argument that every way of checking records a level.  A fully independent check would compute levels from checked terms in a separate pass, and there is none.

## 6. Displacement

An evaluation environment carries a displacement `k`, a natural number.  Evaluating at displacement `k`:

- `Type^n` gives `U(i + n + k)`;
- a reference to `c^n` gives `c` displaced by `n + k`;
- a function type recorded at `ℓ` is recorded at `ℓ + k`, and `⊤` stays `⊤`.

The value of `c^k` for a definition `c` is its body evaluated at displacement `k`.  An axiom, datatype or codatatype `c` displaced by `k` is a different head from `c` displaced by `m` when `k ≠ m`, so `Nat^1 ≢ Nat`.  Metavariables carry the displacement of the environment that they are evaluated in, including through readback.

Requirements:

- **D1.** Reading a value back and evaluating the result gives the same value, displacements included.
- **D2.** Evaluating a term at displacement `k` agrees with raising every level in it by `k`.

## 7. Holes and metavariables

- A hole checked against a universe `U(ℓ)` is a metavariable of type `U(ℓ)`, whose level is known.
- A hole checked against the sort of types, such as `?` in a parameter `(x : ?)`, is a metavariable whose type is the sort of types.  Its level is unknown, and so is the level of any type containing it.
- A type of unknown level is allowed only where the sort of types is expected, and a function type of unknown level records `⊤`.  Where a level is required, as for a synthesising type, it is an error (E0400).
- A term whose type is an unsolved hole is not a type until the hole is solved (E0406).
- Files with holes are not compiled, and `solve` works only interactively (in a file it is an internal error, upstream too), so `⊤` never reaches a compiled file (S3).  Solving a hole does not revisit levels recorded as `⊤`.

Requirement:

- **L1.** An unknown level is never treated as a known one.  In particular, a part of a type that synthesises the sort of types records an unknown level, not the least one.

## 8. Fibrancy

In higher observational type theory, the identifications between types, the elements of `Id U(ℓ) A B`, have the fields `trr`, `liftr`, `trl`, `liftl` and `id` of `isFibrant`.  For `refl A`, these are the fibrancy structure of `A`:

- For a function type recorded at `ℓ`, they are computed by the library's `fib_pi`, evaluated at the displacement `ℓ` (`lib/core/norm.ml`).
- For a universe `U(ℓ)`, of any dimension, they are computed by the library at the displacement `ℓ` (`lib/core/value.ml`).
- For a glue type, they come from the bisimulation supplied to `glue`.
- The type of a field is computed at the level of the universe through which the type is reached (`tyof_field` in `lib/core/norm.ml`).
- The HOTT library is checked twice when Narya is built, with and without universe levels, giving `hott-levels.nyb` and `hott.nyb`.  Each mode loads its own.

Requirements:

- **F1. Coherence.** The values and types of fibrancy fields may thus be computed at different levels.  Whenever a type is reached through a universe above its recorded level, by cumulativity, or two equal types are recorded at different levels, every field that can be observed, at every dimension, must agree definitionally.
  - The argument: `fib_pi` is defined once and is polymorphic in the level variable.  Displacing it changes only the levels and displaced constants inside the computation, and these are definitions that unfold.
  - What does differ is the hidden codatatype that the structure inhabits: `isFibrant^m A` rather than `isFibrant^n A`.  Copying the fields from one to the other preserves every observable field, coinductively through `id`.
  - This is an argument, not a proof.  A proof would have to cover neutral terms, on which the fields don't compute and are compared as stuck terms; arbitrary substitutions, under which the recorded level of a function type and the universe it is reached through can change independently; and the coinductive structure through `id` in every dimension, of which the tests check dimensions 1 to 3.
- **F2.** A type of unknown level has no fibrancy fields, rather than fields computed at some level.

## 9. Without universe levels

Without `-universe-levels`, every universe belongs to itself (`Type : Type`), as before.  The shifts `Type^n` and `c^n` are parsed and validated in both modes, and erased without universe levels, so a file written for universe levels checks in both modes.  Reformatting keeps them.  Compiled files record whether they were compiled with universe levels, and are recompiled in the other mode.

## 10. Invariants and their enforcement

| Requirement | Enforced by | Tested in |
| --- | --- | --- |
| Hurkens's paradox, and the known routes to it, fail | the rules above | `test/black/hurkens.t` |
| S1 users cannot write the sort of types | the parser has no syntax for `⊤` | |
| S2 the sort of types has no type | asking for its type is an internal error (`Value.universe_ty`), and the top level has no successor (`Level.up`) | |
| S3 the sort of types is not compiled | holes prevent compilation; `solve` is interactive | |
| L1 unknown is not taken for known | holes record unknown; a part that synthesises the sort of types records unknown; E0400 where a level is required | `test/black/universe-levels.t` |
| C1 a collected level is at least the level of each part | the frames of section 5; a type checked as a type of its own that records no level, or less than its value's universe, is an internal error (`Check.check_sort`); not independent for record types, datatypes, codatatypes and matches (section 5) | not in the suite; planting either bug makes the HOTT library fail to build with the internal error |
| D1, D2 displacement | readback and evaluation of displacements; for a type that synthesises, the second check of C1 compares the level of its universe by synthesis with the level by evaluation | examples in `test/black/universe-levels.t` |
| F1 coherence | the argument in section 8 | transport, lifting and identifications in dimensions 1 to 3, in `test/black/universe-levels.t` |
| F2 no fibrancy at unknown level | a function type at `⊤` and the sort of types have no fibrancy fields, and nothing is displaced to `⊤` (`Norm.eval`, `Value.universe`, `Level.displacement_of`) | |
| The HOTT library behaves as without levels | separate bootstrap per mode | `test/black/hott.t` |

## 11. Limitations and open obligations

- No consistency proof or model is given for the theory with universe levels, with or without higher observational type theory.
- There is no cumulativity under type formers (section 3).
- Displaced datatypes and codatatypes are distinct from each other.  So, for instance, `glue^1` needs a relation into `Type^1`, since there is no cumulativity under type formers, and a bisimulation in `isBisim^1`, so a glue type at the level variable can be used in `Id Type^1` by cumulativity but not rebuilt there with `glue^1`.
- There is one level variable per definition, and no quantification over levels.
- An internal form of implicit type argument is refused with universe levels (E0100).  No syntax produces it today.
- The levels of types containing holes are not inferred (section 7).
