# Universe levels: specification

This describes the type theory that Narya implements with the experimental flag `-universe-levels`, and the requirements that the implementation must meet.  It is a specification for reviewing and guiding the implementation, not user documentation, and not a proof of anything: no model or consistency proof of the theory is given here.

The levels follow Conor McBride's "crude but effective stratification", as implemented by the [mugen](https://github.com/redPRL/mugen) library (see Favonia, Angiuli and Mullanix, "An Order-Theoretic Analysis of Universe Polymorphism", POPL 2023).

## 1. Levels

Each top-level definition is checked at a single implicit *level variable* `i`.  A *level* is `i + n` for a natural number `n`, ordered by `n` (`Level.t`, which only `Level` constructs).

Users write levels relative to the level variable:

- `Type^n` is the universe `U(i + n)`, and `Type` is `Type^0`.
- `c^n` is the constant `c` *displaced* by `n`: every level in its definition raised by `n` (section 6).  So definitions are polymorphic in the level variable, but no definition can quantify over levels.

A universe or a function type records what is known of its level (`Level.universe_level`): a level, or nothing yet, while it depends on a hole for a type (section 7).  An unknown level is not a level, and a universe of unknown level is not a universe of the theory.

## 2. Types

There are three judgements about types:

- `Γ ⊢ A type`: `A` is a type of some level.  Its *level* is the least level `ℓ` such that `A : U(ℓ)`, or *unknown* if `A` contains an unsolved hole for a type (section 7).
- `Γ ⊢ a : A`, for a type `A`.
- `Γ ⊢ (x₁ … xₙ ↦ B) type family over (x₁ : A₁) … (xₙ : Aₙ)`, which holds when `Γ, x₁ : A₁, …, xₙ : Aₙ ⊢ B type`.  This is how the motive of a match is checked (section 3).

Narya checks a term with a *classification* of what it should be: a type, an element of a type, or a family of types (`Check.check_as`).  With universe levels, `A type` is a judgement of its own, not membership in a universe: there is no universe of all types, internal or otherwise.  A term checked as a type is:

- a term that synthesises: it must synthesise a zero-dimensional universe `U(ℓ)`, of any level, and its level is `ℓ`;
- a function type, record type, datatype, codatatype or match: its level is collected from its parts, each checked as a type in turn (sections 4 and 5);
- a hole: a hole for a type, whose level is unknown (section 7);
- a let-binding, or an application of an abstraction to arguments: its body is checked as a type.

Any other form, such as a tuple, a constructor or an abstraction, is not a type (E0406, "expected a type").

Without universe levels, a term is checked as a type by checking it as an element of `Type`, as before (section 9).

## 3. Universes, cumulativity and motives

- **Formation.** `U(ℓ) : U(ℓ + 1)` for every level `ℓ`.
- **Identity types.** The higher-dimensional universes are formed as without levels, at the same level: for `A B : U(ℓ)`, `Id U(ℓ) A B`, written `Type⁽ᵉ⁾ A B` when `ℓ = i`, belongs to `U(ℓ + 1)`, and the identity type of a type in `U(ℓ)` belongs to `U(ℓ)`.
- **Cumulativity.** `U(ℓ)` is a subtype of `U(ℓ′)` when `ℓ ≤ ℓ′`, and so is each of its instantiations, at the same dimension and equal arguments: `Type⁽ᵉ⁾ A B` is a subtype of `Type^1⁽ᵉ⁾ A B`.  There is no subtyping under other type formers: `A → Type` is not a subtype of `A → Type^1`.
- **Equality.** `U(ℓ) ≡ U(ℓ′)` if and only if `ℓ = ℓ′`.

These rules are for known levels.  A universe of unknown level satisfies none of them (section 7).

