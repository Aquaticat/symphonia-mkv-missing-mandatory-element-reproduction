// Probe each named Matroska or WebM file with Symphonia and print one line for it.
//
// The exit status is nonzero when any file is refused.

use std::env;
use std::fs::File;
use std::path::Path;
use std::process::ExitCode;

use symphonia::core::formats::probe::Hint;
use symphonia::core::formats::FormatOptions;
use symphonia::core::io::MediaSourceStream;
use symphonia::core::meta::MetadataOptions;

const FIXTURES: [&str; 14] = [
    "fixtures/missing-muxing-app.webm",
    "fixtures/missing-writing-app.webm",
    "fixtures/missing-track-uid.mkv",
    "fixtures/missing-seek-id.mkv",
    "fixtures/missing-seek-position.mkv",
    "fixtures/missing-cue-time.mkv",
    "fixtures/missing-cue-track-positions.mkv",
    "fixtures/missing-cue-track.mkv",
    "fixtures/missing-cue-cluster-position.mkv",
    "fixtures/missing-tag-name.mkv",
    "fixtures/missing-file-uid.mkv",
    "fixtures/missing-chapter-uid.mkv",
    "fixtures/missing-chapter-time-start.mkv",
    "fixtures/missing-chap-string.mkv",
];

fn main() -> ExitCode {
    let arguments: Vec<String> = env::args().skip(1).collect();
    let paths: Vec<String> = if arguments.is_empty() {
        FIXTURES.iter().map(|path| (*path).to_owned()).collect()
    } else {
        arguments
    };

    let mut refused = false;
    for path in paths {
        let file = match File::open(&path) {
            Ok(file) => file,
            Err(error) => {
                println!("{path}: open failed: {error}");
                refused = true;
                continue;
            }
        };
        let stream = MediaSourceStream::new(Box::new(file), Default::default());
        let mut hint = Hint::new();
        if let Some(extension) = Path::new(&path)
            .extension()
            .and_then(|value| value.to_str())
        {
            hint.with_extension(extension);
        }
        match symphonia::default::get_probe().probe(
            &hint,
            stream,
            FormatOptions::default(),
            MetadataOptions::default(),
        ) {
            Ok(format) => println!("{path}: OK tracks={}", format.tracks().len()),
            Err(error) => {
                println!("{path}: {error:?}");
                refused = true;
            }
        }
    }

    if refused {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}
