module T = Stt_record_lib.Stt_record_trans

let () =
  let trans_config = {
    T.default_t with
    lang = None;
  } in
  let audio = "/tmp/test_sine.wav" in
  let transcript = "/tmp/test_transcript.txt" in
  let res = T.transcribe trans_config audio transcript in
  match res with
  | Ok text -> Printf.printf "Transcription:\n%s\n" text
  | Error `User_error -> Printf.eprintf "Transcription failed!\n"
