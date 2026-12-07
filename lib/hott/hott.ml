open Util

(* The HOTT bootstrap is checked separately with and without universe levels (see Bootstrap), and we load the one that was checked in the current mode. *)
let install () =
  Io.unmarshal
    (Istream.string (if !Core.Level.enabled then [%blob "hott-levels.nyb"] else [%blob "hott.nyb"]))
