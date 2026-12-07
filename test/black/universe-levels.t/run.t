Universe levels, enforced by the experimental flag -universe-levels.  The HOTT
library is checked when Narya is built, separately with and without universe
levels, and the one checked in the current mode is used.

  $ narya -universe-levels -e 'echo Type'
  Type
    : Type^1
  

In HOTT, a function type into a universe, such as X → Type, is large, and so is
its identity type.  Transport along an identification of such types, and of
their identity types, computes as it does without universe levels.

  $ narya -universe-levels large.ny
  a1 ↦ Type⁽ᵉ⁾ .trr (f0 (A2 .trl a1))
    : A1 → Type
  
  a1 a1′ ↦ Type⁽ᵉ⁾ .liftl a1 .trr (g0 (Type⁽ᵉ⁾ .trl a1) (A2 .trl a1′))
    : (Y : Type) → A1 → Y
  
  a a′ ⤇
  Type⁽ᵉᵉ⁾ (Type⁽ᵉ⁾ .liftl a.0) (Type⁽ᵉ⁾ .liftl a.1)
  .liftl a.2 (ap h0 (Type⁽ᵉ⁾ .liftl a.0) (Id A0 .liftl a′.0))
    (ap h1 (Type⁽ᵉ⁾ .liftl a.1) (Id A0 .liftl a′.1))
  .trr
    (h2 (Type⁽ᵉᵉ⁾ (Type⁽ᵉ⁾ .liftl a.0) (Type⁽ᵉ⁾ .liftl a.1) .trl a.2)
       (A0⁽ᵉᵉ⁾ (Id A0 .liftl a′.0) (Id A0 .liftl a′.1) .trl a′.2))
    : {Y₀ : Type} {Y₁ : Type} (Y₂ : Type⁽ᵉ⁾ Y₀ Y₁) {𝑥₀ : A0} {𝑥₁ : A0}
      (𝑥₂ : Id A0 𝑥₀ 𝑥₁)
      →⁽ᵉ⁾ Y₂ (h0 Y₀ 𝑥₀) (h1 Y₁ 𝑥₁)
  
  {Y₀₀ : Type} {Y₀₁ : Type} {Y₀₂ : Type⁽ᵉ⁾ Y₀₀ Y₀₁} {Y₁₀ : Type} {Y₁₁ : Type}
  {Y₁₂ : Type⁽ᵉ⁾ Y₁₀ Y₁₁} {Y₂₀ : Type⁽ᵉ⁾ Y₀₀ Y₁₀} {Y₂₁ : Type⁽ᵉ⁾ Y₀₁ Y₁₁}
  (Y₂₂ : Type⁽ᵉᵉ⁾ Y₀₂ Y₁₂ Y₂₀ Y₂₁) {𝑥₀₀ : A0} {𝑥₀₁ : A0}
  {𝑥₀₂ : Id A0 𝑥₀₀ 𝑥₀₁} {𝑥₁₀ : A0} {𝑥₁₁ : A0} {𝑥₁₂ : Id A0 𝑥₁₀ 𝑥₁₁}
  {𝑥₂₀ : Id A0 𝑥₀₀ 𝑥₁₀} {𝑥₂₁ : Id A0 𝑥₀₁ 𝑥₁₁} (𝑥₂₂ : A0⁽ᵉᵉ⁾ 𝑥₀₂ 𝑥₁₂ 𝑥₂₀ 𝑥₂₁)
  →⁽ᵉᵉ⁾ Y₂₂ (ap h0 Y₀₂ 𝑥₀₂) (ap h1 Y₁₂ 𝑥₁₂) (h2 Y₂₀ 𝑥₂₀) (h2 Y₂₁ 𝑥₂₁)
    : Type^1
  

  $ rm -f large.nyo
  $ narya large.ny > large.out 2>&1
  $ rm -f large.nyo
  $ narya -universe-levels large.ny 2>&1 | diff large.out -
  24c24
  <   : Type
  ---
  >   : Type^1
  [1]

