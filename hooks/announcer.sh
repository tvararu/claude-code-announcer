#!/bin/sh

SOUNDS_DIR="${CLAUDE_ANNOUNCER_SOUNDS_DIR:-$HOME/.claude/claude-code-announcer/sounds}"
LOG_FILE="/tmp/claude-announcer-debug.log"
STATE_FILE="$HOME/.claude/claude-code-announcer/state"
TRIGGER_PATTERN="absolutely right"

play_sound() {
    sound_file="$1"
    if [ ! -f "$sound_file" ]; then
        echo "Sound file not found: $sound_file" >> "$LOG_FILE"
        return 1
    fi

    echo "Playing sound: $sound_file" >> "$LOG_FILE"

    case "$(uname -s)" in
        Darwin)
            afplay "$sound_file" &
            ;;
        Linux)
            if command -v paplay >/dev/null 2>&1; then
                paplay "$sound_file" &
            elif command -v aplay >/dev/null 2>&1; then
                aplay "$sound_file" &
            fi
            ;;
    esac
}

get_streak() {
    if [ -f "$STATE_FILE" ]; then
        now=$(date +%s)
        case "$(uname -s)" in
            Darwin)
                file_time=$(stat -f %m "$STATE_FILE")
                ;;
            Linux)
                file_time=$(stat -c %Y "$STATE_FILE")
                ;;
        esac

        age=$((now - file_time))

        if [ "$age" -gt 3600 ]; then
            echo "0"
        else
            cat "$STATE_FILE"
        fi
    else
        echo "0"
    fi
}

increment_streak() {
    streak=$(get_streak)
    streak=$((streak + 1))
    mkdir -p "$(dirname "$STATE_FILE")"
    echo "$streak" > "$STATE_FILE"
    echo "$streak"
}

echo "=== Hook triggered at $(date) ===" >> "$LOG_FILE"

INPUT=$(cat)
echo "Raw input: $INPUT" >> "$LOG_FILE"

TRANSCRIPT_PATH=$(printf '%s' "$INPUT" | jq -r '.transcript_path')
echo "Transcript path: $TRANSCRIPT_PATH" >> "$LOG_FILE"

if [ ! -f "$TRANSCRIPT_PATH" ]; then
    echo "Transcript file not found" >> "$LOG_FILE"
    exit 0
fi

LAST_MESSAGE=$(cat "$TRANSCRIPT_PATH" | \
    jq -s 'reverse | map(select(.type == "assistant" and .message.content[0].type == "text")) | .[0].message.content[0].text' -r)

echo "Last message: $LAST_MESSAGE" >> "$LOG_FILE"

if printf '%s' "$LAST_MESSAGE" | grep -qi "$TRIGGER_PATTERN"; then
    STREAK=$(increment_streak)
    echo "Trigger detected: positive response (Streak: $STREAK)" >> "$LOG_FILE"

    if [ "$STREAK" -ge 5 ]; then
        play_sound "$SOUNDS_DIR/monsterkill.wav"
        printf '🎮 MONSTER KILL! (Streak: %d)\n' "$STREAK"
    elif [ "$STREAK" -ge 4 ]; then
        play_sound "$SOUNDS_DIR/ultrakill.wav"
        printf '🎮 ULTRA KILL! (Streak: %d)\n' "$STREAK"
    elif [ "$STREAK" -ge 3 ]; then
        play_sound "$SOUNDS_DIR/multikill.wav"
        printf '🎮 MULTI KILL! (Streak: %d)\n' "$STREAK"
    elif [ "$STREAK" -ge 2 ]; then
        play_sound "$SOUNDS_DIR/doublekill.wav"
        printf '🎮 DOUBLE KILL! (Streak: %d)\n' "$STREAK"
    else
        play_sound "$SOUNDS_DIR/headshot.wav"
        printf '🎮 HEADSHOT!\n'
    fi
fi

exit 0
