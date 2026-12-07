import "metas"

def goal (b : Bool^1) (bx : Box^1 b) : Type^1 ≔ match bx [
| box. x ↦ match b [ true. ↦ ? | false. ↦ x ]]

def goal_before (b : Bool^1) (bx : Box^1 b) : Type^1 ≔ match bx [
| box. x ↦ ?]

def goal_T (bx : BoxT^1) (y : BoxT) : Type^1 ≔ match bx [
| box. x ↦ match y [ box. z ↦ ? ]]