A function type's fibrancy fields are computed at its own level, but their
types at the level of the universe that it is reached through, so the two can
differ.  Transport and lifting agree all the same, whether the function types
of a family are at the level of their parts (F), at a higher level (G), or
reached through a definition at a higher level (H and L), and so do
identifications between those types.  A glue type belongs to Id Type^1 as well
as to Id Type.  See requirement F1 in docs/universe-levels.md.

  $ narya -universe-levels coherence.ny
  a1 ↦ A2 .trr (f0 (A2 .trl a1))
    : A1 → A1
  
  a1 ↦ A2 .trr (f0 (A2 .trl a1))
    : A1 → A1
  
  a1 ↦ A2 .trr (f0 (A2 .trl a1))
    : A1 → A1
  
  a1 ↦ A2 .trr (f0 (A2 .trl a1))
    : A1 → A1
  

There is no cumulativity under type formers, though, so glue^1, which expects a
relation into Type^1, doesn't accept one into Type.

  $ narya -universe-levels -e 'axiom A0 : Type' -e 'axiom A1 : Type' -e 'axiom R : A0 → A1 → Type' -e 'axiom Rb : isBisim A0 A1 R' -e 'def g2 : Id Type^1 A0 A1 ≔ glue^1 A0 A1 R Rb'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def g2 : Id Type^1 A0 A1 ≔ glue^1 A0 A1 R Rb
     ^ term synthesized type
         A0 → A1 → Type
       but is being checked against type
         A0 → A1 → Type^1
       unequal head head head terms:
         Type
       does not equal
         Type^1
  
  [1]

In two and three dimensions, transport in a function type goes through the
field id of the fibrancy of the lower-dimensional one, which can't be used
directly.  It agrees as well.

  $ narya -universe-levels coherence2.ny
  B22 (A22 (A02 .liftl a01) (A12 .liftl a11) .liftl a21)
      (f02 (A02 .liftl a01)) (f12 (A12 .liftl a11))
    .trr (f20 (A22 (A02 .liftl a01) (A12 .liftl a11) .trl a21))
    : B21 a21 (f01 a01) (f11 a11)
  
  B22 (A22 (A02 .liftl a01) (A12 .liftl a11) .liftl a21)
      (f02 (A02 .liftl a01)) (f12 (A12 .liftl a11))
    .trr (f20 (A22 (A02 .liftl a01) (A12 .liftl a11) .trl a21))
    : B21 a21 (f01 a01) (f11 a11)
  
  B22 (A22 (A02 .liftl a01) (A12 .liftl a11) .liftl a21)
      (f02 (A02 .liftl a01)) (f12 (A12 .liftl a11))
    .trr (f20 (A22 (A02 .liftl a01) (A12 .liftl a11) .trl a21))
    : B21 a21 (f01 a01) (f11 a11)
  

  $ narya -universe-levels coherence3.ny
  B222
      (A222 (A022 (A002 .liftl a001) (A012 .liftl a011) .liftl a021)
           (A122 (A102 .liftl a101) (A112 .liftl a111) .liftl a121)
           (A202 (A002 .liftl a001) (A102 .liftl a101) .liftl a201)
           (A212 (A012 .liftl a011) (A112 .liftl a111) .liftl a211)
       .liftl a221)
      (f022 (A022 (A002 .liftl a001) (A012 .liftl a011) .liftl a021))
      (f122 (A122 (A102 .liftl a101) (A112 .liftl a111) .liftl a121))
      (f202 (A202 (A002 .liftl a001) (A102 .liftl a101) .liftl a201))
      (f212 (A212 (A012 .liftl a011) (A112 .liftl a111) .liftl a211))
    .trr
      (f220
         (A222 (A022 (A002 .liftl a001) (A012 .liftl a011) .liftl a021)
              (A122 (A102 .liftl a101) (A112 .liftl a111) .liftl a121)
              (A202 (A002 .liftl a001) (A102 .liftl a101) .liftl a201)
              (A212 (A012 .liftl a011) (A112 .liftl a111) .liftl a211)
          .trl a221))
    : B221 a221 (f021 a021) (f121 a121) (f201 a201) (f211 a211)
  

Most of the tests below use -parametric, where there are no fibrancy fields.

With the flag, a caret followed immediately by a numeral raises the universe
level of the term before it.  Shifts compose, and combine with superscripts.
A universe belongs to the universe one level up.

  $ narya -parametric -universe-levels -e 'echo Type^1'
  Type^1
    : Type^2
  

  $ narya -parametric -universe-levels -e 'echo Type^0'
  Type
    : Type^1
  

  $ narya -parametric -universe-levels -e 'echo Type^1^2'
  Type^3
    : Type^4
  

  $ narya -parametric -universe-levels -e 'echo Type^1⁽ᵉ⁾'
  Type^1⁽ᵉ⁾
    : Type^2⁽ᵉ⁾ Type^1 Type^1
  

