(* A universe of unknown level is the type of a hole for a type, or of a type containing one.  Its level is an incomplete representation, which could stand for any level, so it must establish nothing (see Level.universe_level, and U4 and U5 in docs/universe-levels.md).  Users can't write one, so we build them here. *)

open Core
open Testutil.Mcp

let mode = Testutil.Testmode.test_mode
let unknown () = Value.universe ~level:Level.Unknown mode Dim.D.zero
let fail msg = raise (Failure msg)

(* Check a term as a type, of any level, as the type of a variable is checked, and evaluate it, returning also the level of the universe it belongs to. *)
let as_type (tm : string) =
  let (Ctx (ctx, names)) = !context in
  let cty, level = Check.check_sort ctx (parse_term names tm) in
  (Norm.eval_term (Ctx.env ctx) cty, level)

let contained sub super =
  let (Ctx (ctx, _)) = !context in
  Result.is_ok (Subtype.subtype_of ctx sub super)

let () =
  run @@ fun () ->
  Level.enabled := true;
  let u = unknown () in
  let ty, _ = synth "Type" in
  let ty1, _ = synth "Type^1" in
  (* U4: a universe of unknown level is equal to no universe: not to another of unknown level, not even to itself as one physically shared value, and not to one of known level. *)
  unequal u (unknown ());
  unequal u u;
  unequal u ty;
  unequal ty u;
  equal ty ty;
  (* A type of unknown level that is not a universe is still equal to itself, as one value or as two values of the same term: here a variable whose type is a universe of unknown level, and a function type built from it, whose universe is of unknown level too. *)
  let x = assume "X" u in
  let x', _ = synth "X" in
  equal x x;
  equal x x';
  let f, level = as_type "X → X" in
  let f', _ = as_type "X → X" in
  (match level with
  | Unknown -> ()
  | Known _ -> fail "a function type with a domain of unknown level has a known level");
  equal f f;
  equal f f';
  (* U5: a universe of unknown level is contained in no universe, not even in itself as one value, and contains none. *)
  if contained u u then fail "a universe of unknown level is contained in itself";
  if contained u (unknown ()) then fail "a universe of unknown level is contained in another";
  if contained u ty1 then fail "a universe of unknown level is contained in Type^1";
  if contained ty u then fail "Type is contained in a universe of unknown level";
  if not (contained ty ty1) then fail "Type is not contained in Type^1";
  Level.enabled := false
