Universe levels, enforced by the experimental flag -universe-levels.

With the flag, a caret followed immediately by a numeral raises the universe
level of the term before it.  Shifts compose, and combine with superscripts.

  $ narya -universe-levels -e 'echo Type^1'
  Type^1
    : Type^1
  

  $ narya -universe-levels -e 'echo Type^0'
  Type
    : Type
  

  $ narya -universe-levels -e 'echo Type^1^2'
  Type^3
    : Type^3
  

  $ narya -universe-levels -e 'echo Type^1⁽ᵉ⁾'
  Type^1⁽ᵉ⁾
    : Type^1⁽ᵉ⁾ Type^1 Type^1
  

So far only a universe can be raised.

  $ narya -universe-levels -e 'axiom A : Type' -e 'echo A^1'
   ￫ error[E0100]
   ￭ command-line exec string
   1 | echo A^1
     ^ unimplemented: raising the level of anything but a universe
  
  [1]

Without the flag, a caret is an ordinary operator character, as before.

  $ narya -e 'echo Type^1'
  Type
    : Type
  
   ￫ error[E0200]
   ￭ command-line exec string
   1 | echo Type^1
     ^ parse error: invalid syntax
  
  [1]
