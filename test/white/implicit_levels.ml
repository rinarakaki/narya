(* An implicit application supplies a type as the first argument of a function that takes a type first: the type being checked against (ImplicitApp with `Goal), or the type of the next argument (ImplicitSApp).  No syntax produces one yet, so we build them here.  With universe levels, the type supplied would also have to belong to the universe that the function takes it from, which is not checked, so for now they are refused. *)

open Core
open Raw
open Testutil.Mcp

let synth_raw names (tm : string) =
  match parse_term names tm with
  | { value = Synth raw; loc } -> { Asai.Range.value = raw; loc }
  | _ -> raise (Failure "not synthesizing")

let implicit_sapp () =
  let (Ctx (ctx, names)) = !context in
  ignore
    (Check.synth Kinetic ctx
       { value = ImplicitSApp (synth_raw names "id", None, synth_raw names "Type"); loc = None })

let implicit_app ty () =
  let (Ctx (ctx, names)) = !context in
  ignore
    (Check.check Kinetic ctx
       {
         value = ImplicitApp (synth_raw names "id", `Goal, [ (None, parse_term names "Type") ]);
         loc = None;
       }
       ty)

let () =
  run @@ fun () ->
  Testutil.Repl.def "id" "(A : Type) → A → A" "A a ↦ a";
  (* Without universe levels, id {Type} Type is fine, since Type : Type. *)
  implicit_sapp ();
  let ty, _ = synth "Type" in
  implicit_app ty ();
  (* With them, id {Type^1} Type would put Type^1 in Type. *)
  Level.enabled := true;
  expect_error ~short:"E0100" "Implicit application by the type of an argument accepted"
    implicit_sapp;
  let ty, _ = synth "Type^1" in
  expect_error ~short:"E0100" "Implicit application by the goal accepted" (implicit_app ty);
  Level.enabled := false
