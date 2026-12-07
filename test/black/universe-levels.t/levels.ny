def id (A : Type) (x : A) : A ≔ x

def T : Type^1 ≔ Type

def T' ≔ Type

def P (A : Type) : Type^1 ≔ A → Type

def lift (A : Type) : Type^1 ≔ A

def idT : Type^1 ≔ (A : Type) → A → A

def large (X : Type^1) : Type^1 ≔ X

def use_large : Type^1 ≔ large Type

def corr (A B : Type) : Type^1 ≔ Id Type A B

def r (A : Type) : Id Type A A ≔ refl A

def Nat : Type ≔ data [ zero. | suc. (_ : Nat) ]

def Σ (A : Type) (B : A → Type) : Type ≔ sig (fst : A, snd : B fst)

def two : Nat ≔ suc. (suc. zero.)

def U2 : Type^2 ≔ Type^1 → Type

def RecDom : Type ≔ (x : sig ( n : Nat )) → Nat

def DataCod : Type ≔ Nat → data [ c. ]

def BigRec : Type^1 ≔ (x : sig ( A : Type )) → Nat
