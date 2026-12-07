(* Universe levels, following Conor McBride's "crude but effective stratification" as implemented by the mugen library (see Favonia, Angiuli and Mullanix, "An Order-Theoretic Analysis of Universe Polymorphism", POPL 2023).

   Every top-level definition is checked at a single implicit level variable.  A level is that variable shifted by a natural number.  Using a constant with a shift raises every level in its definition by that shift, so definitions are automatically level-polymorphic.

   What a universe or a function type records is what is known of its level: a level, or nothing yet (see universe_level below).

   Levels are enforced only when [enabled] is set, by the command-line flag -universe-levels.  Otherwise every universe is a member of itself, as before. *)

module Shift = Mugen.Shift.Nat

type shift = Shift.t

module Param = struct
  module Shift = Shift

  type var = unit

  let equal_var () () = true
end

module S = Mugen.Semantics.Free.Make (Param)

(* A level.  Mugen also has a top level, above every other, which this module never constructs; since the type is abstract (see level.mli), nothing else can. *)
type t = (shift, unit) Mugen.Syntax.free

let enabled = ref false

(* The level variable of the definition being checked. *)
let base : t = S.var ()
let shift_of_int (n : int) : shift = Shift.of_int n

(* Displacements, by which a constant can be used with every level in its definition raised. *)
let no_shift : shift = Shift.id
let compose_shift (s1 : shift) (s2 : shift) : shift = Shift.compose s1 s2
let equal_shift (s1 : shift) (s2 : shift) : bool = Shift.equal s1 s2
let is_no_shift (s : shift) : bool = Shift.is_id s

(* What follows "^" after a displaced constant: nothing if there is no displacement. *)
let shift_suffix (s : shift) : string option =
  if Shift.is_id s then None else Some (string_of_int (Shift.to_int s))

(* How debugging output shows a displacement. *)
let shift_to_suffix (s : shift) : string =
  Option.fold ~none:"" ~some:(fun n -> "^" ^ n) (shift_suffix s)

let shifted (l : t) (s : shift) : t = S.shifted l s
let succ (l : t) : t = shifted l (Shift.of_int 1)
let equal (l1 : t) (l2 : t) : bool = S.equal l1 l2
let leq (l1 : t) (l2 : t) : bool = S.leq l1 l2

(* The level of the universe that contains a universe at level [l]: one higher, when universe levels are enforced; otherwise every universe contains itself. *)
let up (l : t) : t = if !enabled then succ l else l

(* With a single level variable, levels are totally ordered. *)
let max (l1 : t) (l2 : t) : t = if leq l1 l2 then l2 else l1

let never_top : string -> 'a =
 fun fn -> invalid_arg (fn ^ ": mugen's top level is never constructed")

(* Raise every occurrence of the level variable by [s]. *)
let rec displace (s : shift) (l : t) : t =
  let open Mugen.Syntax in
  if Shift.is_id s then l
  else
    match l with
    | Var () -> S.shifted (S.var ()) s
    | Level (Shifted (l', s')) -> S.shifted (displace s l') s'
    | Level Top -> never_top "Level.displace"

(* The number n such that a level is the level variable shifted by n. *)
let rec to_int (l : t) : int =
  let open Mugen.Syntax in
  match l with
  | Var () -> 0
  | Level (Shifted (l', s)) -> to_int l' + Shift.to_int s
  | Level Top -> never_top "Level.to_int"

(* The displacement that takes the level variable to a level. *)
let displacement_of (l : t) : shift = Shift.of_int (to_int l)

(* What follows "^" after a universe at this level: nothing for the level variable itself. *)
let shift_string (l : t) : string option =
  match to_int l with
  | 0 -> None
  | n -> Some (string_of_int n)

(* How debugging output shows the level of a universe. *)
let to_suffix (l : t) : string = Option.fold ~none:"" ~some:(fun s -> "^" ^ s) (shift_string l)

(* What is known of the level of a universe, or of the universe that a function type belongs to: a level, or nothing yet.  A level is unknown when it depends on a hole for a type, whose solution can be a type of any level: the hole has a universe of unknown level as its type, and a type with a part of unknown level has an unknown level.

   An unknown level is an incomplete representation, not a level of the theory (see docs/universe-levels.md).  The same constructor stands for the levels of different holes, so an unknown level must never establish anything: two universes of unknown level are not equal, not even to each other, and no universe is contained in one or contains one (see Equal and Subtype); it has no successor, so a universe of unknown level has no type (see Value.universe_ty); a displacement leaves it unknown; nothing is computed at it, so there are no fibrancy fields at it (see Value.universe and Norm); and it is never compiled, since a file with holes is not compiled. *)
type universe_level = Known of t | Unknown

(* The level of a type whose parts are at these levels: the larger, or unknown if either is. *)
let max_universe_level (l1 : universe_level) (l2 : universe_level) : universe_level =
  match (l1, l2) with
  | Known l1, Known l2 -> Known (max l1 l2)
  | Unknown, _ | _, Unknown -> Unknown

let displace_universe_level (s : shift) : universe_level -> universe_level = function
  | Known l -> Known (displace s l)
  | Unknown -> Unknown

(* What follows "^" after a universe of this level.  A universe of unknown level is displayed with "?", which users cannot write.  It is only the type of a hole for a type, or of a type containing one, and the goal of such a hole is displayed as "a type". *)
let universe_shift_string : universe_level -> string option = function
  | Known l -> shift_string l
  | Unknown -> Some "?"

(* How debugging output shows the level of a universe. *)
let universe_to_suffix (l : universe_level) : string =
  Option.fold ~none:"" ~some:(fun s -> "^" ^ s) (universe_shift_string l)