**Motives.** The explicit motive of a match, `return x₁ … xₙ ↦ B`, is checked as a family of types over the domains of the function type that the motive of the match must have: the indices of the discriminee's datatype and the discriminee, each a cube of variables if the match is higher-dimensional.  So `B` is checked as a type, and the motive must bind all `n` variables, or it is an error (E1310).  The function type's codomain, `Type`, is only a stand-in, which plays no part: only an abstraction is checked as a family, and the body of its last abstraction as a type, so the function type is never the type of a term, and no term is annotated or reported with it.  Any other term checked as a family is an internal error.  Without universe levels, the motive is checked as an element of that function type, as before, so an η-short motive such as `return m ↦ Q m` is accepted there but not with universe levels (section 11).

## 4. Function types

A function type `(x : A) → B` is formed in one of three ways.

- **Checked against a universe `U(ℓ)`:** `A` and `B` are checked against `U(ℓ)`, and the function type records the level `ℓ`.
- **Checked as a type:** `A` and `B` are checked as types, and the function type records the larger of their levels, or an unknown level if either is unknown.
- **Synthesising**, as in `def T ≔ A → B` or `echo A → B`: as when checked as a type, but an unknown level is an error (E0400, "function type whose universe depends on a hole").  It synthesises `U(ℓ)`, where `ℓ` is its level.

A function type with recorded level `ℓ` belongs to `U(ℓ)`, and one with an unknown level to the universe of unknown level.  The recorded level need not be the least one: `def G : Type^1 ≔ A → A` records `i + 1` although `A → A : Type`, and substituting a small type for a variable of type `Type^1` leaves the recorded level of a function type at `i + 1`.

Two function types are equal when their domains and codomains are; their recorded levels are ignored, as cumulativity requires.  The higher-dimensional function types that identity types of function types compute to follow the same rules.

## 5. Other types

- **Declared types.** A record type, datatype or codatatype declared at `Type^n`, or as a family ending in `Type^n`, has its field types, constructor argument types and indices checked against `U(i + n)`.
- **Anonymous types.** A record type, datatype, codatatype or match checked as a type has the larger of the levels of its parts, each checked as a type, or an unknown level if one of them has one.
- **Parameters.** The parameters of a definition are checked as types, and the definition's type is the function type over them, at the larger of their levels and the level of its result type.
- **Recording levels.** The levels of the parts of a type checked as a type are collected while checking it, in a stack of frames (`lib/core/formation.ml`): each part records its level in the innermost frame, a part that synthesises a universe records that universe's level, and a hole records an unknown level.  The domains and codomain of a function type, the types of the fields of a record type or codatatype and the types of the arguments of a constructor are each checked as a type of their own, in a frame of their own, whose level is then recorded in the frame of the type they are part of.

Requirement:

- **C1.** The level collected for a type is at least the level of each of its parts.  A part whose level is missed would give the type too small a universe, so a missed part must be an error, not a smaller level.  Every way of checking a term as a type either fails or records a level, so a type checked as a type of its own that records none is an internal error.  So is one whose collected level is below the level of the universe that its value belongs to, which for a type that synthesises is the same level computed a second time, by evaluation rather than by synthesis.

These checks are not independent for every type former.  For a record type, datatype, codatatype or match, the universe that its value belongs to is the collected level itself, so the second check is circular there.  What is checked independently is that each type of a field or of a constructor argument is checked as a type of its own, with both checks.  The branches of a match that produces a type are covered only by the argument that every way of checking records a level.  A fully independent check would compute levels from checked terms in a separate pass, and there is none.

## 6. Displacement

An evaluation environment carries a displacement `k`, a natural number.  Evaluating at displacement `k`:

- `Type^n` gives `U(i + n + k)`;
- a reference to `c^n` gives `c` displaced by `n + k`;
- a function type recorded at `ℓ` is recorded at `ℓ + k`, and an unknown level stays unknown.

The value of `c^k` for a definition `c` is its body evaluated at displacement `k`.  An axiom, datatype or codatatype `c` displaced by `k` is a different head from `c` displaced by `m` when `k ≠ m`, so `Nat^1 ≢ Nat`.  Metavariables carry the displacement of the environment that they are evaluated in, including through readback.

