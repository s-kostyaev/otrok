type t
  val create : string -> t
  val get_model : t -> string
  val load : ?path:string -> unit -> t
  val default_path : unit -> string
