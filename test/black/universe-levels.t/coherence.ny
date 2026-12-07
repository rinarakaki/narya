axiom A0 : Type

axiom A1 : Type

axiom A2 : Id Type A0 A1

def F (X : Type) : Type ≔ X → X

def G (X : Type) : Type^1 ≔ X → X

def H (X : Type) : Type^1 ≔ F X

def K (X : Type^1) : Type^1 ≔ X

def L (X : Type) : Type^1 ≔ K (F X)

axiom f0 : A0 → A0

echo refl F A2 .trr f0

echo refl G A2 .trr f0

echo refl H A2 .trr f0

echo refl L A2 .trr f0

def eG : Id (A1 → A1) (refl F A2 .trr f0) (refl G A2 .trr f0)
  ≔ refl (refl F A2 .trr f0)

def eH : Id (A1 → A1) (refl F A2 .trr f0) (refl H A2 .trr f0)
  ≔ refl (refl F A2 .trr f0)

def eL : Id (A1 → A1) (refl F A2 .trr f0) (refl L A2 .trr f0)
  ≔ refl (refl F A2 .trr f0)

def lG : refl F A2 f0 (refl F A2 .trr f0) ≔ refl G A2 .liftr f0

def lG2
  : Id (refl F A2 f0 (refl F A2 .trr f0)) (refl F A2 .liftr f0)
      (refl G A2 .liftr f0)
  ≔ refl (refl F A2 .liftr f0)

def lH2
  : Id (refl F A2 f0 (refl F A2 .trr f0)) (refl F A2 .liftr f0)
      (refl H A2 .liftr f0)
  ≔ refl (refl F A2 .liftr f0)

def c1 : Id (Id Type^1 (G A0) (G A1)) (refl G A2) (refl H A2)
  ≔ refl (refl G A2)

def c2 : Id Type^1 (G A0) (G A1) ≔ refl F A2

def c3 : Id (Id Type^1 (G A0) (G A1)) (refl F A2) (refl G A2)
  ≔ refl (refl G A2)

axiom R : A0 → A1 → Type

axiom Rb : isBisim A0 A1 R

def g0 : Id Type A0 A1 ≔ glue A0 A1 R Rb

def g1 : Id Type^1 A0 A1 ≔ g0
