def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def Bool : Type ≔ data [ true. | false. ]

def ⊤ : Type ≔ sig ()

def Vec (A : Type) : Nat → Type ≔ data [
| nil. : Vec A zero.
| cons. (n : Nat) (_ : A) (_ : Vec A n) : Vec A (suc. n) ]

def P (n : Nat) : Type ≔ Bool

{` A dependent motive. `}
def dep (n : Nat) : P n ≔ match n return x ↦ P x [
| zero. ↦ true.
| suc. _ ↦ false.]

{` A motive over the indices of an indexed datatype. `}
def indexed (A : Type) (n : Nat) (v : Vec A n) : P n
  ≔ match v return m _ ↦ P m [ nil. ↦ true. | cons. _ _ _ ↦ false. ]

{` A motive that is a match producing a type, which computes where the motive is used. `}
def head (v : Vec Bool (suc. zero.)) : Bool
  ≔ match v return m _ ↦ match m [ zero. ↦ ⊤ | suc. _ ↦ Bool ] [
| nil. ↦ ()
| cons. _ x _ ↦ x]

{` The same, with a branch at a higher level. `}
def poly (v : Vec Bool (suc. zero.)) : (Y : Type) → Y → Y
  ≔ match v
        return m _ ↦ match m [ zero. ↦ ⊤ | suc. _ ↦ (Y : Type) → Y → Y ] [
| nil. ↦ ()
| cons. _ _ _ ↦ _ y ↦ y]

{` A motive that is a record type, with the type of the definition synthesized. `}
def pair (n : Nat) ≔ match n return x ↦ sig ( fst : P x, snd : Nat ) [
| zero. ↦ (true., zero.)
| suc. k ↦ (false., k)]

{` Large motives. `}
def code (n : Nat) : Type ≔ match n return _ ↦ Type [
| zero. ↦ ⊤
| suc. _ ↦ Bool]

def large (n : Nat) : Type^1 ≔ match n return _ ↦ Type^1 [
| zero. ↦ Type
| suc. _ ↦ Nat → Type]

{` A motive over the boundary of an identification, which binds a cube of variables. `}
def transport_nat (Q : (m0 m1 : Nat) (m2 : Id Nat m0 m1) → Type)
  (qz : Q zero. zero. zero.)
  (qs : (k0 k1 : Nat) (k2 : Id Nat k0 k1) → Q (suc. k0) (suc. k1) (suc. k2))
  (n0 n1 : Nat) (n2 : Id Nat n0 n1)
  : Q n0 n1 n2
  ≔ match n2 return m0 m1 m2 ↦ Q m0 m1 m2 [
| zero. ⤇ qz
| suc. k ⤇ qs k.0 k.1 k.2]

{` A motive over the boundary of a square, which binds a two-dimensional cube of variables. `}
def transport_square
  (Q : (m00 m01 : Nat) (m02 : Id Nat m00 m01) (m10 m11 : Nat)
       (m12 : Id Nat m10 m11) (m20 : Id Nat m00 m10) (m21 : Id Nat m01 m11)
       (m22 : Nat⁽ᵉᵉ⁾ m02 m12 m20 m21)
       → Type)
  (qz : Q zero. zero. zero. zero. zero. zero. zero. zero. zero.)
  (qs : (k00 k01 : Nat) (k02 : Id Nat k00 k01) (k10 k11 : Nat)
        (k12 : Id Nat k10 k11) (k20 : Id Nat k00 k10)
        (k21 : Id Nat k01 k11) (k22 : Nat⁽ᵉᵉ⁾ k02 k12 k20 k21)
        → Q (suc. k00) (suc. k01) (suc. k02) (suc. k10) (suc. k11)
            (suc. k12) (suc. k20) (suc. k21) (suc. k22)) (n00 n01 : Nat)
  (n02 : Id Nat n00 n01) (n10 n11 : Nat) (n12 : Id Nat n10 n11)
  (n20 : Id Nat n00 n10) (n21 : Id Nat n01 n11)
  (n22 : Nat⁽ᵉᵉ⁾ n02 n12 n20 n21)
  : Q n00 n01 n02 n10 n11 n12 n20 n21 n22
  ≔ match n22
        return m00 m01 m02 m10 m11 m12 m20 m21 m22 ↦
               Q m00 m01 m02 m10 m11 m12 m20 m21 m22 [
| zero. ⤇ qz
| suc. k ⤇ qs k.00 k.01 k.02 k.10 k.11 k.12 k.20 k.21 k.22]

def square (n0 n1 : Nat) (n2 : Id Nat n0 n1) : Id Bool (dep n0) (dep n1)
  ≔ match n2 return m0 m1 _ ↦ Id (P m0) (dep m0) (dep m1) [
| zero. ⤇ true.
| suc. _ ⤇ false.]

echo pair

echo head
