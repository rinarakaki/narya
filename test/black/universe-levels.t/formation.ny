import "levels"

def Small ≔ (x : sig ( m : Nat )) → Nat

def Rec ≔ (x : sig ( A : Type )) → Nat

def Dat ≔ (x : data [ c. (_ : Type) ]) → Nat

def Mat (n : Nat) ≔ (x : match n [ zero. ↦ Nat | suc. _ ↦ Type ]) → Nat
