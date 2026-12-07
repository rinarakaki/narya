(* The level of a type that is being checked against the sort of types.

   With universe levels, checking that a term is a type, of any level, means checking it against the sort of types, the universe at the internal top level (see Check.check_type).  Nothing belongs to that universe: whatever a type checked against it is stored or synthesized as must belong to a universe at the least level that contains it.  For a type that synthesizes, that is the level of its synthesized universe.  A record type, a datatype or a match doesn't synthesize; its level is the largest of the levels of its parts, which are checked against the sort of types in turn.

   We collect these levels while checking, in a stack of frames, one for each check against the sort of types whose level we want.  Each part of a type that is checked against the sort of types records its level in the innermost frame.  A hole records that the level is unknown, since its solution can be a type of any level.  Since the stack is mutable state, we make it speculable, so that the levels recorded by speculative checking that fails don't persist.

   A frame starts empty, so that we can tell when nothing has recorded a level in it.  That is right for a type with no parts, such as an empty datatype, but a term checked against the sort of types that succeeds without recording a level is a bug, which would otherwise give its type the least level (see Check.check_sort). *)

open Origin

type level = Known of Level.t | Unknown

let max (l1 : level) (l2 : level) : level =
  match (l1, l2) with
  | Known l1, Known l2 -> Known (Level.max l1 l2)
  | Unknown, _ | _, Unknown -> Unknown

(* The innermost frame first.  A frame is None until something records a level in it. *)
let frames : level option list Speculable.t = Speculable.make []

let record_level (l : level) : unit =
  Speculable.modify frames (function
    | [] -> []
    | None :: rest -> Some l :: rest
    | Some top :: rest -> Some (max l top) :: rest)

(* Record the level of a part of a type in the innermost frame, if any. *)
let record (l : Level.t) : unit = record_level (Known l)

(* Record that the level of a part of a type is unknown, because it is a hole or contains one. *)
let record_unknown () : unit = record_level Unknown

(* The level to record in a term for a type whose level we have collected.  A type that contains a hole has no level until the hole is solved, so we record the top level, the level of the sort of types, as for the type of the metavariable of a record type that contains a hole (see Check.kinetic_of_potential).  That can only happen in a file with holes, which is never compiled. *)
let to_level : level -> Level.t = function
  | Known l -> l
  | Unknown -> Level.top

(* Run a callback in a new frame, returning its result along with the level collected in that frame, or None if nothing recorded a level in it.  The level is not recorded in the enclosing frame: the caller decides whether what it checked is part of the type that the enclosing frame collects.  We pop the frame even if the callback raises, to keep the stack balanced. *)
let collect : type a. (unit -> a) -> a * level option =
 fun f ->
  Speculable.modify frames (fun frames -> None :: frames);
  let pop () =
    match Speculable.get frames with
    | l :: rest ->
        Speculable.set frames rest;
        l
    | [] -> None in
  match f () with
  | result -> (result, pop ())
  | exception e ->
      let _ = pop () in
      raise e
