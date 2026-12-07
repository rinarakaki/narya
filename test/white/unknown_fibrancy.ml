(* U7 and F2 (see docs/universe-levels.md): a type of unknown level has no fibrancy fields, since computing them would mean choosing a level.  So a function type of unknown level has none, and nor has a type reached through a universe of unknown level.  (No universe has any, at any level, since Narya doesn't yet give universes fibrancy.)  Users can't reach these, so we build them here, with universe levels enforced and the HOTT library installed, whose fibrancy fields are computed at known levels. *)

open Bwd
open Core
open Top
open Testutil.Mcp

(* The test mode is the mode of the HOTT library too, since both come from the same generator. *)
let mode = Testutil.Testmode.test_mode
let fail msg = raise (Failure msg)

(* Whether a type, as a value, has fibrancy fields. *)
let has_fields (ty : (Testutil.Testmode.test_mode, Value.kinetic) Value.value) : bool =
  match ty with
  | Neu { value; _ } -> (
      match View.force_eval value with
      | Val (Canonical { fields; _ }) -> not (Bwd.is_empty fields)
      | _ -> fail "not a canonical type")
  | _ -> fail "not a type"

(* Check a term as a type, of any level, and evaluate it. *)
let as_type (tm : string) =
  let (Ctx (ctx, names)) = !context in
  let cty, _ = Check.check_sort ctx (parse_term names tm) in
  Norm.eval_term (Ctx.env ctx) cty

let synth_raw (tm : string) () =
  let (Ctx (ctx, names)) = !context in
  match parse_term names tm with
  | { value = Synth raw; loc } -> ignore (Check.synth Kinetic ctx { value = raw; loc })
  | _ -> fail "not synthesizing"

let () =
  Level.enabled := true;
  try
    run_top ~use_ansi:false ~interactive:false ~install_hott:Hott.install @@ fun () ->
    let _ = assume "A" (fst (synth "Type")) in
    let _ = assume "X" (Value.universe ~level:Unknown mode Dim.D.zero) in
    (* A function type of known level has the fibrancy fields of the library, and one of unknown level has none. *)
    if not (has_fields (as_type "A → A")) then
      fail "a function type of known level has no fibrancy fields";
    if has_fields (as_type "X → X") then fail "a function type of unknown level has fibrancy fields";
    (* Transport along an identification of types in a universe of known level is a field, and in a universe of unknown level it is not. *)
    synth_raw "refl A .trr" ();
    expect_error ~short:"E0800" "Transport in a universe of unknown level" (synth_raw "refl X .trr")
  with Top.Exit -> exit 1
