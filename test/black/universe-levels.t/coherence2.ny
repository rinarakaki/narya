axiom A00 : Type

axiom A01 : Type

axiom A02 : Id Type A00 A01

axiom A10 : Type

axiom A11 : Type

axiom A12 : Id Type A10 A11

axiom A20 : Id Type A00 A10

axiom A21 : Id Type A01 A11

axiom A22 : Type⁽ᵉᵉ⁾ A02 A12 A20 A21

axiom B00 : A00 → Type

axiom B01 : A01 → Type

axiom B02 : Id ((X ↦ X → Type) : Type → Type^1) (A02) B00 B01

axiom B10 : A10 → Type

axiom B11 : A11 → Type

axiom B12 : Id ((X ↦ X → Type) : Type → Type^1) (A12) B10 B11

axiom B20 : Id ((X ↦ X → Type) : Type → Type^1) (A20) B00 B10

axiom B21 : Id ((X ↦ X → Type) : Type → Type^1) (A21) B01 B11

axiom B22 : ((X ↦ X → Type) : Type → Type^1)⁽ᵉᵉ⁾ (A22) B02 B12 B20 B21

axiom f00 : (x00 : A00) → B00 x00

axiom f01 : (x01 : A01) → B01 x01

axiom f02
  : Id ((X Y ↦ (x : X) → Y x) : ((X : Type) (Y : X → Type) → Type)) A02 B02
      f00 f01

axiom a10 : A10

axiom a11 : A11

axiom a12 : A12 a10 a11

axiom f10 : (x10 : A10) → B10 x10

axiom f11 : (x11 : A11) → B11 x11

axiom f12
  : Id ((X Y ↦ (x : X) → Y x) : ((X : Type) (Y : X → Type) → Type)) A12 B12
      f10 f11

axiom f20
  : Id ((X Y ↦ (x : X) → Y x) : ((X : Type) (Y : X → Type) → Type)) A20 B20
      f00 f10

axiom f21
  : Id ((X Y ↦ (x : X) → Y x) : ((X : Type) (Y : X → Type) → Type)) A21 B21
      f01 f11

axiom a01 : A01

axiom a21 : A21 a01 a11

def P0 (X : Type) (Y : X → Type) : Type ≔ (x : X) → Y x

def P1 (X : Type) (Y : X → Type) : Type^1 ≔ (x : X) → Y x

def P2 (X : Type) (Y : X → Type) : Type^1 ≔ P0 X Y

echo P0⁽ᵉᵉ⁾ A22 B22 f02 f12 .trr f20 a21

echo P1⁽ᵉᵉ⁾ A22 B22 f02 f12 .trr f20 a21

echo P2⁽ᵉᵉ⁾ A22 B22 f02 f12 .trr f20 a21
