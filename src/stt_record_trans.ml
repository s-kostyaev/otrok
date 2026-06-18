(* stt_record_trans.ml *)
(* Transcription functionality using whisper-cli *)

type t = {
  model : string;
  lang : string option;
  debug : bool;
}

let default_model_path = "/Users/sergeykostyaev/projects/career/models/ggml-large-v3-turbo.bin"

let default_t = { model = default_model_path; lang = None; debug = false }

let transcribe : t -> string -> string -> (string, [> `User_error ]) result =
  fun args audio_path transcript_path ->
    (* Capture stdout via a temp file, like reference script's grep/tee approach *)
    let tmp_file = Filename.temp_file "stt" ".txt" in
    let lang = match args.lang with
    | Some l -> l
    | None -> "auto" in
    (* Use short flags like reference: -m <model> -f <audio> -l <lang> *)
    (* whisper-cli prints transcript to stdout with timestamps like [00:00.000 --> 00:03.000] text *)
    (* In debug mode, show stderr; in quiet mode, redirect stderr to /dev/null *)
    let redirect = if args.debug then "2>&1" else "2>/dev/null" in
    let cmd = Printf.sprintf "whisper-cli -m %s -f %s -l %s -ng %s | grep -E '^\\[' | sed 's/^[[:space:]]*//' > %s"
      (Printf.sprintf "%S" args.model)
      (Printf.sprintf "%S" audio_path)
      lang
      redirect
      (Printf.sprintf "%S" tmp_file) in
    let exit_code = Sys.command cmd in
    match exit_code with
    | 0 -> begin
      let ic = open_in tmp_file in
      let content = In_channel.input_all ic in
      close_in ic;
      ignore (Sys.command (Printf.sprintf "rm %s" (Printf.sprintf "%S" tmp_file)));
      (* Write transcript to the specified file *)
      let oc = open_out transcript_path in
      output_string oc content;
      close_out oc;
      Ok content
    end
    | _ -> begin
      ignore (Sys.command (Printf.sprintf "rm %s" (Printf.sprintf "%S" tmp_file)));
      Error `User_error
    end
