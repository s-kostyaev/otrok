(* stt_record_cmd.mli *)

type t = {
  output_path : string;
  duration : float;
  device : string;
  lang : string option;
  input_path : string option;
  transcript_path : string;
  debug : bool;
}

  val default_t : t
  val term : t Cmdliner.Term.t
  val info : Cmdliner.Cmd.info
  val cmd : t Cmdliner.Cmd.t
