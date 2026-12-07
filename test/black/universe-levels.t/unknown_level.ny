def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def r (x : sig ( a : ? )) : sig ( b : ? ) ≔ ?

solve 0 ≔ Nat

solve 1 ≔ Nat

solve 2 ≔ ( b ≔ x .a )

echo r ( a ≔ zero. )

def m (k n : Nat) : match n [ zero. ↦ ? | suc. _ ↦ Nat ] ≔ ?

solve 3 ≔ Nat

echo m zero.

def F : (x : ?) → Type ≔ x ↦ Nat

synth F^1
