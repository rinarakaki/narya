(* The level of a type that is being checked as a type.

   With universe levels, checking that a term is a type, of any level, is a judgement of its own (see Check.check_as): no universe contains every type, so whatever a type checked as a type is stored or synthesized as must belong to a universe at the least level that contains it.  For a type that synthesizes, that is the level of its synthesized universe.  A record type, a datatype or a match doesn't synthesize; its level is the largest of the levels of its parts, which are checked as types in turn.

   We collect these levels while checking, in a stack of frames, one for each check as a type whose level we want.  Each part of a type that is checked as a type records its level in the innermost frame.  A hole records that the level is unknown, since its solution can be a type of any level, and the level of a type with a part of unknown level is unknown.  Since the stack is mutable state, we make it speculable, so that the levels recorded by speculative checking that fails don't persist.

   A frame starts empty, so that we can tell when nothing has recorded a level in it.  That is right for a type with no parts, such as an empty datatype, but a term checked as a type that succeeds without recording a level is a bug, which would otherwise give its type the least level (see Check.check_sort). *)

open Origin

(* The innermost frame first.  A frame is None until something records a level in it. *)
let frames : Level.universe_level option list Speculable.t = Speculable.make []

(* Record the level of a part of a type in the innermost frame, if any. *)
let record (l : Level.universe_level) : unit =
  Speculable.modify frames (function
    | [] -> []
    | None :: rest -> Some l :: rest
    | Some level :: rest -> Some (Level.max_universe_level l level) :: rest)

(* Record that the level of a part of a type is unknown, because it is a hole or contains one. *)
let record_unknown () : unit = record Unknown

(* Run a callback in a new frame, returning its result along with the level collected in that frame, or None if nothing recorded a level in it.  The level is not recorded in the enclosing frame: the caller decides whether what it checked is part of the type that the enclosing frame collects.  We pop the frame even if the callback raises, to keep the stack balanced. *)
let collect : type a. (unit -> a) -> a * Level.universe_level option =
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
