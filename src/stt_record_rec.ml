(* stt_record_rec.ml *)
(* Recording functionality using ffmpeg *)

type t = {
  output_path : string;
  duration : float;
  device : string;
  debug : bool;
}

let list_devices : unit -> string list =
  fun () ->
    let tmp_file = Filename.temp_file "stt" ".txt" in
    let cmd = Printf.sprintf "ffmpeg -list_devices true -f avfoundation -i dummy > %s 2>&1" (Printf.sprintf "%S" tmp_file) in
    ignore (Sys.command cmd);
    let ic = open_in tmp_file in
    let output = In_channel.input_all ic in
    close_in ic;
    ignore (Sys.command (Printf.sprintf "rm %s" (Printf.sprintf "%S" tmp_file)));
    let lines = String.split_on_char '\n' output in
    let bracket_char = Char.chr 91 in
    let filtered_lines = List.filter (fun line ->
      String.exists (fun c -> c = bracket_char) line) lines in
    let strip_char = function '[' | ']' -> true | _ -> false in
    let stripped_lines = List.map (fun line ->
      let len = String.length line in
      let rec trim_start i =
        if i < len && strip_char (String.get line i) then trim_start (i + 1)
        else i
      and trim_end j =
        if j >= 0 && strip_char (String.get line j) then trim_end (j - 1)
        else j
      in
      let i = trim_start 0 and j = trim_end (len - 1) in
      if i > j then ""
      else String.sub line i (j - i + 1)) filtered_lines in
    List.rev (List.fold_left (fun acc line ->
      if List.mem line acc then acc
      else line :: acc) [] stripped_lines)

let record : t -> string -> (unit, [> `User_error of string ]) result =
  fun args output_path ->
    let duration_flag =
      if args.duration > 0. then
        ["-t"; Printf.sprintf "%.1f" args.duration]
      else
        [] in
    let ffmpeg_cmd =
      [ "ffmpeg"
        ; "-y"
        ; "-f"
        ; "avfoundation"
        ; "-framerate"
        ; "1"
        ; "-i"
        ; args.device
      ]
      @ duration_flag
      @ [ output_path ] in
    let quiet_redirect = if args.debug then "" else " 2>/dev/null" in
    let cmd_str = String.concat " " ffmpeg_cmd ^ quiet_redirect in
    let exit_code = Sys.command cmd_str in
    match exit_code with
    | 0 -> Ok ()
    | _ -> begin
      (* Check if file was created and has content (e.g. SIGINT case) *)
      if Sys.file_exists output_path then
        let size = (Unix.stat output_path).Unix.st_size in
        if size > 0 then Ok ()
        else Error (`User_error "Recording failed: file is empty")
      else
        Error (`User_error "Recording failed")
    end