A universe is contained in every universe at a higher level.  A function type
belongs to the universe at the larger of the levels of its domain and
codomain, and the types of definitions, parameters and variables can be at any
level.  A function type checked against a universe has its domain and codomain
checked against that universe, so a record type or datatype declared in one of
them, as in RecDom, DataCod and BigRec, is declared at that level.

  $ narya -parametric -universe-levels -v levels.ny
   ￫ info[I0000]
   ￮ constant id defined
  
   ￫ info[I0000]
   ￮ constant T defined
  
   ￫ info[I0000]
   ￮ constant T' defined
  
   ￫ info[I0000]
   ￮ constant P defined
  
   ￫ info[I0000]
   ￮ constant lift defined
  
   ￫ info[I0000]
   ￮ constant idT defined
  
   ￫ info[I0000]
   ￮ constant large defined
  
   ￫ info[I0000]
   ￮ constant use_large defined
  
   ￫ info[I0000]
   ￮ constant corr defined
  
   ￫ info[I0000]
   ￮ constant r defined
  
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant Σ defined
  
   ￫ info[I0000]
   ￮ constant two defined
  
   ￫ info[I0000]
   ￮ constant U2 defined
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/levels.ny
   29 | def RecDom : Type ≔ (x : sig ( n : Nat )) → Nat
      ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant RecDom defined
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/levels.ny
   31 | def DataCod : Type ≔ Nat → data [ c. ]
      ^ data encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant DataCod defined
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/levels.ny
   33 | def BigRec : Type^1 ≔ (x : sig ( A : Type )) → Nat
      ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant BigRec defined
  

  $ narya -parametric -universe-levels levels.ny -e "synth T'"
  T'
    : Type^1
  

A universe does not belong to itself, nor does anything that contains it.
Here the error is in the field of the record type, which is declared at the
level of the function type.

  $ narya -parametric -universe-levels levels.ny -e 'def Bad : Type ≔ (x : sig ( A : Type )) → Nat'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Bad : Type ≔ (x : sig ( A : Type )) → Nat
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]


  $ narya -parametric -universe-levels -e 'def Bad : Type ≔ Type'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Bad : Type ≔ Type
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def Bad (A : Type) : Type ≔ A → Type'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Bad (A : Type) : Type ≔ A → Type
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def Bad (A B : Type) : Type ≔ Id Type A B'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Bad (A B : Type) : Type ≔ Id Type A B
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def Bad : Type^1 ≔ Type^1'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Bad : Type^1 ≔ Type^1
     ^ term synthesized type
         Type^2
       but is being checked against type
         Type^1
       unequal head terms:
         Type^2
       does not equal
         Type^1
  
  [1]

