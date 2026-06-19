(* stt_record_config.ml *)
(* Configuration file parsing for otrok *)

open Core

type t = {
  model : string;
}

let create model = { model }
let get_model { model } = model

let default_path () =
  let home = match Sys.getenv "HOME" with
  | Some h -> h
  | None -> "."
  in
  Filename.concat (Filename.concat home ".config") "otrok/config"

let parse line =
  let trimmed = Stdlib.String.trim line in
  if String.is_empty trimmed || String.is_prefix trimmed ~prefix:"#"
  then None
  else
    match String.split trimmed ~on:'=' with
    | [key; value] ->
      Some (Stdlib.String.trim key, Stdlib.String.trim value)
    | _ ->
      None

let load ?(path = default_path ()) () =
  if not (Stdlib.Sys.file_exists path) then { model = "" }
  else
    let lines = In_channel.read_lines path in
    let rec loop acc = function
      | [] -> acc
      | line :: rest ->
	match parse line with
	| Some ("model", value) ->
          loop { model = value } rest
	| Some _ ->
          loop acc rest
	| None ->
          loop acc rest
    in
    loop { model = "" } lines
