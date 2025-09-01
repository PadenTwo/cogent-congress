import subprocess
import json

def vid_id_list_from_playlist(playlist_url, file_name):
    cmd = ["yt-dlp", "-j", "--flat-playlist", playlist_url]
    result = subprocess.run(cmd, capture_output=True, text=True)

    video_ids = [json.loads(line)["id"] for line in result.stdout.strip().split("\n")]
    with open(f"Database/video-ids/{file_name}.txt", "w", encoding="utf-8") as f:
            for entry in video_ids:
                f.write(f"{entry}\n")