def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def g (x : ?) ≔ refl x

synth g

def r (x : sig ( a : ? )) ≔ x

synth r

def d (x : data [ c. (_ : ?) ]) ≔ x

synth d

def F : (x : ?) → Type ≔ x ↦ Nat

synth F

def m (n : Nat) (x : match n [ zero. ↦ ? | suc. _ ↦ Nat ]) ≔ x

synth m

def p (f : (x : ?) → Nat) ≔ refl f

synth p
