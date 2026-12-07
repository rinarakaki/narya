(* A universe of unknown level is the type of a hole for a type, or of a type containing one.  Its level is an incomplete representation, which could stand for any level, so it must establish nothing (see Level.universe_level, and U2 to U5 and U8 in docs/universe-levels.md).  Users can't write one, so we build them here.  U7, fibrancy, is tested in unknown_fibrancy.ml, with the HOTT library. *)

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

(* Check a term as a type, and link it, as loading a compiled file does. *)
let link_as_type (tm : string) () =
  let (Ctx (ctx, names)) = !context in
  let cty, _ = Check.check_sort ctx (parse_term names tm) in
  ignore (Link.term Fun.id cty)

let contained sub super =
  let (Ctx (ctx, _)) = !context in
  Result.is_ok (Subtype.subtype_of ctx sub super)

(* The level of a universe, as a value. *)
let level_of_universe :
    (Testutil.Testmode.test_mode, Value.kinetic) Value.value -> Level.universe_level = function
  | Value.Neu { head = Live (UU (_, _, level)); _ } -> level
  | _ -> fail "not a universe"

let () =
  run @@ fun () ->
  Level.enabled := true;
  let u = unknown () in
  let ty, _ = synth "Type" in
  let ty1, _ = synth "Type^1" in
  (* U2: an unknown level has no successor, so a universe of unknown level has no type. *)
  expect_error ~short:"E0000" "A universe of unknown level has a type" (fun () ->
      ignore (Value.universe_ty ~level:Unknown mode Dim.D.zero));
  (* U3: a displacement leaves an unknown level unknown, and raises a known one. *)
  let displaced level =
    level_of_universe
      (Norm.eval_term
         (Value.Emp (mode, Dim.D.zero, Level.shift_of_int 1))
         (Term.UU (mode, Dim.D.zero, level))) in
  (match displaced Unknown with
  | Unknown -> ()
  | Known _ -> fail "displacing an unknown level gives a known one");
  (match displaced (Known Level.base) with
  | Known l when Level.equal l (Level.shifted Level.base (Level.shift_of_int 1)) -> ()
  | _ -> fail "displacing the level variable by 1 doesn't give its successor");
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
  (* U8: linking, which visits everything in a compiled file when it is loaded, refuses an unknown level, in a universe or a function type. *)
  ignore (Link.term Fun.id (Term.UU (mode, Dim.D.zero, Known Level.base)));
  expect_error ~short:"E0000" "Linked a universe of unknown level" (fun () ->
      ignore (Link.term Fun.id (Term.UU (mode, Dim.D.zero, Unknown))));
  link_as_type "Type → Type" ();
  expect_error ~short:"E0000" "Linked a function type of unknown level" (link_as_type "X → X");
  (* And compiling refuses a constant whose type has an unknown level, before writing anything. *)
  Global.add (Constant.make ())
    (Definition { mode; ty = Term.UU (mode, Dim.D.zero, Unknown); tm = `Axiom });
  let file = Filename.temp_file "narya-unknown-level" ".nyo" in
  Out_channel.with_open_bin file (fun chan ->
      expect_error ~short:"E0000" "Compiled a constant with an unknown level" (fun () ->
          Global.to_channel_origin chan (Origin.Origin.current ()) []));
  let written = In_channel.with_open_bin file In_channel.length in
  Sys.remove file;
  if written <> 0L then fail "compiling a constant with an unknown level wrote something";
  Level.enabled := false
