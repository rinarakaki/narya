axiom A0 : Type

axiom A1 : Type

axiom A2 : Id Type A0 A1

def F (X : Type) : Type^1 ≔ X → Type

axiom f0 : A0 → Type

echo refl F A2 .trr f0

def G (X : Type) : Type^1 ≔ (Y : Type) → X → Y

axiom g0 : G A0

echo refl G A2 .trr g0

axiom h0 : G A0

axiom h1 : G A0

axiom h2 : Id (G A0) h0 h1

echo refl (Id (G A0) h0 h1) .trr h2

echo Id (Id (G A0) h0 h1) h2 h2
