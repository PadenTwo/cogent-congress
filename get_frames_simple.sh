#!/bin/bash

# Default values
START_TIME="01:00:00"
END_TIME="01:02:00"
SCENE_THRESHOLD="0.3"
OUTPUT_DIR="Database/frames"

# Check if video ID was provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <video_id> [start_time] [end_time] [scene_threshold] [output_dir]"
    echo "Example: $0 lQnpl1K8dVY"
    exit 1
fi

VIDEO_ID="$1"
START_TIME="${2:-$START_TIME}"
END_TIME="${3:-$END_TIME}"
SCENE_THRESHOLD="${4:-$SCENE_THRESHOLD}"
OUTPUT_DIR="${5:-$OUTPUT_DIR}"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

echo "Extracting frames from video ID: $VIDEO_ID"
echo "Time range: $START_TIME-$END_TIME"
echo "Scene threshold: $SCENE_THRESHOLD"
echo "Saving to: $OUTPUT_DIR/"

# Extract frames and capture showinfo output
yt-dlp -f "worstvideo" \
  "https://www.youtube.com/watch?v=${VIDEO_ID}" \
  --download-sections "*${START_TIME}-${END_TIME}" \
  -o - \
  | ffmpeg -i pipe:0 \
    -vf "select='gt(scene,${SCENE_THRESHOLD})',showinfo" \
    -fps_mode vfr \
    "${OUTPUT_DIR}/frame_%04d.jpg" \
    2> "${OUTPUT_DIR}/ffmpeg_log.txt"

# Parse ffmpeg log and rename files
if [ -f "${OUTPUT_DIR}/ffmpeg_log.txt" ]; then
    echo "Renaming files with PTS timestamps..."
    
    frame_num=1
    while IFS= read -r line; do
        if [[ $line == *"Parsed_showinfo"* && $line == *"pts_time:"* ]]; then
            # Extract pts_time using parameter expansion
            pts_part="${line#*pts_time:}"
            pts_time="${pts_part%% *}"
            
            old_file="${OUTPUT_DIR}/frame_$(printf "%04d" $frame_num).jpg"
            new_file="${OUTPUT_DIR}/frame_$(printf "%04d" $frame_num)_pts_${pts_time}.jpg"
            
            if [ -f "$old_file" ]; then
                mv "$old_file" "$new_file"
                echo "Renamed: $(basename "$old_file") -> $(basename "$new_file")"
            fi
            
            ((frame_num++))
        fi
    done < "${OUTPUT_DIR}/ffmpeg_log.txt"
    
    # Clean up log file
    rm "${OUTPUT_DIR}/ffmpeg_log.txt"
fi

echo "Frame extraction complete!"