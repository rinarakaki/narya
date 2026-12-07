Hurkens's simplification of Girard's paradox (TLCA 1995), following its
usual Agda formulation. With a single universe Type : Type, every
definition below type-checks, including loop : bot, so the theory is
inconsistent. Once universe levels are enforced, this file must fail.

  $ narya -v hurkens.ny
   ￫ info[I0000]
   ￮ constant bot defined
  
   ￫ info[I0000]
   ￮ constant neg defined
  
   ￫ info[I0000]
   ￮ constant P defined
  
   ￫ info[I0000]
   ￮ constant U defined
  
   ￫ info[I0000]
   ￮ constant tau defined
  
   ￫ info[I0000]
   ￮ constant sigma defined
  
   ￫ info[I0000]
   ￮ constant Delta defined
  
   ￫ info[I0000]
   ￮ constant Omega defined
  
   ￫ info[I0000]
   ￮ constant D defined
  
   ￫ info[I0000]
   ￮ constant lem1 defined
  
   ￫ info[I0000]
   ￮ constant lem2 defined
  
   ￫ info[I0000]
   ￮ constant lem3 defined
  
   ￫ info[I0000]
   ￮ constant loop defined
  
