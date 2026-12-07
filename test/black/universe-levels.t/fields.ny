def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def Box1 : Type^1 ≔ data [ box. (X : Type) ]

def S1 : Type^1 ≔ sig ( X : Type, x : X )

def C1 : Type^1 ≔ codata [ x .out : Type ]

def Vec (A : Type) : Nat → Type ≔ data [
| nil. : Vec A zero.
| cons. (n : Nat) (x : A) (xs : Vec A n) : Vec A (suc. n) ]

def BigVec : Nat → Type^1 ≔ data [
| nil. : BigVec zero.
| cons. (n : Nat) (X : Type) (xs : BigVec n) : BigVec (suc. n) ]

def pt : S1 ≔ (Nat, zero.)
