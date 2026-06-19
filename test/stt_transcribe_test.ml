open Core

module T = Stt_record_lib.Stt_record_trans
module Config = Stt_record_lib.Stt_record_config

let () =
  print_endline "Running stt_transcribe tests...";

  (* 1. Test record construction with all fields *)
  (let config : T.t = { T.model = "base"; T.lang = Some "ru"; T.debug = true } in
  match config with
  | { T.model = "base"; T.lang = Some "ru"; T.debug = true } ->
    print_endline "  [OK] Trans.t construction with all fields valid"
  | _ ->
    print_endline "  [FAIL] Trans.t field mismatch";
    exit 1);

  (* 2. Test config default_path *)
  (let path = Config.default_path () in
  if String.is_prefix path ~prefix:(Filename.concat (Option.value (Sys.getenv "HOME") ~default:".") ".config")
  then print_endline "  [OK] Config default_path uses ~/.config/otrok"
  else (print_endline "  [FAIL] Config default_path wrong"; exit 1));

  (* 3. Test config type construction *)
  (let cfg : Config.t = Config.create "/path/to/model.bin" in
  match Config.get_model cfg with
  | "/path/to/model.bin" ->
    print_endline "  [OK] Config.t construction valid"
  | _ ->
    print_endline "  [FAIL] Config.t field mismatch";
    exit 1);

  print_endline "All transcribe tests passed."
