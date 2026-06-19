(* stt_record_cmd.ml *)
(* Command-line argument parsing for stt-record-ocaml *)

open Cmdliner

let format_timestamp () =
  let t = Unix.gettimeofday () in
  let tm = Unix.localtime t in
  Printf.sprintf "%04d-%02d-%02d_%02d%02d%02d"
    (tm.Unix.tm_year + 1900)
    (tm.Unix.tm_mon + 1)
    tm.Unix.tm_mday
    tm.Unix.tm_hour
    tm.Unix.tm_min
    tm.Unix.tm_sec

let default_transcript_name () =
  "transcript_" ^ format_timestamp () ^ ".txt"

let default_recording_name () =
  "recording_" ^ format_timestamp () ^ ".wav"

type t = {
  output_path : string;
  duration : float;
  device : string;
  lang : string option;
  input_path : string option;
  transcript_path : string;
  debug : bool;
  config_path : string;
}

let default_t = {
  output_path = default_recording_name ();
  duration = 60.0;
  device = ":0";
  lang = None;
  input_path = None;
  transcript_path = default_transcript_name ();
  debug = false;
  config_path = Stt_record_config.default_path ();
}

let info_output_path () =
  Arg.info ~doc:"Path to save the recording file." ~docv:"OUTPUT_PATH" ["output"]

let info_duration () =
  Arg.info ~doc:"Recording duration in seconds." ~docv:"DURATION" ["duration"]

let info_device () =
  Arg.info ~doc:"Audio device (e.g. :0, :1, 0:0)." ~docv:"DEVICE" ["device"]

let info_lang () =
  Arg.info ~doc:"Force language code (e.g. ru, en)." ~docv:"LANG" ["lang"]

let info_input_path () =
  Arg.info ~doc:"Input audio file to transcribe (skips recording)." ~docv:"AUDIO_FILE" ["input"]

let info_transcript_path () =
  Arg.info ~doc:"Path to save the transcript file." ~docv:"TRANSCRIPT_PATH" ["transcript"]

let info_debug () =
  Arg.info ~doc:"Print debug messages." ~docv:"DEBUG" ["debug"]

let info_config_path () =
  Arg.info ~doc:"Path to config file." ~docv:"CONFIG" ["config"]

let output_path_arg : string Arg.t =
  Arg.opt Arg.string default_t.output_path (info_output_path ())

let duration_arg : float Arg.t =
  Arg.opt Arg.float default_t.duration (info_duration ())

let device_arg : string Arg.t =
  Arg.opt Arg.string default_t.device (info_device ())

let lang_arg : string option Arg.t =
  Arg.opt (Arg.some Arg.string) None (info_lang ())

let input_path_arg : string option Arg.t =
  Arg.opt (Arg.some Arg.string) None (info_input_path ())

let transcript_path_arg : string Arg.t =
  Arg.opt Arg.string default_t.transcript_path (info_transcript_path ())

let debug_arg : bool Arg.t =
  Arg.flag (info_debug ())

let config_path_arg : string Arg.t =
  Arg.opt Arg.string default_t.config_path (info_config_path ())

let term : t Term.t =
  Term.(const (fun output_path duration device lang input_path transcript_path debug config_path ->
    { output_path; duration; device; lang; input_path; transcript_path; debug; config_path })
    $ Arg.value output_path_arg
    $ Arg.value duration_arg
    $ Arg.value device_arg
    $ Arg.value lang_arg
    $ Arg.value input_path_arg
    $ Arg.value transcript_path_arg
    $ Arg.value debug_arg
    $ Arg.value config_path_arg)

let info : Cmd.info =
  Cmd.info ~doc:"STT recording tool" "stt-record-ocaml"

let cmd : t Cmd.t =
  Cmd.v info term
