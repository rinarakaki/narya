import "hurkens"

def Empty : Type ≔ data []

def contradiction : Empty ≔ loop Empty