Requirements:

- **D1.** Reading a value back and evaluating the result gives the same value, displacements included.
- **D2.** Evaluating a term at displacement `k` agrees with raising every level in it by `k`.

## 7. Holes and unknown levels

- A hole checked against a universe `U(ℓ)` is a metavariable of type `U(ℓ)`, whose level is known.
- A hole checked as a type, such as `?` in a parameter `(x : ?)` or in a motive `return _ ↦ ?`, is a *hole for a type*.  Its goal is displayed as "a type", and its solution is checked as a type, of any level.  Until it is solved, its level is unknown: it is a metavariable whose type is the universe of unknown level, and the level of any type containing it is unknown.
- A type of unknown level is allowed only where a term is checked as a type.  Where a level is required, as for a synthesising function type, it is an error (E0400).
- A term whose type is an unsolved hole is not a type until the hole is solved (E0406).
- Solving a hole does not revisit the levels recorded as unknown while it was open.

An unknown level is an incomplete representation, not a level of the theory, and the universe of unknown level is an incomplete representation of the universe that a type containing a hole belongs to, not an additional universe.  The same representation stands for the levels of different holes, so it must never establish anything.  It is only ever the type of a hole for a type; of a function type, record type, datatype, codatatype or match containing one; and, while a record type, datatype, codatatype or match checked as a type is being checked, of the metavariable that holds it and of the references to it in its own definition, such as the self variable of a codatatype, since its level is not known until all its parts have been checked.

Requirements:

- **L1.** An unknown level is never treated as a known one.  In particular, a part of a type that synthesises a universe of unknown level records an unknown level, not the least one.
- **U1. Writing.** Users cannot write an unknown level.
- **U2. Successor.** An unknown level has no successor, so the universe of unknown level has no type: asking for one is an internal error.
- **U3. Displacement.** A displacement leaves an unknown level unknown.
- **U4. Equality.** A universe of unknown level is equal to no universe: not to one of known level, not to another of unknown level, and not even to itself as one physically shared value, since sharing shows only that the value was constructed once, nothing about the level it stands for.  This is about universes, not about the types of unknown level that belong to them: a type of unknown level that is not a universe, such as a hole for a type or a function type with such a domain, is equal to itself, as one value or as two values of the same term, so a term is equal to itself, as in `refl x` for `x : ?`.  Universes of known levels are equal when their levels are (section 3).
- **U5. Cumulativity.** A universe of unknown level is a subtype of no universe, not even of itself, and no universe is a subtype of it.
- **U6. Higher dimensions.** The higher-dimensional universes and their instantiations are formed at an unknown level as at a known one, so `refl x` for `x : ?` has a type.
- **U7. Fibrancy.** A type of unknown level has no fibrancy fields (F2, section 8).
- **U8. Compilation.** A compiled file contains no unknown levels.  A file with holes is not compiled, and holes are solved only interactively, when nothing is compiled (`solve` in a file is an internal error, upstream too), but the levels recorded as unknown are not revisited, so this is checked: before a file is compiled, and when a compiled file is loaded, an unknown level in it is an internal error.
- **U9. Display.** Error messages and goals don't show the universe of unknown level.  The goal of a hole for a type is displayed as "a type", and a type of unknown level is displayed without its type where it would otherwise be ascribed with it.  Elsewhere, as in debugging output, the universe of unknown level is displayed as `Type^?`, which users cannot write; no test displays it.  It is not part of the source that Narya generates: reformatting prints the source as parsed, `solve` prints the solution given, and `split` refuses a hole for a type, as without universe levels.  A family of types is not displayed with a type (section 3).

## 8. Fibrancy

In higher observational type theory, the identifications between types, the elements of `Id U(ℓ) A B`, have the fields `trr`, `liftr`, `trl`, `liftl` and `id` of `isFibrant`.  For `refl A`, these are the fibrancy structure of `A`:

