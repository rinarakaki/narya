(* Universe levels (see level.ml).  Levels and displacements are abstract, so that only Level constructs them: in particular, mugen's top level, which it never constructs. *)

(* Displacements, by which a constant can be used with every level in its definition raised. *)
type shift

val shift_of_int : int -> shift
val no_shift : shift
val compose_shift : shift -> shift -> shift
val equal_shift : shift -> shift -> bool
val is_no_shift : shift -> bool
val shift_suffix : shift -> string option
val shift_to_suffix : shift -> string

(* A level: the level variable of the definition being checked, shifted by a natural number. *)
type t

val enabled : bool ref
val base : t
val shifted : t -> shift -> t
val equal : t -> t -> bool
val leq : t -> t -> bool
val up : t -> t
val max : t -> t -> t
val displacement_of : t -> shift
val to_suffix : t -> string

(* What is known of the level of a universe, or of the universe that a function type belongs to. *)
type universe_level = Known of t | Unknown

val max_universe_level : universe_level -> universe_level -> universe_level
val displace_universe_level : shift -> universe_level -> universe_level
val universe_shift_string : universe_level -> string option
val universe_to_suffix : universe_level -> string
