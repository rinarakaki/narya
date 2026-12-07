def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

{` A hole as a motive is a hole for a type. `}
def h (n : Nat) ≔ match n return _ ↦ ? [ zero. ↦ ? | suc. _ ↦ ? ]
