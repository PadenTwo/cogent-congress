from youtube_transcript_api import YouTubeTranscriptApi
import time
import json

video_ids = [ line.strip() for line in open("Database/video-ids/FY26_Markups_PL_video_ids.txt", "r", encoding="utf-8")]

# 2. Fetch transcripts
vid = video_ids[2]
try:
    #transcript = YouTubeTranscriptApi().fetch(vid)
    transcript_obj = YouTubeTranscriptApi().fetch(vid)
    print(transcript_obj[0])
    # Convert to list of dicts
    transcript_list = [{"start": snippet.start, "duration": snippet.duration, "text": snippet.text} 
                       for snippet in transcript_obj]
    

    with open(f"Database/transcripts/{vid}.json", "w", encoding="utf-8") as f:
        json.dump(transcript_list, f, ensure_ascii=False, indent=2)

    # Load JSON transcript
    with open(f"Database/transcripts/{vid}.json" , "r", encoding="utf-8") as f:
        transcript_data = json.load(f)

    # Print some basic info
    print("Total transcript entries:", len(transcript_data))
    print("Sample entries (first 5):")
    for entry in transcript_data[:5]:
        # Each entry is a dict, typically with 'text', 'start', 'duration'
        print(f"Start: {entry.get('start'):.2f}, Duration: {entry.get('duration'):.2f}, Text: {entry.get('text')}")

except Exception as e:
    print(f"No transcript for {vid}: {e}")

# for vid in video_ids:
#     time.sleep(2)
#     try:
#         transcript = YouTubeTranscriptApi().fetch(vid)
#         with open(f"{vid}.txt", "w", encoding="utf-8") as f:
#             for entry in transcript:
#                 f.write(f"{entry.start:.2f}: {entry.text}\n")
#         print(f"Saved transcript for {vid}")
#         print(transcript)
#     except Exception as e:
#         print(f"No transcript for {vid}: {e}")