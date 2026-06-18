(* stt_record_cli.ml *)
(* CLI orchestration module *)

open Cmdliner
module C = Stt_record_lib.Stt_record_cmd
module R = Stt_record_lib.Stt_record_rec
module T = Stt_record_lib.Stt_record_trans

let handle_transcription (cmd_args : C.t) audio_path =
  let trans_config = {
    T.default_t with
    lang = cmd_args.C.lang;
    debug = cmd_args.C.debug;
  } in
  let trans_result = T.transcribe trans_config audio_path cmd_args.C.transcript_path in
  match trans_result with
  | Ok text ->
    print_endline "Transcription saved to:";
    print_endline cmd_args.C.transcript_path;
    print_endline text
  | Error `User_error ->
    prerr_endline "Transcription failed!"

let handle_rec_error (msg : string) =
  prerr_endline ("Recording failed: " ^ msg)

let handle_input_mode (args : C.t) =
  match args.C.input_path with
  | Some input_file ->
    if args.C.debug then prerr_endline ("Transcribing input file: " ^ input_file);
    handle_transcription args input_file
  | None ->
    (* Normal mode: record from microphone, then transcribe *)
    let rec_args : R.t = {
      R.output_path = args.C.output_path;
      R.duration = args.C.duration;
      R.device = args.C.device;
      R.debug = args.C.debug;
    } in
    let rec_result = R.record rec_args args.C.output_path in
    match rec_result with
    | Ok () ->
      if args.C.debug then prerr_endline ("Recording saved to: " ^ args.C.output_path);
      handle_transcription args args.C.output_path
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
