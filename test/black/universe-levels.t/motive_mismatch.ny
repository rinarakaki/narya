def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def Bool : Type ≔ data [ true. | false. ]

{` Two matches outside case trees are different metavariables, so this fails, and the error displays the motive's match ascribed with its type. `}
def by_match (n : Nat) : match n [ zero. ↦ Bool | suc. _ ↦ Nat ]
  ≔ match n return x ↦ match x [ zero. ↦ Bool | suc. _ ↦ Nat ] [ zero. ↦ true. | suc. k ↦ k ]