- For a function type recorded at `ℓ`, they are computed by the library's `fib_pi`, evaluated at the displacement `ℓ` (`lib/core/norm.ml`).
- A universe has none, at any level: Narya doesn't yet give universes fibrancy (`Fibrancy.universe`).  The code is there to compute them at the displacement `ℓ` when it does (`lib/core/value.ml`).
- For a glue type, they come from the bisimulation supplied to `glue`.
- The type of a field is computed at the level of the universe through which the type is reached (`tyof_field` in `lib/core/norm.ml`).
- The HOTT library is checked twice when Narya is built, with and without universe levels, giving `hott-levels.nyb` and `hott.nyb`.  Each mode loads its own.

Requirements:

- **F1. Coherence.** The values and types of fibrancy fields may thus be computed at different levels.  Whenever a type is reached through a universe above its recorded level, by cumulativity, or two equal types are recorded at different levels, every field that can be observed, at every dimension, must agree definitionally.
  - The argument: `fib_pi` is defined once and is polymorphic in the level variable.  Displacing it changes only the levels and displaced constants inside the computation, and these are definitions that unfold.
  - What does differ is the hidden codatatype that the structure inhabits: `isFibrant^m A` rather than `isFibrant^n A`.  Copying the fields from one to the other preserves every observable field, coinductively through `id`.
  - This is an argument, not a proof.  A proof would have to cover neutral terms, on which the fields don't compute and are compared as stuck terms; arbitrary substitutions, under which the recorded level of a function type and the universe it is reached through can change independently; and the coinductive structure through `id` in every dimension, of which the tests check dimensions 1 to 3.
- **F2.** A type of unknown level has no fibrancy fields, rather than fields computed at some level: neither a function type nor a universe of unknown level has any, and neither has a type reached through the universe of unknown level.

## 9. Without universe levels

Without `-universe-levels`, every universe belongs to itself (`Type : Type`), as before.  A term is checked as a type by checking it against `Type`, a hole for a type is a hole of type `Type`, and the motive of a match is checked against its function type.  The shifts `Type^n` and `c^n` are parsed and validated in both modes, and erased without universe levels, so a file written for universe levels checks in both modes.  Reformatting keeps them.  So `^` followed directly by digits is a level shift in both modes, and no longer reaches notations, for which `^` is otherwise available as an ASCII symbol: given a notation `x ^ y`, `c^2` for a constant `c` used to mean `c ^ 2`, and now means `c` without universe levels, while for any other term it is a parse error.  Written with spaces, `x ^ 2` is unaffected.  Compiled files record whether they were compiled with universe levels, and are recompiled in the other mode.

## 10. Invariants and their enforcement

