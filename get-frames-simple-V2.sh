#!/bin/bash

# get-frames-simple-V2.sh
# Extract frames from YouTube videos at scene changes with timestamp parsing
# Usage: ./get-frames-simple-V2.sh VIDEO_ID [START_TIME] [END_TIME] [SCENE_THRESHOLD] [OUTPUT_DIR]

set -euo pipefail

# Function to display usage
show_usage() {
    cat << EOF
Usage: $0 VIDEO_ID [START_TIME] [END_TIME] [SCENE_THRESHOLD] [OUTPUT_DIR] [QUALITY]
   or: $0 VIDEO_ID [OUTPUT_DIR]

Extract frames from YouTube videos at scene changes with accurate timestamps.

Arguments:
    VIDEO_ID        YouTube video ID (required)
    START_TIME      Start time in seconds or HH:MM:SS format (default: 0)
    END_TIME        End time in seconds or HH:MM:SS format (default: extract full video)
    SCENE_THRESHOLD Scene change threshold 0.0-1.0 (default: 0.3)
                   Lower = more sensitive (more frames), Higher = less sensitive (fewer frames)
    OUTPUT_DIR      Output directory for frames (default: ./frames_VIDEO_ID)
    QUALITY         JPEG quality: 2=highest, 5=high, 10=medium, 20=low, 31=worst (default: 3)
                   Or use 'png' for lossless PNG output

Quality Examples:
    2-3   = Highest quality (large files)
    4-5   = High quality (recommended)
    6-10  = Good quality
    15-20 = Medium quality
    25-31 = Low quality (small files)

Examples:
    $0 dQw4w9WgXcQ                              # Basic usage with defaults
    $0 dQw4w9WgXcQ ./my_output                  # Just video ID and output directory
    $0 dQw4w9WgXcQ 30 90                       # With time range
    $0 dQw4w9WgXcQ 30 90 0.3 ./my_frames 2     # Highest quality JPEGs
    $0 dQw4w9WgXcQ 30 90 0.3 ./my_frames png   # PNG output (lossless)

Dependencies:
    - yt-dlp
    - ffmpeg

EOF
}

# Function to check if a command exists
check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo "Error: $1 is not installed or not in PATH"
        echo "Please install $1 and try again"
        exit 1
    fi
}

