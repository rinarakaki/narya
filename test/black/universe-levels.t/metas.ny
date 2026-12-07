def Bool : Type ≔ data [ true. | false. ]

{` A match outside a case tree becomes a metavariable.  Here it is the type of the argument of box., so in Box^1 b that argument belongs to the metavariable displaced by 1. `}
def Box (b : Bool) : Type^1 ≔ data [
| box. (x : match b [ true. ↦ Type | false. ↦ Type ]) ]

def R (b : Bool^1) : Type^2 ≔ match b [ true. ↦ Type^1 | false. ↦ Type^1 ]

{` Matching on b reads back the type of x and evaluates it again with b replaced by true. or false., which gives Type^1 either way. `}
def keep (b : Bool^1) (bx : Box^1 b) : R b ≔ match bx [
| box. x ↦ match b [ true. ↦ x | false. ↦ x ]]

def raise (bx : Box true.) : Box^1 true. ≔ match bx [ box. x ↦ box. x ]

axiom b0 : Bool

{` Here the metavariable depends on no variable. `}
def BoxT : Type^1 ≔ data [
| box. (x : match b0 [ true. ↦ Type | false. ↦ Type ]) ]
