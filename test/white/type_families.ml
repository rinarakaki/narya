(* With universe levels, the motive of a match is checked as a family of types: an abstraction over the domains of a function type, whose body is checked as a type.  The codomain of that function type is only a stand-in, so nothing may treat the function type as the type of a term.  Any term other than an abstraction checked as a family is an internal error, reported before the function type is used: otherwise a hole would get it as its type, and a record type would be reported as not belonging to it.  Since synth_dep_match refuses such motives first, with E1310, we check this directly. *)

open Core
open Testutil.Mcp

let check_as_family (tm : string) (n : int) fnty () =
  let (Ctx (ctx, names)) = !context in
  ignore (Check.check_as Kinetic ctx (parse_term names tm) (Check.Family (n, fnty)))

let () =
  run @@ fun () ->
  Level.enabled := true;
  let _ = assume "A" (fst (synth "Type")) in
  let fnty, _ = synth "A → A → Type" in
  (* An abstraction over all the domains is a family, whose body is checked as a type of any level. *)
  check_as_family "x y ↦ Type^1" 2 fnty ();
  expect_error ~short:"E0000" "A hole was checked as a family" (check_as_family "?" 2 fnty);
  expect_error ~short:"E0000" "A record type was checked as a family"
    (check_as_family "sig ()" 2 fnty);
  expect_error ~short:"E0000" "A partial abstraction was checked as a family"
    (check_as_family "x ↦ ?" 2 fnty);
  Level.enabled := false