The fields of a datatype, record type or codatatype, and the arguments of its
constructors, must belong to the universe the type is declared in.

  $ narya -parametric -universe-levels -v fields.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant Box1 defined
  
   ￫ info[I0000]
   ￮ constant S1 defined
  
   ￫ info[I0000]
   ￮ constant C1 defined
  
   ￫ info[I0000]
   ￮ constant Vec defined
  
   ￫ info[I0000]
   ￮ constant BigVec defined
  
   ￫ info[I0000]
   ￮ constant pt defined
  

  $ narya -parametric -universe-levels -e 'def Box : Type ≔ data [ box. (X : Type) ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def Box : Type ≔ data [ box. (X : Type) ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def S : Type ≔ sig (X : Type)'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def S : Type ≔ sig (X : Type)
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def C : Type ≔ codata [ x .out : Type ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def C : Type ≔ codata [ x .out : Type ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels -e 'def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]' -e 'def V : Nat → Type ≔ data [ v. (X : Type) : V zero. ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def V : Nat → Type ≔ data [ v. (X : Type) : V zero. ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

A constant followed by a caret and a numeral is displaced: every level in its
definition is raised by that numeral, including the levels of the constants it
uses.  A displaced constant computes like the original, but a displaced
datatype is a different type from the original.

  $ narya -parametric -universe-levels -v displace.ny
   ￫ info[I0000]
   ￮ constant id defined
  
   ￫ info[I0000]
   ￮ constant T defined
  
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant List defined
  
   ￫ info[I0000]
   ￮ constant length defined
  
   ￫ info[I0000]
   ￮ constant Pow defined
  
   ￫ info[I0000]
   ￮ constant idT defined
  
   ￫ info[I0000]
   ￮ constant T1 defined
  
   ￫ info[I0000]
   ￮ constant T2 defined
  
   ￫ info[I0000]
   ￮ constant T1_is_Type1 defined
  
   ￫ info[I0000]
   ￮ constant types defined
  
   ￫ info[I0000]
   ￮ constant two defined
  
   ￫ info[I0000]
   ￮ constant pred defined
  
   ￫ info[I0000]
   ￮ constant same defined
  

  $ narya -parametric -universe-levels displace.ny -e 'synth id^1' -e 'synth Pow^1' -e 'echo two' -e 'synth T^1^1'
  id^1
    : (A : Type^1) (a : A) → A
  
  Pow^1
    : (A : Type^1) → Type^2
  
  2
    : Nat^1
  
  T^2
    : Type^3
  

  $ narya -parametric -universe-levels displace.ny -e 'def bad (n : Nat^1) : Nat ≔ n'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def bad (n : Nat^1) : Nat ≔ n
     ^ term synthesized type
         Nat^1
       but is being checked against type
         Nat
       unequal head terms:
         Nat^1
       does not equal
         Nat
  
  [1]

  $ narya -parametric -universe-levels displace.ny -e 'def bad : List Type ≔ nil.'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def bad : List Type ≔ nil.
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

A datatype cannot contain its own displacement, which belongs to a higher
universe.

  $ narya -parametric -universe-levels -e 'def D : Type ≔ data [ c. (x : D^1) ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def D : Type ≔ data [ c. (x : D^1) ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

A displaced constant stays displaced when its value is read back and evaluated
again, as matching does.  In metas.ny, the type of the argument of box. is a
match outside a case tree, which becomes a metavariable: in Box^1 b, that
argument belongs to the metavariable displaced by 1.

  $ narya -parametric -universe-levels -v metas.ny
   ￫ info[I0000]
   ￮ constant Bool defined
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/metas.ny
   5 | | box. (x : match b [ true. ↦ Type | false. ↦ Type ]) ]
     ^ match encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant Box defined
  
   ￫ info[I0000]
   ￮ constant R defined
  
   ￫ info[I0000]
   ￮ constant keep defined
  
   ￫ info[I0000]
   ￮ constant raise defined
  
   ￫ info[I0001]
   ￮ axiom b0 assumed
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/metas.ny
   19 | | box. (x : match b0 [ true. ↦ Type | false. ↦ Type ]) ]
      ^ match encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant BoxT defined
  

