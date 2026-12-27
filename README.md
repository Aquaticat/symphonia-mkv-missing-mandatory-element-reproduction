# Symphonia 0.6.1 refuses a whole Matroska or WebM file when one mandatory element is missing

This repository supports a report to [pdeljanov/Symphonia](https://github.com/pdeljanov/Symphonia).

`fixtures/` holds one-second invented files: the controls `base.webm` and `base.mkv`, and one variant per element replaced by an EBML Void element.
`MuxingApp` and `WritingApp` are removed from `base.webm` first; then `TrackUID`, `SeekID`, `SeekPosition`, `CueTime`, `CueTrackPositions`, `CueTrack`, `CueClusterPosition`, `TagName`, `FileUID`, `ChapterUID`, `ChapterTimeStart` and `ChapString` are removed from `base.mkv`.

These elements are mandatory in the specification: RFC 9559 gives [MuxingApp](https://www.rfc-editor.org/rfc/rfc9559.html#section-5.1.2.13) and [WritingApp](https://www.rfc-editor.org/rfc/rfc9559.html#section-5.1.2.14) `minOccurs / maxOccurs: 1 / 1`, and gives every other element in the list `minOccurs: 1` in [section 5](https://www.rfc-editor.org/rfc/rfc9559.html#section-5).
Each variant therefore violates the specification, while `ffprobe` still reads the audio and stays silent.

```sh
cargo run --release --locked
ffprobe fixtures/missing-muxing-app.webm
```

Symphonia 0.6.1 prints one line per variant, in the order listed above, exits 1, and refuses every variant; the two controls open.
The first two lines and the last are:

```text
fixtures/missing-muxing-app.webm: DecodeError("mkv: missing info muxing app")
fixtures/missing-writing-app.webm: DecodeError("mkv: missing info writing app")
fixtures/missing-chap-string.mkv: DecodeError("mkv: missing chapter display name")
```

`ffprobe` exits 0 and prints no error for every file.
The expected behaviour, asserted by the workflow, is that the file opens.

`fixtures/` is committed and `generate-fixtures.sh` makes the files from nothing with `ffmpeg`, `mkvmerge`, `python3` and `void-element.py`.

Versions: Symphonia 0.6.1 (crate checksum `d015c5c0558864665894b3f4cbd95e10abb01b9c868e751c72670f326a56360e`), Rust 1.85.0, `ffmpeg` and `ffprobe` 6.1.1-3ubuntu5, `mkvmerge` v82.0, Python 3.12.3.
[`reproduce.yml`](.github/workflows/reproduce.yml) runs the steps with Symphonia 0.6.1 and with `pdeljanov/Symphonia` main at commit `a0fded45fa47152393f544ce1a65fa56c9b3a46a`.

Prepared with the help of an AI.
