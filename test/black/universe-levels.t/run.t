Universe levels, enforced by the experimental flag -universe-levels.  For now
the flag requires -parametric: the HOTT library is compiled without universe
levels, so it cannot be trusted with them.

  $ narya -universe-levels -e 'echo Type'
   ￫ error[E0100]
   ￮ unimplemented: universe levels with higher observational type theory (use -parametric)
  
  [1]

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
level.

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
  

  $ narya -parametric -universe-levels levels.ny -e "synth T'"
  T'
    : Type^1
  

A universe does not belong to itself, nor does anything that contains it.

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

Only a universe or a constant can be displaced.

  $ narya -parametric -universe-levels -e 'def bad (A : Type) : Type ≔ A^1'
   ￫ error[E0200]
   ￭ command-line exec string
   1 | def bad (A : Type) : Type ≔ A^1
     ^ parse error: only a universe or a constant can be displaced
  
  [1]

Something that is not a type is reported as not belonging to the universe at
the internal top level, which contains every universe and cannot be written.

  $ narya -parametric -universe-levels -e 'def bad (A : Type) (a : A) : a ≔ a'
   ￫ error[E0401]
   ￭ command-line exec string
   1 | def bad (A : Type) (a : A) : a ≔ a
     ^ term synthesized type
         A
       but is being checked against type
         Type^⊤
       unequal head terms:
         A
       does not equal
         Type^⊤
  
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
  

Without the flag, a caret is an ordinary operator character, as before.

  $ narya -e 'echo Type^1'
  Type
    : Type
  
   ￫ error[E0200]
   ￭ command-line exec string
   1 | echo Type^1
     ^ parse error: invalid syntax
  
  [1]
