# AI service test fixtures

All fixtures here are synthetic. None is real evidence or a recording of a real person.

## speech-en.wav

| | |
|---|---|
| Content | "The white car left the market near the bus stand. The driver called his brother and asked him to bring the bag." |
| Made with | eSpeak NG 1.52.0 (Ubuntu package `espeak-ng 1.52.0+dfsg-5build1`), voice `en-us`, speed 145 wpm |
| Converted | ffmpeg to 16 kHz mono 16-bit PCM WAV, bit-exact flags, metadata stripped |
| Duration | 7.8 s |
| SHA-256 | `093edad1c4819551be158ad9da0ed1e8f7d86754cfcf72faafa0e1478b6dc884` |
| Licence | eSpeak NG is GPL-3.0. The licence covers the program, not the audio it generates, so the clip can be committed and reused. |
| Made on | 2026-12-13 |

How it was made:

```sh
espeak-ng -v en-us -s 145 -w raw.wav "The white car left the market near the bus stand. The driver called his brother and asked him to bring the bag."
ffmpeg -y -i raw.wav -ac 1 -ar 16000 -c:a pcm_s16le -fflags +bitexact -flags:a +bitexact -map_metadata -1 speech-en.wav
```

`tests/test_content_speech.py` checks loosely: at least 80 % of the spoken words must appear in the transcript. On
2026-12-13 the pinned `faster-whisper-small` returned the sentence word for word. A synthetic voice is easier than real
field audio (noise, accents, mixed Hindi, Kannada and English), so this shows that the pipeline works. It does not
measure transcription accuracy.
