Hurkens's simplification of Girard's paradox (TLCA 1995), following its
usual Agda formulation. With a single universe Type : Type, every
definition below type-checks, including loop : bot, so the theory is
inconsistent. Once universe levels are enforced, this file must fail.

  $ narya -v hurkens.ny
   ￫ info[I0000]
   ￮ constant bot defined
  
   ￫ info[I0000]
   ￮ constant neg defined
  
   ￫ info[I0000]
   ￮ constant P defined
  
   ￫ info[I0000]
   ￮ constant U defined
  
   ￫ info[I0000]
   ￮ constant tau defined
  
   ￫ info[I0000]
   ￮ constant sigma defined
  
   ￫ info[I0000]
   ￮ constant Delta defined
  
   ￫ info[I0000]
   ￮ constant Omega defined
  
   ￫ info[I0000]
   ￮ constant D defined
  
   ￫ info[I0000]
   ￮ constant lem1 defined
  
   ￫ info[I0000]
   ￮ constant lem2 defined
  
   ￫ info[I0000]
   ￮ constant lem3 defined
  
   ￫ info[I0000]
   ￮ constant loop defined
  

With -universe-levels it fails.  The rejected definitions are bot, P and U,
each of which puts a universe inside a type that belongs to Type.  As after
any error, Narya goes on checking the rest of the file with the failed
definitions as placeholders, which is why it reports loop as defined; the run
still fails.

  $ narya -parametric -universe-levels -v hurkens.ny
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   1 | def bot : Type ≔ (A : Type) → A
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ info[I0000]
   ￮ constant neg defined
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   5 | def P (A : Type) : Type ≔ A → Type
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   7 | def U : Type ≔ (X : Type) → (P (P X) → X) → P (P X)
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ info[I0000]
   ￮ constant loop defined
  
  [1]

It fails in the same way in higher observational type theory, where the HOTT
library is checked with universe levels too.

  $ narya -universe-levels hurkens.ny
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   1 | def bot : Type ≔ (A : Type) → A
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   5 | def P (A : Type) : Type ≔ A → Type
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   7 | def U : Type ≔ (X : Type) → (P (P X) → X) → P (P X)
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
  [1]

Two other routes to the paradox must be closed as well.  They use
-parametric, where there is no HOTT library, so that it can't hide anything.

A file compiled without -universe-levels must not be loaded with it, or the
paradox can be imported.  Compiled files record the flag, so Narya checks the
file again instead, and rejects it.

  $ narya -parametric hurkens.ny
  $ narya -parametric -universe-levels -v use.ny
   ￫ warning[W2303]
   ￮ file '$TESTCASE_ROOT/hurkens.ny' was compiled with incompatible flags -parametric -arity 2 -direction e,refl,Id,ap -internal, recompiling
  
   ￫ info[I0003]
   ￮ loading file: $TESTCASE_ROOT/hurkens.ny
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   1 | def bot : Type ≔ (A : Type) → A
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ info[I0000]
   ￮ constant neg defined
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   5 | def P (A : Type) : Type ≔ A → Type
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/hurkens.ny
   7 | def U : Type ≔ (X : Type) → (P (P X) → X) → P (P X)
     ^ term synthesized type
         Type^1
       but is being checked against type
         Type
       unequal head terms:
         Type^1
       does not equal
         Type
  
   ￫ info[I0000]
   ￮ constant loop defined
  
   ￫ info[I0004]
   ￮ file loaded: $TESTCASE_ROOT/hurkens.ny (source)
  
   ￫ info[I0000]
   ￮ constant Empty defined
  
  [1]

A displaced constant must stay displaced when its value is read back and
evaluated again, as matching does.  Here a match inside the argument type of a
constructor becomes a metavariable, and the displacement of that metavariable
was lost when matching on a displaced instance of the datatype.  Now it is
kept, so lower is rejected in both branches.  None of the definitions that use
TT as a universe is accepted, and contradiction is not defined.

  $ narya -parametric -universe-levels -v smuggle.ny
   ￫ info[I0000]
   ￮ constant Bool defined
  
   ￫ hint[H0403]
   ￭ $TESTCASE_ROOT/smuggle.ny
   5 | | box. (x : match b [ true. ↦ Type | false. ↦ Type ]) ]
     ^ match encountered outside case tree, wrapping in implicit let-binding
  
   ￫ info[I0000]
   ￮ constant Box defined
  
   ￫ info[I0000]
   ￮ constant R defined
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/smuggle.ny
   11 | | box. x ↦ match b [ true. ↦ x | false. ↦ x ]]
      ^ term synthesized type
          Type^1
        but is being checked against type
          Type
        unequal head terms:
          Type^1
        does not equal
          Type
  
   ￫ error[E0401]
   ￭ $TESTCASE_ROOT/smuggle.ny
   11 | | box. x ↦ match b [ true. ↦ x | false. ↦ x ]]
      ^ term synthesized type
          Type^1
        but is being checked against type
          Type
        unequal head terms:
          Type^1
        does not equal
          Type
  
   ￫ info[I0000]
   ￮ constant TT defined
  
   ￫ info[I0000]
   ￮ constant Empty defined
  
  [1]
