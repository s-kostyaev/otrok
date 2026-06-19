(* stt_record_cmd.mli *)
(* Command-line argument parsing interface *)

open Cmdliner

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

val default_t : t
  val term : t Term.t
  val cmd : t Cmd.t
