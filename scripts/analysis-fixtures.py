"""Synthetic fixtures for `make analysis-check` (P2.3): no real evidence, generated fresh each run.

notice.jpg  — clear type with a plate and a phone number, EXIF capture time and software tag
clip.mp4    — 6 s test pattern with three scene changes and a tone on the audio track
notes.txt   — free text with phone, email, UPI, IMEI, IP and vehicle numbers
"""

from __future__ import annotations

import io
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
font_path = Path(__file__).resolve().parents[1] / "packages/design-tokens/fonts/Inter-Variable.ttf"
font = ImageFont.truetype(str(font_path), 54)

im = Image.new("RGB", (900, 360), (238, 236, 230))
d = ImageDraw.Draw(im)
d.text((40, 60), "KA 09 AB 1234", fill=(20, 20, 20), font=font)
d.text((40, 180), "Call 9876543210", fill=(20, 20, 20), font=font)
exif = Image.Exif()
exif[0x8769] = {0x9003: "2026:12:01 14:03:11"}
exif[0x0131] = "LawVault fixture"
buf = io.BytesIO()
im.save(buf, "JPEG", quality=95, exif=exif)
(out / "notice.jpg").write_bytes(buf.getvalue())

(out / "notes.txt").write_text(
    "Informant notes (synthetic). Suspect phone +91 98765 43210, alt 08123456789.\n"
    "Mail ravi.k@example.org, paid via ravi@okaxis. Handset IMEI 490154203237518.\n"
    "Seen leaving in MH12DE1433 towards KA 09 AB 1234; router 192.168.1.20.\n",
    encoding="utf-8",
)

scenes = []
for i, color in enumerate(["0x101820", "0xf0f0e0", "0x505050"]):  # far apart in luma: clear cuts
    scenes.append(f"color=c={color}:s=640x360:d=2,drawtext=text='SCENE {i + 1}':fontsize=64:"
                  f"fontcolor=white:x=40:y=150:fontfile={font_path}")
filter_inputs = ";".join(f"{s}[v{i}]" for i, s in enumerate(scenes))
subprocess.run(  # noqa: S603
    [
        "ffmpeg", "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
        "-f", "lavfi", "-i", "sine=frequency=440:duration=6",
        "-filter_complex", f"{filter_inputs};[v0][v1][v2]concat=n=3:v=1:a=0[v]",
        "-map", "[v]", "-map", "0:a", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-c:a", "aac", "-shortest",
        str(out / "clip.mp4"),
    ],
    check=True,
)
print(f"fixtures in {out}")
