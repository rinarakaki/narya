import "metas"

def goal (b : Bool^1) (bx : Box^1 b) : Type^1 ≔ match bx [
| box. x ↦ match b [ true. ↦ ? | false. ↦ x ]]
