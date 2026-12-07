Universe levels, enforced by the experimental flag -universe-levels.

With the flag, a caret followed immediately by a numeral raises the universe
level of the term before it.  Shifts compose, and combine with superscripts.
A universe belongs to the universe one level up.

  $ narya -universe-levels -e 'echo Type^1'
  Type^1
    : Type^2
  

  $ narya -universe-levels -e 'echo Type^0'
  Type
    : Type^1
  

  $ narya -universe-levels -e 'echo Type^1^2'
  Type^3
    : Type^4
  

  $ narya -universe-levels -e 'echo Type^1⁽ᵉ⁾'
  Type^1⁽ᵉ⁾
    : Type^2⁽ᵉ⁾ Type^1 Type^1
  

So far only a universe can be raised.

  $ narya -universe-levels -e 'axiom A : Type' -e 'echo A^1'
   ￫ error[E0100]
   ￭ command-line exec string
   1 | echo A^1
     ^ unimplemented: raising the level of anything but a universe
  
  [1]

A universe is contained in every universe at a higher level.  A function type
belongs to the universe at the larger of the levels of its domain and
codomain, and the types of definitions, parameters and variables can be at any
level.

  $ narya -universe-levels -v levels.ny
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
  

  $ narya -universe-levels levels.ny -e "synth T'"
  T'
    : Type^1
  

A universe does not belong to itself, nor does anything that contains it.

  $ narya -universe-levels -e 'def Bad : Type ≔ Type'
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

  $ narya -universe-levels -e 'def Bad (A : Type) : Type ≔ A → Type'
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

  $ narya -universe-levels -e 'def Bad (A B : Type) : Type ≔ Id Type A B'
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

  $ narya -universe-levels -e 'def Bad : Type^1 ≔ Type^1'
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

  $ narya -universe-levels -v fields.ny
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
  

  $ narya -universe-levels -e 'def Box : Type ≔ data [ box. (X : Type) ]'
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

  $ narya -universe-levels -e 'def S : Type ≔ sig (X : Type)'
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

  $ narya -universe-levels -e 'def C : Type ≔ codata [ x .out : Type ]'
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

  $ narya -universe-levels -e 'def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]' -e 'def V : Nat → Type ≔ data [ v. (X : Type) : V zero. ]'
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

Something that is not a type is reported as not belonging to the universe at
the internal top level, which contains every universe and cannot be written.

  $ narya -universe-levels -e 'def bad (A : Type) (a : A) : a ≔ a'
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
  > EOF2
  $ narya -universe-levels fmt.ny
  $ cat fmt.ny
  def T : Type^2 ≔ Type^1 → Type
  
  def U : Type^3 ≔ Type^1^1

Without the flag, a caret is an ordinary operator character, as before.

  $ narya -e 'echo Type^1'
  Type
    : Type
  
   ￫ error[E0200]
   ￭ command-line exec string
   1 | echo Type^1
     ^ parse error: invalid syntax
  
  [1]
