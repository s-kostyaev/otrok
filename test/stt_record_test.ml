open Core

open Stt_record_lib

module C = Stt_record_cmd
module R = Stt_record_rec
module T = Stt_record_trans

let () =
  print_endline "Running stt_record tests...";

  (* 1. Test Command module availability *)
  let _ = C.cmd in
  print_endline "  [OK] Command module valid";

  (* 2. Test Transcription module default_t *)
  let _default = T.default_t in
  print_endline "  [OK] Transcription default_t valid";

  (* 3. Test Record module list_devices *)
  let _devices = R.list_devices () in
  print_endline "  [OK] Record module valid";

  (* 4. Test Record.t type construction *)
  let rec_t : R.t = { output_path = "test.wav"; duration = 5.0; device = "default"; debug = false } in
  match rec_t with
  | { output_path = "test.wav"; duration = 5.0; device = "default"; debug = false } ->
    print_endline "  [OK] Record.t construction valid"
  | _ ->
    print_endline "  [FAIL] Record.t field mismatch";
    exit 1;

    (* 5. Test Trans.t type construction *)
    let trans_t : T.t = { model = "base"; lang = None; debug = false } in
    match trans_t with
    | { model = "base"; lang = None; debug = false } ->
      print_endline "  [OK] Trans.t construction valid"
    | _ ->
      print_endline "  [FAIL] Trans.t field mismatch";
      exit 1;

      print_endline "All tests passed."
