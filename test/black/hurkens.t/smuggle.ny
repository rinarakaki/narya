{` A match inside the argument type of a constructor becomes a metavariable.  Displacing Box displaces that metavariable, so the argument of box. in Box^1 b has type Type^1 when b is true. `}
def Bool : Type ≔ data [ true. | false. ]

def Box (b : Bool) : Type^1 ≔ data [
| box. (x : match b [ true. ↦ Type | false. ↦ Type ]) ]

def R (b : Bool^1) : Type^1 ≔ match b [ true. ↦ Type | false. ↦ Type ]

{` In the branch for true., x has type Type^1, and R true. is Type, so this must be rejected. `}
def lower (b : Bool^1) (bx : Box^1 b) : R b ≔ match bx [
| box. x ↦ match b [ true. ↦ x | false. ↦ x ]]

{` If lower is accepted, TT is Type and also an element of Type, and Hurkens's paradox goes through with TT in place of Type. `}
def TT : Type ≔ lower true. (box. Type)

def bot : TT ≔ (A : TT) → A

def neg (A : TT) : TT ≔ A → bot

def P (A : TT) : TT ≔ A → TT

def U : TT ≔ (X : TT) → (P (P X) → X) → P (P X)

def tau (t : P (P U)) : U ≔ X f p ↦ t (x ↦ p (f (x X f)))

def sigma (s : U) : P (P U) ≔ s U (t ↦ tau t)

def Delta : P U ≔ y ↦ neg ((p : P U) → sigma y p → p (tau (sigma y)))

def Omega : U ≔ tau (p ↦ (x : U) → sigma x p → p x)

def D : TT ≔ (p : P U) → sigma Omega p → p (tau (sigma Omega))

def lem1 (p : P U) (H1 : (x : U) → sigma x p → p x) : p Omega
  ≔ H1 Omega (x ↦ H1 (tau (sigma x)))

def lem2 : neg D
  ≔ lem1 Delta (x H2 H3 ↦ H3 Delta H2 (p ↦ H3 (y ↦ p (tau (sigma y)))))

def lem3 : D ≔ p ↦ lem1 (y ↦ p (tau (sigma y)))

def loop : bot ≔ lem2 lem3

def Empty : Type ≔ data []

def contradiction : Empty ≔ loop Empty
