(* Universe levels, following Conor McBride's "crude but effective stratification" as implemented by the mugen library (see Favonia, Angiuli and Mullanix, "An Order-Theoretic Analysis of Universe Polymorphism", POPL 2023).

   Every top-level definition is checked at a single implicit level variable.  A level is that variable shifted by a natural number, or the internal top level, which users cannot write and which is used only to check that something is a type.  Using a constant with a shift raises every level in its definition by that shift, so definitions are automatically level-polymorphic.

   Levels are enforced only when [enabled] is set, by the command-line flag -universe-levels.  Otherwise every universe is a member of itself, as before. *)

module Shift = Mugen.Shift.Nat

type shift = Shift.t

module Param = struct
  module Shift = Shift

  type var = unit

  let equal_var () () = true
end

module S = Mugen.Semantics.Free.Make (Param)

type t = (shift, unit) Mugen.Syntax.free

let enabled = ref false

(* The level variable of the definition being checked. *)
let base : t = S.var ()
let top : t = S.top
let shift_of_int (n : int) : shift = Shift.of_int n
let shifted (l : t) (s : shift) : t = S.shifted l s
let succ (l : t) : t = shifted l (Shift.of_int 1)

let is_top (l : t) : bool =
  let open Mugen.Syntax in
  match l with
  | Level Top -> true
  | _ -> false

let equal (l1 : t) (l2 : t) : bool = S.equal l1 l2
let leq (l1 : t) (l2 : t) : bool = S.leq l1 l2

(* The level of the universe that contains a universe at level [l]: one higher, when universe levels are enforced; otherwise every universe contains itself.  The top level contains itself too, but it is internal: users cannot write it, and nothing at that level is a member of a universe. *)
let up (l : t) : t = if !enabled && not (is_top l) then succ l else l

(* The level of the universe that contains every type, against which we check that something is a type. *)
let of_types () : t = if !enabled then top else base

(* With a single level variable, levels are totally ordered. *)
let max (l1 : t) (l2 : t) : t = if leq l1 l2 then l2 else l1

(* Raise every occurrence of the level variable by [s].  The top level is unchanged. *)
let rec displace (s : shift) (l : t) : t =
  let open Mugen.Syntax in
  if Shift.is_id s then l
  else
    match l with
    | Var () -> S.shifted (S.var ()) s
    | Level (Shifted (l', s')) -> S.shifted (displace s l') s'
    | Level Top -> l

(* The number n such that a finite level is the level variable shifted by n. *)
let rec to_int (l : t) : int option =
  let open Mugen.Syntax in
  match l with
  | Var () -> Some 0
  | Level (Shifted (l', s)) -> Option.map (fun n -> n + Shift.to_int s) (to_int l')
  | Level Top -> None

(* What follows "^" after a universe at this level: nothing for the level variable itself.  The top level is shown as "⊤", although it cannot be written. *)
let shift_string (l : t) : string option =
  match to_int l with
  | Some 0 -> None
  | Some n -> Some (string_of_int n)
  | None -> Some "⊤"

(* How debugging output shows the level of a universe. *)
let to_suffix (l : t) : string = Option.fold ~none:"" ~some:(fun s -> "^" ^ s) (shift_string l)
