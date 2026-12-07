def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def Vec (A : Type) : Nat → Type ≔ data [
| nil. : Vec A zero.
| cons. (n : Nat) (_ : A) (_ : Vec A n) : Vec A (suc. n) ]

def short (A : Type) (Q : (n : Nat) → Vec A n → Type)
  (q : (n : Nat) (v : Vec A n) → Q n v) (n : Nat) (v : Vec A n)
  : Q n v
  ≔ match v return m ↦ Q m [
| nil. ↦ q zero. nil.
| cons. k a w ↦ q (suc. k) (cons. k a w)]