| Requirement | Enforced by | Tested in |
| --- | --- | --- |
| Hurkens's paradox, and the known routes to it, fail | the rules above | `test/black/hurkens.t` |
| Types are checked as types, motives as families of types | classifications (`Check.check_as`); E1310 for a motive that doesn't bind all its variables; any other term checked as a family is an internal error, and only elements are annotated with a type | `motives.ny`, `motive_short.ny` and `motive_hole.ny` in `test/black/universe-levels.t`, in both modes; `test/white/type_families.ml` |
| C1 a collected level is at least the level of each part | the frames of section 5; a type checked as a type of its own that records no level, or less than its value's universe, is an internal error (`Check.check_sort`); not independent for record types, datatypes, codatatypes and matches (section 5) | not in the suite; planting either bug makes the HOTT library fail to build with the internal error |
| D1, D2 displacement | readback and evaluation of displacements; for a type that synthesises, the second check of C1 compares the level of its universe by synthesis with the level by evaluation | examples in `test/black/universe-levels.t` |
| L1 unknown is not taken for known | holes for types record unknown; a part that synthesises the universe of unknown level records unknown; E0400 where a level is required | `test/black/universe-levels.t` |
| U1 unknown levels can't be written | the parser has no syntax for them | |
| U2 no successor | `Level.up` takes only known levels; asking for the type of the universe of unknown level is an internal error (`Value.universe_ty`) | `test/white/unknown_levels.ml` |
| U3 displacement keeps unknown | `Level.displace_universe_level` | `test/white/unknown_levels.ml`; `unknown_level.ny` in `test/black/universe-levels.t` displaces a constant whose type has an unknown level, although the display doesn't show the level |
| U4 no equality from unknown | the universe case of `Equal`, and its short cut for physically equal values, which doesn't apply to universes of unknown level (`Equal.physically_equal`); universes of unknown level are not cached (`Value.universe`) | `test/white/unknown_levels.ml`: two universes of unknown level, one with itself, and types of unknown level with themselves |
| U5 no cumulativity from unknown | the universe case of `Subtype`, which otherwise falls back to equality, and U4 | `test/white/unknown_levels.ml` |
| U6 higher dimensions at unknown | formed as at known levels | `hole_types.ny` in `test/black/universe-levels.t` |
| U7, F2 no fibrancy at unknown level | function types of unknown level have no fibrancy fields, and nor has a type reached through the universe of unknown level (`Norm.eval`, `Norm.tyof_field`); universes have none at any level (`Value.universe`) | `test/white/unknown_fibrancy.ml`, with the HOTT library |
| U8 unknown levels are not compiled | holes prevent compilation; before compiling, a file is linked to itself, and linking refuses unknown levels (`Global.to_channel_origin`, `Link`) | `test/white/unknown_levels.ml`: linking refuses a universe and a function type of unknown level, and compiling refuses a constant with one before writing anything; also, planting a bug that stores an unknown level in a function type makes the HOTT library fail to build with the internal error, without universe levels (with them, C1 catches it first) |
| U9 the universe of unknown level isn't displayed | goals of holes for types are "a type"; a let-only doesn't ascribe a type of unknown level (`Unparse`); `split` refuses a hole for a type | `solve_type.ny`, `unknown_level.ny`, `split_type.ny` in `test/black/universe-levels.t` |
| F1 coherence | the argument in section 8 | transport, lifting and identifications in dimensions 1 to 3, in `test/black/universe-levels.t` |
| The HOTT library behaves as without levels | separate bootstrap per mode | `test/black/hott.t` |

## 11. Limitations and open obligations

- No consistency proof or model is given for the theory with universe levels, with or without higher observational type theory.
- There is no cumulativity under type formers (section 3).
- Displaced datatypes and codatatypes are distinct from each other.  So, for instance, `glue^1` needs a relation into `Type^1`, since there is no cumulativity under type formers, and a bisimulation in `isBisim^1`, so a glue type at the level variable can be used in `Id Type^1` by cumulativity but not rebuilt there with `glue^1`.
- There is one level variable per definition, and no quantification over levels.
- The syntax of level shifts is provisional, and it changes the meaning of existing syntax without universe levels: `^` followed directly by digits no longer reaches notations (section 9).
- With universe levels, the explicit motive of a match must bind all its variables, since its body is checked as a type: an η-short motive such as `return m ↦ Q m`, over the indices of a datatype, is refused (E1310), where without universe levels it is accepted (section 3).  This is a limitation of the implementation, not of the theory: `return m ↦ Q m` and `return m v ↦ Q m v` denote the same family, and should be interchangeable.  Lifting it would mean checking a motive that doesn't bind all its variables by synthesising its type, and checking that this is a function type over the remaining domains into a universe of some level.
- A family of types is checked with a function type whose codomain is only a stand-in (section 3).  It should be represented by the telescope of its domains, with no codomain.
- An internal form of implicit type argument is refused with universe levels (E0100).  No syntax produces it today.
- The levels of types containing holes are not inferred, and are not revisited when the holes are solved (section 7).
- Nothing a user can write reaches the requirements U2, U4, U5, U7 and U8 directly, so they are tested by building universes and types of unknown level in white-box tests, not from source.
- Narya doesn't yet give universes fibrancy, at any level, so F1 and F2 concern function types and the types reached through a universe, not universes themselves (section 8).