After matching on b, the first goal shows the type of x, read back and
evaluated again with b replaced by true.: it is Type^1, not Type.  Before
matching on b, the type of x is the metavariable, displayed as its definition
inside a let-only that records the displacement, so its universes are
displayed displaced.  In the last goal, x and z belong to the same
metavariable, at different displacements.

  $ narya -parametric -universe-levels -v goals.ny
   ￫ info[I0004]
   ￮ file loaded: $TESTCASE_ROOT/metas.ny (compiled)
  
   ￫ info[I0000]
   ￮ constant goal defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     b ≔ true. : Bool^1
     x : Type^1
     bx ≔ box. x : Box^1 true.
     ----------------------------------------------------------------------
     Type^1
  
   ￫ info[I0000]
   ￮ constant goal_before defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     b : Bool^1
     x : let only b ≔ ⋯ in
         (match #(gen) b [ false. ↦ Type^1 | true. ↦ Type^1 ] : Type^2)
     bx ≔ box. x : Box^1 b
     ----------------------------------------------------------------------
     Type^1
  
   ￫ info[I0000]
   ￮ constant goal_T defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     x : match #(gen) b0^1 [ false. ↦ Type^1 | true. ↦ Type^1 ]
     bx ≔ box. x : BoxT^1
     z : match #(gen) b0 [ false. ↦ Type | true. ↦ Type ]
     y ≔ box. z : BoxT
     ----------------------------------------------------------------------
     Type^1
  
   ￫ error[E3002]
   ￮ file goals.ny contains open holes
  
  [1]

The about command shows where a case tree is stuck, as a let-only.  For a
displaced constant, its clauses and body are displayed with the displacement.

  $ narya -parametric -universe-levels metas.ny -e 'axiom c : Bool^2' -e 'about R^1 c'
  let only b : Bool^2 ≔ c in
  (match b [ false. ↦ Type^2 | true. ↦ Type^2 ] : Type^3)
    : Type^3
  

So the argument of box. in Box^1 true. cannot be returned as an element of
Type, nor put in Box true., whether or not the metavariable depends on a
variable.  A displaced metavariable is a different type from the undisplaced
one, so unlike Box true., BoxT cannot be raised to BoxT^1 either.

  $ narya -parametric -universe-levels metas.ny -e 'def lose (bx : Box^1 true.) : Type ≔ match bx [ box. x ↦ x ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def lose (bx : Box^1 true.) : Type ≔ match bx [ box. x ↦ x ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels metas.ny -e 'def lower (bx : Box^1 true.) : Box true. ≔ match bx [ box. x ↦ box. x ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def lower (bx : Box^1 true.) : Box true. ≔ match bx [ box. x ↦ box. x ]
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

  $ narya -parametric -universe-levels metas.ny -e 'def lower (bx : BoxT^1) : BoxT ≔ match bx [ box. x ↦ box. x ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def lower (bx : BoxT^1) : BoxT ≔ match bx [ box. x ↦ box. x ]
     ^ term synthesized type
         match #(gen) b0^1 [ false. ↦ Type^1 | true. ↦ Type^1 ]
       but is being checked against type
         match #(gen) b0 [ false. ↦ Type | true. ↦ Type ]
       unequal head terms:
         match #(gen) b0^1 [ false. ↦ Type^1 | true. ↦ Type^1 ]
       does not equal
         match #(gen) b0 [ false. ↦ Type | true. ↦ Type ]
  
  [1]

  $ narya -parametric -universe-levels metas.ny -e 'def raise (bx : BoxT) : BoxT^1 ≔ match bx [ box. x ↦ box. x ]'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def raise (bx : BoxT) : BoxT^1 ≔ match bx [ box. x ↦ box. x ]
     ^ term synthesized type
         match #(gen) b0 [ false. ↦ Type | true. ↦ Type ]
       but is being checked against type
         match #(gen) b0^1 [ false. ↦ Type^1 | true. ↦ Type^1 ]
       unequal head terms:
         match #(gen) b0 [ false. ↦ Type | true. ↦ Type ]
       does not equal
         match #(gen) b0^1 [ false. ↦ Type^1 | true. ↦ Type^1 ]
  
  [1]

Only a universe or a constant can be displaced.

  $ narya -parametric -universe-levels -e 'def bad (A : Type) : Type ≔ A^1'
   ￫ error[E0200]
   ￭ command-line exec string
   1 | def bad (A : Type) : Type ≔ A^1
     ^ parse error: only a universe or a constant can be displaced
  
  [1]

Where any type is allowed, as in the type of a variable or constant, Narya
checks that a term is a type by checking it against a universe at an internal
top level, which contains every universe.  Users cannot write that universe,
and something that is not a type is reported as such, without mentioning it.
That includes terms that can never be types, and the body of a match motive.

  $ narya -parametric -universe-levels -e 'def bad (A : Type) (a : A) : a ≔ a'
   ￫ error[E0406]
   ￭ command-line exec string
   1 | def bad (A : Type) (a : A) : a ≔ a
     ^ expected a type, got a term of type A
  
  [1]

  $ narya -parametric -universe-levels -e 'def bad (F : x ↦ x) : Type ≔ F'
   ￫ error[E0406]
   ￭ command-line exec string
   1 | def bad (F : x ↦ x) : Type ≔ F
     ^ expected a type, got an abstraction
  
  [1]

  $ narya -parametric -universe-levels -e 'def bad (t : (a ≔ Type)) : Type^1 ≔ Type'
   ￫ error[E0406]
   ￭ command-line exec string
   1 | def bad (t : (a ≔ Type)) : Type^1 ≔ Type
     ^ expected a type, got a tuple
  
  [1]

  $ narya -parametric -universe-levels levels.ny -e 'def bad (n : zero.) : Type^1 ≔ Type'
   ￫ error[E0406]
   ￭ command-line exec string
   1 | def bad (n : zero.) : Type^1 ≔ Type
     ^ expected a type, got a constructor
  
  [1]

  $ narya -parametric -universe-levels levels.ny -e 'def bad (n : Nat) : Nat ≔ match n return x ↦ (y : Nat) → y [ zero. ↦ zero. | suc. _ ↦ zero. ]'
   ￫ error[E0406]
   ￭ command-line exec string
   1 | def bad (n : Nat) : Nat ≔ match n return x ↦ (y : Nat) → y [ zero. ↦ zero. | suc. _ ↦ zero. ]
     ^ expected a type, got a term of type Nat
  
  [1]

A record type, datatype or match where any type is allowed belongs to the
universe at the largest of the levels of its parts, the branches of a match
included.  So a function type that has one as its domain synthesizes that
universe, which is also what a compiled file records.

  $ narya -parametric -universe-levels formation.ny

  $ narya -parametric -universe-levels -v -e 'import "levels" import "formation" synth Small synth Rec synth Dat synth Mat def Bad : Type ≔ Rec'
   ￫ info[I0004]
   ￮ file loaded: $TESTCASE_ROOT/levels.ny (compiled)
  
   ￫ info[I0004]
   ￮ file loaded: $TESTCASE_ROOT/formation.ny (compiled)
  
  Small
    : Type
  
  Rec
    : Type^1
  
  Dat
    : Type^1
  
  Mat
    : (n : Nat) → Type^1
  
   ￫ error[E0401]
   ￭ command-line exec string
   1 | import "levels" import "formation" synth Small synth Rec synth Dat synth Mat def Bad : Type ≔ Rec
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

Likewise, a hole where any type is allowed has the goal "a type": its
solution can be a type of any level.  Until it is solved, it has no level, so a
function type that has one as its domain doesn't synthesize.

  $ narya -parametric -universe-levels -e 'def Bad ≔ (x : ?) → Type'
   ￫ error[E0400]
   ￭ command-line exec string
   1 | def Bad ≔ (x : ?) → Type
     ^ non-synthesizing term in synthesizing position (function type whose universe depends on a hole)
  
  [1]

  $ narya -parametric -universe-levels -v -e 'def f (A : Type) (X : ?) : ? ≔ ?'
   ￫ info[I0000]
   ￮ constant f defined, containing 3 holes
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     A : Type
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     A : Type
     X : ?0
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     A : Type
     X : ?0
     ----------------------------------------------------------------------
     ?1
  
   ￫ error[E3002]
   ￮ command-line exec string contains open holes
  
  [1]

Narya prints a level as it was written, apart from whitespace.

  $ cat >fmt.ny <<'EOF2'
  > def T : Type^2 ≔ Type   ^1   → Type
  > 
  > def U : Type^3 ≔ Type^1^1
  > 
  > def V : Type^3 ≔ T   ^1
  > EOF2
  $ narya -parametric -universe-levels fmt.ny
  $ cat fmt.ny
  def T : Type^2 ≔ Type^1 → Type
  
  def U : Type^3 ≔ Type^1^1
  
  def V : Type^3 ≔ T^1

A compiled file records whether universe levels were enforced, and it is
checked again if that has changed.

  $ cat >plain.ny <<'EOF2'
  > def id (A : Type) (a : A) : A ≔ a
  > EOF2
  $ narya -parametric -universe-levels plain.ny
  $ narya -parametric -e 'import "plain"'
   ￫ warning[W2303]
   ￮ file '$TESTCASE_ROOT/plain.ny' was compiled with incompatible flags -parametric -arity 2 -direction e,refl,Id,ap -internal -universe-levels, recompiling
  

Without the flag, level shifts are parsed and checked to be well-formed in
the same way, and then erased: every universe is the same, and so is every
displacement of a constant.  So the same files can be checked in both modes.

  $ narya -e 'echo Type^1'
  Type
    : Type
  

  $ narya -e 'axiom A : Type echo A^1 echo Type^1^2⁽ᵉ⁾'
  A
    : Type
  
  Type⁽ᵉ⁾
    : Type⁽ᵉ⁾ Type Type
  

  $ narya -e 'def f (x : Type) : Type ≔ x^1'
   ￫ error[E0200]
   ￭ command-line exec string
   1 | def f (x : Type) : Type ≔ x^1
     ^ parse error: only a universe or a constant can be displaced
  
  [1]

  $ narya -e 'echo Type^99999999999999999999'
   ￫ error[E0200]
   ￭ command-line exec string
   1 | echo Type^99999999999999999999
     ^ parse error: level shift too large
  
  [1]

Formatting keeps them, so a file formatted without the flag can still be
checked with it.

  $ cat >fmt2.ny <<'EOF2'
  > def T : Type^2 ≔ Type   ^1   → Type
  > 
  > def V : Type^3 ≔ T   ^1
  > EOF2
  $ narya fmt2.ny
  $ cat fmt2.ny
  def T : Type^2 ≔ Type^1 → Type
  
  def V : Type^3 ≔ T^1
  $ narya -parametric -universe-levels fmt2.ny

An explicit motive of a match is checked as a family of types: a dependent
motive, one over the indices of an indexed datatype, one that is a match or a
record type producing a type, large ones, and ones over the boundary of an
identification and of a square, which bind a cube of variables.  They check
in both modes, with the same results.

  $ narya -parametric -universe-levels motives.ny
  pair
    : (n : Nat)
      → let only n, x ≔ ⋯ in (sig #(gen) ( fst : P x, snd : Nat ) : Type)
  
  head
    : (v : Vec Bool 1) → Bool
  
  $ narya -parametric motives.ny > plain.out
  $ narya -parametric -universe-levels motives.ny | diff plain.out -

A hole as a motive is a hole for a type.

  $ narya -parametric -universe-levels -v motive_hole.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant h defined, containing 3 holes
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     n : Nat
     𝑥 : Nat (not in scope)
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     n : Nat
     ----------------------------------------------------------------------
     let only ⋯ in ?0
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     n : Nat
     𝑥 : Nat (not in scope)
     ----------------------------------------------------------------------
     let only ⋯ in ?0
  
   ￫ error[E3002]
   ￮ file motive_hole.ny contains open holes
  
  [1]

A match outside a case tree is a metavariable of its own, so the motive here
differs from the type of the definition.  The error ascribes the stuck match in
the motive with its type: the universe at the level of its branches, the same
in both modes.

  $ narya -parametric motive_mismatch.ny
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/motive_mismatch.ny
   7 |   ≔ match n return x ↦ match x [ zero. ↦ Bool | suc. _ ↦ Nat ] [ zero. ↦ true. | suc. k ↦ k ]
     ^ term synthesized type
         let only n, x ≔ ⋯ in (match #(gen) x [ suc. 𝑥 ↦ Nat | zero. ↦ Bool ] : Type)
       but is being checked against type
         match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ Bool ]
       unequal head metavariables:
         by_match.__match.F0.1
       does not equal
         by_match.__match.F0.0
  
  [1]
  $ narya -parametric -universe-levels motive_mismatch.ny
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/motive_mismatch.ny
   7 |   ≔ match n return x ↦ match x [ zero. ↦ Bool | suc. _ ↦ Nat ] [ zero. ↦ true. | suc. k ↦ k ]
     ^ term synthesized type
         let only n, x ≔ ⋯ in (match #(gen) x [ suc. 𝑥 ↦ Nat | zero. ↦ Bool ] : Type)
       but is being checked against type
         match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ Bool ]
       unequal head metavariables:
         by_match.__match.F0.1
       does not equal
         by_match.__match.F0.0
  
  [1]

With universe levels, a motive must bind all its arguments, since its body is
checked as a type; without them, it can be any function into Type.

  $ narya -parametric motive_short.ny
  $ narya -parametric -universe-levels motive_short.ny
   ￫ error[E1310]
   ￭ $TESTCASE_ROOT/motive_short.ny
   10 |   ≔ match v return m ↦ Q m [
      ^ wrong number of arguments for match motive: should be 2
  
  [1]

A hole for a type is solved by a type of any level.  Its solution is checked
as a type.

  $ narya -parametric -universe-levels -v -fake-interact solve_type.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant f defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0000]
   ￮ constant g defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     A : Type
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0000]
   ￮ constant h defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     ----------------------------------------------------------------------
     a type
  
   ￫ error[E0406]
   ￭ solve_type.ny
   13 | solve 2 ≔ zero.
      ^ expected a type, got a constructor
  
  f
    : (x : Nat) → Type
  
  g
    : (A : Type) (x : Type) → Type
  

Splitting a hole for a type is refused, as without universe levels, so split
never generates source containing the universe of unknown level.

  $ narya -parametric -fake-interact split_type.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant f defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     ----------------------------------------------------------------------
     Type
  
   ￫ error[I3005]
   ￮ invalid split: goal belongs to a universe
  

  $ narya -parametric -universe-levels -fake-interact split_type.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ info[I0000]
   ￮ constant f defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     ----------------------------------------------------------------------
     a type
  
   ￫ error[I3005]
   ￮ invalid split: goal belongs to a universe
  

Types containing holes for types: reflexivity over a hole, and a record type,
a datatype, a function type and a match containing one.  Their levels are
unknown until the holes are solved, and they check in both modes, with the
same results.

  $ narya -parametric hole_types.ny > holes-plain.out
   ￫ error[E3002]
   ￮ file hole_types.ny contains open holes
  
  [1]
  $ narya -parametric -universe-levels hole_types.ny | diff holes-plain.out -
   ￫ error[E3002]
   ￮ file hole_types.ny contains open holes
  

A record type or a match containing a hole for a type has as its type a
universe of unknown level, which users cannot write, so where such a type is
displayed with its type, it is displayed without one.  Without universe
levels, its type is Type.  A constant whose type has an unknown level can be
displaced, which leaves that level unknown, although the display doesn't show
it.

  $ narya -parametric -fake-interact unknown_level.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   3 | def r (x : sig ( a : ? )) : sig ( b : ? ) ≔ ?
     ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   3 | def r (x : sig ( a : ? )) : sig ( b : ? ) ≔ ?
     ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant r defined, containing 3 holes
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     ----------------------------------------------------------------------
     Type
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     x : sig #(gen) ( a : ?0 )
     ----------------------------------------------------------------------
     Type
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     x : sig #(gen) ( a : ?0 )
     ----------------------------------------------------------------------
     sig #(gen) (
       b : ?1 )
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0005]
   ￮ hole solved
  
  r (a ≔ 0)
    : let only x ≔ ⋯ in (sig #(gen) ( b : ?1 ) : Type)
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   13 | def m (k n : Nat) : match n [ zero. ↦ ? | suc. _ ↦ Nat ] ≔ ?
      ^ match encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant m defined, containing 2 holes
  
   ￫ info[I3003]
   ￮ hole ?3:
     
     k : Nat
     n ≔ 0 : Nat
     ----------------------------------------------------------------------
     Type
  
   ￫ info[I3003]
   ￮ hole ?4:
     
     k : Nat
     n : Nat
     ----------------------------------------------------------------------
     match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ ?3 ]
  
   ￫ info[I0005]
   ￮ hole solved
  
  m 0
    : (n : Nat)
      → let only k, n ≔ ⋯ in
        (match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ ?3 ] : Type)
  
   ￫ info[I0000]
   ￮ constant F defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?5:
     
     ----------------------------------------------------------------------
     Type
  
  F
    : (x : ?5) → Type
  
  $ narya -parametric -universe-levels -fake-interact unknown_level.ny
   ￫ info[I0000]
   ￮ constant Nat defined
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   3 | def r (x : sig ( a : ? )) : sig ( b : ? ) ≔ ?
     ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   3 | def r (x : sig ( a : ? )) : sig ( b : ? ) ≔ ?
     ^ sig encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant r defined, containing 3 holes
  
   ￫ info[I3003]
   ￮ hole ?0:
     
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?1:
     
     x : sig #(gen) ( a : ?0 )
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?2:
     
     x : sig #(gen) ( a : ?0 )
     ----------------------------------------------------------------------
     sig #(gen) (
       b : ?1 )
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0005]
   ￮ hole solved
  
   ￫ info[I0005]
   ￮ hole solved
  
  r (a ≔ 0)
    : let only x ≔ ⋯ in sig #(gen) ( b : ?1 )
  
   ￫ hint[H0403]
   ￭ unknown_level.ny
   13 | def m (k n : Nat) : match n [ zero. ↦ ? | suc. _ ↦ Nat ] ≔ ?
      ^ match encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant m defined, containing 2 holes
  
   ￫ info[I3003]
   ￮ hole ?3:
     
     k : Nat
     n ≔ 0 : Nat
     ----------------------------------------------------------------------
     a type
  
   ￫ info[I3003]
   ￮ hole ?4:
     
     k : Nat
     n : Nat
     ----------------------------------------------------------------------
     match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ ?3 ]
  
   ￫ info[I0005]
   ￮ hole solved
  
  m 0
    : (n : Nat)
      → let only k, n ≔ ⋯ in match #(gen) n [ suc. 𝑥 ↦ Nat | zero. ↦ ?3 ]
  
   ￫ info[I0000]
   ￮ constant F defined, containing 1 hole
  
   ￫ info[I3003]
   ￮ hole ?5:
     
     ----------------------------------------------------------------------
     a type
  
  F^1
    : (x : ?5) → Type^1
  