# Function to validate time format
validate_time() {
    local time="$1"
    # Check if it's a number (seconds) or HH:MM:SS format
    if [[ "$time" =~ ^[0-9]+(\.[0-9]+)?$ ]] || [[ "$time" =~ ^[0-9]{1,2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?$ ]]; then
        return 0
    else
        echo "Error: Invalid time format '$time'. Use seconds (e.g., 30.5) or HH:MM:SS format"
        exit 1
    fi
}

# Function to validate scene threshold
validate_threshold() {
    local threshold="$1"
    if [[ "$threshold" =~ ^0(\.[0-9]+)?$|^1(\.0+)?$ ]]; then
        return 0
    else
        echo "Error: Scene threshold must be between 0.0 and 1.0"
        exit 1
    fi
}

# Function to validate quality setting
validate_quality() {
    local quality="$1"
    if [[ "$quality" == "png" ]]; then
        return 0
    elif [[ "$quality" =~ ^[0-9]+$ ]] && [[ "$quality" -ge 1 && "$quality" -le 31 ]]; then
        return 0
    else
        echo "Error: Quality must be a number between 1-31 or 'png'"
        echo "Lower numbers = higher quality (2-5 recommended)"
        exit 1
    fi
}

# Function to cleanup temporary files
cleanup() {
    echo "Cleaning up temporary files..."
    rm -f "$TEMP_LOG" "$TEMP_VIDEO" 2>/dev/null || true
}

# Set up error handling and cleanup
trap cleanup EXIT INT TERM

# Check for required arguments
if [[ $# -lt 1 ]]; then
    show_usage
    exit 1
fi

# Check dependencies
echo "Checking dependencies..."
check_command "yt-dlp"
check_command "ffmpeg"

# Parse arguments with more flexibility
VIDEO_ID="$1"

# Check if second argument looks like a directory path (contains / or doesn't look like time/number)
if [[ $# -ge 2 ]] && [[ "$2" =~ ^[./] || ! "$2" =~ ^[0-9:.]+ ]]; then
    # Second argument is output directory
    START_TIME="0"
    END_TIME=""
    SCENE_THRESHOLD="0.3"
    OUTPUT_DIR="$2"
    QUALITY="${3:-3}"
else
    # Traditional positional arguments
    START_TIME="${2:-0}"
    END_TIME="${3:-}"
    SCENE_THRESHOLD="${4:-0.3}"
    OUTPUT_DIR="${5:-./frames_${VIDEO_ID}}"
    QUALITY="${6:-3}"
fi

# Validate arguments
if [[ ! "$VIDEO_ID" =~ ^[a-zA-Z0-9_-]{11}$ ]]; then
    echo "Warning: '$VIDEO_ID' doesn't look like a standard YouTube video ID"
    echo "Continuing anyway..."
fi

validate_time "$START_TIME"
if [[ -n "$END_TIME" ]]; then
    validate_time "$END_TIME"
fi
validate_threshold "$SCENE_THRESHOLD"
validate_quality "$QUALITY"

# Set output format based on quality setting
if [[ "$QUALITY" == "png" ]]; then
    OUTPUT_FORMAT="png"
    OUTPUT_EXT="png"
    QUALITY_ARGS=""
else
    OUTPUT_FORMAT="image2"
    OUTPUT_EXT="jpg"
    QUALITY_ARGS="-qscale:v $QUALITY"
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Set up temporary files
TEMP_LOG=$(mktemp /tmp/ffmpeg_log.XXXXXX)
TEMP_VIDEO=$(mktemp /tmp/video.XXXXXX.mp4)

echo "Starting frame extraction for video ID: $VIDEO_ID"
echo "Start time: $START_TIME"
echo "End time: ${END_TIME:-'(full video)'}"
echo "Scene threshold: $SCENE_THRESHOLD"
echo "Output directory: $OUTPUT_DIR"
echo "Quality: $QUALITY $(if [[ "$QUALITY" == "png" ]]; then echo "(lossless PNG)"; else echo "(JPEG scale 1-31, lower=better)"; fi)"
echo

# Build yt-dlp command
YTDLP_CMD="yt-dlp -f 'best[height<=720]' --no-warnings -o - https://www.youtube.com/watch?v=$VIDEO_ID"

# Build time selection arguments for yt-dlp
if [[ -n "$END_TIME" ]]; then
    YTDLP_CMD="$YTDLP_CMD --download-sections \"*$START_TIME-$END_TIME\""
else
    if [[ "$START_TIME" != "0" ]]; then
        YTDLP_CMD="$YTDLP_CMD --download-sections \"*$START_TIME-\""
    fi
fi

echo "Downloading and processing video..."

# Build ffmpeg filter chain
FILTER_COMPLEX="select='gt(scene,$SCENE_THRESHOLD)',showinfo"

# Build complete command pipeline
FFMPEG_CMD="ffmpeg -i pipe:0 -vf \"$FILTER_COMPLEX\" -vsync vfr $QUALITY_ARGS -f $OUTPUT_FORMAT \"$OUTPUT_DIR/frame_%04d.$OUTPUT_EXT\""

echo "Running extraction pipeline..."
echo "Command: $YTDLP_CMD | $FFMPEG_CMD"
echo

# Execute the pipeline and capture ffmpeg output
eval "$YTDLP_CMD" | eval "$FFMPEG_CMD" 2> "$TEMP_LOG"

# Check if any frames were extracted
FRAME_COUNT=$(find "$OUTPUT_DIR" -name "frame_*.$OUTPUT_EXT" | wc -l)
if [[ $FRAME_COUNT -eq 0 ]]; then
    echo "No frames were extracted. This might be due to:"
    echo "1. Scene threshold too high ($SCENE_THRESHOLD)"
    echo "2. No scene changes detected in the specified time range"
    echo "3. Video download or processing error"
    echo
    echo "FFmpeg log (last 20 lines):"
    tail -n 20 "$TEMP_LOG"
    exit 1
fi

echo "Processing timestamps from ffmpeg log..."

# Parse timestamps from showinfo output and rename files
FRAME_NUM=1
while IFS= read -r line; do
    if [[ "$line" =~ pts_time:([0-9]+\.[0-9]+) ]]; then
        PTS_TIME="${BASH_REMATCH[1]}"
        PADDED_NUM=$(printf "%04d" $FRAME_NUM)
        OLD_FILE="$OUTPUT_DIR/frame_$PADDED_NUM.$OUTPUT_EXT"
        NEW_FILE="$OUTPUT_DIR/frame_${PADDED_NUM}_pts_${PTS_TIME}.$OUTPUT_EXT"
        
        if [[ -f "$OLD_FILE" ]]; then
            mv "$OLD_FILE" "$NEW_FILE"
            echo "Renamed frame $FRAME_NUM: pts_time=${PTS_TIME}s"
            ((FRAME_NUM++))
        fi
    fi
done < "$TEMP_LOG"

# Final count of processed frames
FINAL_COUNT=$(find "$OUTPUT_DIR" -name "frame_*_pts_*.$OUTPUT_EXT" | wc -l)

echo
echo "Frame extraction completed successfully!"
echo "Total frames extracted: $FINAL_COUNT"
echo "Output directory: $OUTPUT_DIR"
echo "Scene threshold used: $SCENE_THRESHOLD"

# Show some statistics
if [[ $FINAL_COUNT -gt 0 ]]; then
    echo
    echo "Sample output files:"
    ls "$OUTPUT_DIR"/frame_*_pts_*.$OUTPUT_EXT | head -5
    
    if [[ $FINAL_COUNT -gt 5 ]]; then
        echo "... and $((FINAL_COUNT - 5)) more files"
    fi
    
    # Show time range of extracted frames
    FIRST_PTS=$(ls "$OUTPUT_DIR"/frame_*_pts_*.$OUTPUT_EXT | head -1 | sed "s/.*_pts_\([0-9.]*\)\.$OUTPUT_EXT/\1/")
    LAST_PTS=$(ls "$OUTPUT_DIR"/frame_*_pts_*.$OUTPUT_EXT | tail -1 | sed "s/.*_pts_\([0-9.]*\)\.$OUTPUT_EXT/\1/")
    echo "Time range: ${FIRST_PTS}s to ${LAST_PTS}s"
fi

echo
echo "Done!"