# otrok

Records speech from your microphone and transcribes it using OpenAI Whisper.
You can also point it at an existing audio file and skip the recording step.

## Why

I needed something quick to grab dictation on macOS without installing a
bloatware suite. Whisper already runs great via `whisper-cli`; otrok just
wraps the recording part (ffmpeg's `avfoundation` device) and glues the
two together.

## What it does

- Records audio from a mic (default: macOS device `:0`) or plays an
  existing WAV/MP3 file straight through Whisper
- Detects the spoken language automatically; override with `--lang`
- Stops recording early with `Ctrl+C` — saves whatever it captured so far
- Saves both the `.wav` and `.txt` files with timestamps in the filename
- Reads config from `~/.config/otrok/config`

## Prerequisites

- OCaml ≥ 5.4.0
- Dune ≥ 3.0
- FFmpeg (used for recording; `avfoundation` format on macOS)
- [whisper-cli](https://github.com/sjbr/whisper-cli) in your `PATH`

If Whisper isn't installed, otrok won't tell you about it until you try to
transcribe something.

## Installing

Build and run directly:

```bash
git clone https://github.com/sskostyaev/otrok.git
cd otrok
dune build
```

The executable ends up at `_build/default/otrok`.

To install system-wide via OPAM:

```bash
opam install .
```

## Configuring

otrok needs one thing: the path to your Whisper model.

```bash
mkdir -p ~/.config/otrok
cp etc/config.example ~/.config/otrok/config
```

Edit the file and set your model path:

```ini
# ~/.config/otrok/config
model = /path/to/your/whisper-base.en.bin
```

Missing config or an empty model field? otrok exits immediately with a
message telling you what's wrong.

## Usage

**Record and transcribe:**

```bash
./otrok
```

This records for 60 seconds from the default microphone, transcribes the
result, and saves both files with timestamps in the current directory.
Press `Ctrl+C` during recording to stop early — the partial file gets
saved and transcribed normally.

**Transcribe a file you already have:**

```bash
./otrok --input recording.wav --lang ru
```

**Record for a different amount of time or from a different device:**

```bash
./otrok --device :1 --duration 15 --output my_recording.wav
```

Use `--debug` to see what ffmpeg and whisper-cli are up to.

## CLI Options

| Flag | Description |
|------|-------------|
| `--config=PATH` | Config file location (default: `~/.config/otrok/config`) |
| `--debug` | Verbose output from ffmpeg and whisper-cli |
| `--device=NAME` | Audio input device (e.g. `:0`, `:1`) |
| `--duration=SEC` | Recording length in seconds (default: `60.0`) |
| `--input=FILE` | Audio file to transcribe instead of recording |
| `--lang=CODE` | Force language code (`ru`, `en`, etc.; default: auto-detect) |
| `--output=PATH` | Where to save the `.wav` recording |
| `--transcript=PATH` | Where to save the `.txt` output |

## License

MIT. See [LICENSE](./LICENSE).

## Author

Sergei Kostiaev <sskostyaev@gmail.com>
