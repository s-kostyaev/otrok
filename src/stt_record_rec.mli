(* stt_record_rec.mli *)
(* Recording functionality interface *)

type t = {
  output_path : string;
  duration : float;
  device : string;
}

  val list_devices : unit -> string list
val record : t -> string -> (unit, [> `User_error of string ]) result
