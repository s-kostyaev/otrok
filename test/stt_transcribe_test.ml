open Core

module T = Stt_record_lib.Stt_record_trans

let () =
  print_endline "Running stt_transcribe tests...";

  (* 1. Test default_t *)
  (match T.default_t with
  | { debug = false } ->
    print_endline "  [OK] default_t has debug=false"
  | _ ->
    print_endline "  [FAIL] default_t debug mismatch";
    exit 1);

  (* 2. Test record construction with all fields *)
  (let config : T.t = { model = "base"; lang = Some "ru"; debug = true } in
  match config with
  | { model = "base"; lang = Some "ru"; debug = true } ->
    print_endline "  [OK] Trans.t construction with all fields valid"
  | _ ->
    print_endline "  [FAIL] Trans.t field mismatch";
    exit 1);

  (* 3. Test record update syntax *)
  (let updated = { T.default_t with lang = Some "en" } in
  match updated with
  | { lang = Some "en"; debug = false } ->
    print_endline "  [OK] Record update preserves debug=false"
  | _ ->
    print_endline "  [FAIL] Record update mismatch";
    exit 1);

  print_endline "All transcribe tests passed."
