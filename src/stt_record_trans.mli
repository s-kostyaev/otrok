(* stt_record_trans.mli *)
(* Transcription functionality interface *)

type t = {
  model : string;
  lang : string option;
  debug : bool;
}

  val default_t : t
  val transcribe : t -> string -> string -> (string, [> `User_error ]) result
