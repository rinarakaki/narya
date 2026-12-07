def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def f (x : ?) : Type ≔ Nat

solve 0 ≔ Nat

def g (A : Type) (x : ?) : Type ≔ A

solve 1 ≔ Type

def h (x : ?) : Type ≔ Nat

solve 2 ≔ zero.

echo f

echo g
