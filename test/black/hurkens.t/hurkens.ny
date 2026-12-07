def bot : Type ≔ (A : Type) → A

def neg (A : Type) : Type ≔ A → bot

def P (A : Type) : Type ≔ A → Type

def U : Type ≔ (X : Type) → (P (P X) → X) → P (P X)

def tau (t : P (P U)) : U ≔ X f p ↦ t (x ↦ p (f (x X f)))

def sigma (s : U) : P (P U) ≔ s U (t ↦ tau t)

def Delta : P U ≔ y ↦ neg ((p : P U) → sigma y p → p (tau (sigma y)))

def Omega : U ≔ tau (p ↦ (x : U) → sigma x p → p x)

def D : Type ≔ (p : P U) → sigma Omega p → p (tau (sigma Omega))

def lem1 (p : P U) (H1 : (x : U) → sigma x p → p x) : p Omega
  ≔ H1 Omega (x ↦ H1 (tau (sigma x)))

def lem2 : neg D
  ≔ lem1 Delta (x H2 H3 ↦ H3 Delta H2 (p ↦ H3 (y ↦ p (tau (sigma y)))))

def lem3 : D ≔ p ↦ lem1 (y ↦ p (tau (sigma y)))

def loop : bot ≔ lem2 lem3
