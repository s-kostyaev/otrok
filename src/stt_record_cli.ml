(* stt_record_cli.ml *)
(* CLI orchestration module *)

open Cmdliner
module C = Stt_record_lib.Stt_record_cmd
module R = Stt_record_lib.Stt_record_rec
module T = Stt_record_lib.Stt_record_trans
module Config = Stt_record_lib.Stt_record_config

let handle_transcription (cmd_args : C.t) audio_path =
  let config = Config.load ~path:cmd_args.config_path () in
  let model = Config.get_model config in
  if model = "" then (
    prerr_endline "Error: model path not configured.";
    prerr_endline ("Create " ^ cmd_args.config_path ^ " with a line like:");
    prerr_endline "  model=/path/to/whisper-base";
    exit 1)
  else if not (Sys.file_exists model) then (
    prerr_endline ("Error: model file not found: " ^ model);
    exit 1)
  else
    let trans_config = {
      T.model = model;
      T.lang = cmd_args.lang;
      T.debug = cmd_args.debug;
    } in
    let trans_result = T.transcribe trans_config audio_path cmd_args.transcript_path in
    match trans_result with
    | Ok text ->
      print_endline "Transcription saved to:";
      print_endline cmd_args.transcript_path;
      print_endline text
    | Error `User_error ->
      prerr_endline "Transcription failed!"

let handle_rec_error (msg : string) =
  prerr_endline ("Recording failed: " ^ msg)

let handle_input_mode (args : C.t) =
  match args.input_path with
  | Some input_file ->
    if args.debug then prerr_endline ("Transcribing input file: " ^ input_file);
    handle_transcription args input_file
  | None ->
    (* Normal mode: record from microphone, then transcribe *)
    let rec_args : R.t = {
      R.output_path = args.output_path;
      R.duration = args.duration;
      R.device = args.device;
      R.debug = args.debug;
    } in
    let rec_result = R.record rec_args args.output_path in
    match rec_result with
    | Ok () ->
      if args.debug then prerr_endline ("Recording saved to: " ^ args.output_path);
      handle_transcription args args.output_path
    | Error (`User_error msg) ->
      handle_rec_error msg

let handler : C.t -> unit =
  handle_input_mode

let term : unit Cmdliner.Term.t =
  Cmdliner.Term.(const handler $ C.term)

let info : Cmdliner.Cmd.info =
  Cmdliner.Cmd.info ~doc:"STT recording tool" "otrok"

let cmd : unit Cmdliner.Cmd.t =
  Cmdliner.Cmd.v info term

let main () : unit =
  ignore (Cmdliner.Cmd.eval cmd)
