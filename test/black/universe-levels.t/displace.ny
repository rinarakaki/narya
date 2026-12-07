def id (A : Type) (a : A) : A ≔ a

def T : Type^1 ≔ Type

def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def List (A : Type) : Type ≔ data [ nil. | cons. (x : A) (xs : List A) ]

def length (A : Type) (xs : List A) : Nat ≔ match xs [
| nil. ↦ zero.
| cons. _ xs ↦ suc. (length A xs) ]

def Pow (A : Type) : Type^1 ≔ A → T

def idT : Type → Type ≔ id^1 Type

def T1 : Type^2 ≔ T^1

def T2 : Type^3 ≔ T^1^1

def T1_is_Type1 : Id Type^2 T^1 Type^1 ≔ refl Type^1

def types : List^1 Type ≔ cons. Nat (cons. (Nat → Nat) nil.)

def two : Nat^1 ≔ length^1 Type types

def pred : Pow^1 Type ≔ X ↦ Type

def same : Id (Nat → Nat) (id^1 Nat) (id Nat) ≔ refl (id Nat)
