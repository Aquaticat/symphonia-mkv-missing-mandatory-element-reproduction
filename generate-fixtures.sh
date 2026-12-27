#!/bin/sh
# Make every file under fixtures/ from nothing.
# Needs ffmpeg, mkvmerge and python3.
set -eu
cd "$(dirname "$0")"
work=$(mktemp --directory)
trap 'rm -rf "$work"' EXIT

printf 'invented attachment alpha\n' > "$work/attachment-a.txt"
printf 'invented attachment beta\n' > "$work/attachment-b.txt"

printf '%s\n' \
  '<?xml version="1.0" encoding="UTF-8"?>' \
  '<Chapters>' \
  '  <EditionEntry>' \
  '    <EditionUID>42</EditionUID>' \
  '    <ChapterAtom>' \
  '      <ChapterUID>7</ChapterUID>' \
  '      <ChapterTimeStart>00:00:00.000000000</ChapterTimeStart>' \
  '      <ChapterDisplay>' \
  '        <ChapterString>Invented chapter</ChapterString>' \
  '        <ChapterLanguage>eng</ChapterLanguage>' \
  '      </ChapterDisplay>' \
  '    </ChapterAtom>' \
  '  </EditionEntry>' \
  '</Chapters>' \
  > "$work/chapters.xml"

printf '%s\n' \
  '<?xml version="1.0" encoding="UTF-8"?>' \
  '<Tags>' \
  '  <Tag>' \
  '    <Targets>' \
  '      <TargetTypeValue>50</TargetTypeValue>' \
  '    </Targets>' \
  '    <Simple>' \
  '      <Name>TITLE</Name>' \
  '      <String>Invented title</String>' \
  '    </Simple>' \
  '  </Tag>' \
  '</Tags>' \
  > "$work/tags.xml"

ffmpeg -y -hide_banner -loglevel error \
  -f lavfi -i testsrc2=size=16x16:rate=1:duration=1 \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=1 \
  -c:v libvpx-vp9 -b:v 2k -c:a libopus -ac 1 -b:a 6k -shortest "$work/base.webm"

ffmpeg -y -hide_banner -loglevel error \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=1 \
  -ac 1 -c:a libopus -b:a 6k "$work/audio.mka"

mkvmerge --quiet --output "$work/base.mkv" --chapters "$work/chapters.xml" \
  --global-tags "$work/tags.xml" \
  --attach-file "$work/attachment-a.txt" --attach-file "$work/attachment-b.txt" \
  "$work/audio.mka"

cp "$work/base.webm" fixtures/base.webm
cp "$work/base.mkv" fixtures/base.mkv

void() {
  python3 void-element.py "$1" "fixtures/$2" "$3"
}
void "$work/base.webm" missing-muxing-app.webm 4D80
void "$work/base.webm" missing-writing-app.webm 5741
void "$work/base.mkv" missing-track-uid.mkv 73C5
void "$work/base.mkv" missing-seek-id.mkv 53AB
void "$work/base.mkv" missing-seek-position.mkv 53AC
void "$work/base.mkv" missing-cue-time.mkv B3
void "$work/base.mkv" missing-cue-track-positions.mkv B7
void "$work/base.mkv" missing-cue-track.mkv F7
void "$work/base.mkv" missing-cue-cluster-position.mkv F1
void "$work/base.mkv" missing-tag-name.mkv 45A3
void "$work/base.mkv" missing-file-uid.mkv 46AE
void "$work/base.mkv" missing-chapter-uid.mkv 73C4
void "$work/base.mkv" missing-chapter-time-start.mkv 91
void "$work/base.mkv" missing-chap-string.mkv 85
