# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Claude Code Announcer is a Claude Code Stop hook that plays Unreal Tournament announcer sounds based on response patterns. The hook runs after each Claude response, parses the conversation transcript, detects trigger phrases, tracks kill streaks, and plays corresponding sound effects.

## Architecture

### Hook Execution Flow

1. **Input**: Claude Code passes JSON via stdin containing `transcript_path`
2. **Transcript Parsing**: Hook reads the JSONL transcript and extracts the last assistant message
3. **Pattern Matching**: Regex patterns detect trigger phrases in the message text
4. **Streak Management**: Persistent state file tracks consecutive positive responses
5. **Sound Playback**: Appropriate sound plays based on current streak level (background process)

### Key Components

**hooks/announcer.sh**: Main hook script
- Receives JSON input from stdin with transcript path
- Uses `jq` to parse JSONL transcript format
- Maintains streak state in `~/.claude/claude-code-announcer/state`
- Logs debug info to `/tmp/claude-announcer-debug.log`
- Plays sounds asynchronously (background process with `&`)

**State Management**:
- Streak counter persists across hook invocations in `~/.claude/claude-code-announcer/state`
- Simple integer file: increment on positive triggers
- Auto-resets if file modification time is >1 hour old (3600 seconds)
- State survives Claude Code restarts

**Sound Selection Logic** (hooks/announcer.sh:73-88):
```
Streak 1: HEADSHOT!
Streak 2: DOUBLE KILL!
Streak 3: MULTI KILL!
Streak 4: ULTRA KILL!
Streak 5+: MONSTER KILL!
```

### Trigger Phrase Detection

Configurable via `TRIGGER_PATTERN` variable at the top of hooks/announcer.sh (line 6).

Default: "absolutely right" (case-insensitive, matches anywhere in the response text)

## Development Commands

### Testing
```sh
mise test
```
Runs full test suite with mock transcripts, verifies streak progression and trigger detection.

### Linting
```sh
mise shellcheck
```
Runs shellcheck on all shell scripts (hooks/announcer.sh, install.sh, test/test.sh).

### CI
```sh
mise ci
```
Runs both shellcheck and tests.

### Manual Testing
```sh
echo '{"transcript_path":"./test/positive.jsonl"}' | ./hooks/announcer.sh
```

### Debug Logs
```sh
tail -f /tmp/claude-announcer-debug.log
```

### Reset Streak
```sh
rm ~/.claude/claude-code-announcer/state
```

## Installation

Run `./install.sh` to:
- Set up hook in `~/.claude/settings.json`
- Verify dependencies (jq, sound players)
- Check for required sound files

Hook must be registered in Claude Code settings as a Stop hook:
```json
{
  "hooks": {
    "Stop": [{
      "hooks": [{
        "type": "command",
        "command": "$HOME/.claude/claude-code-announcer/hooks/announcer.sh"
      }]
    }]
  }
}
```

## Sound Files

Required files in `sounds/`:
- headshot.wav
- doublekill.wav
- multikill.wav
- ultrakill.wav
- monsterkill.wav

Sound files are bundled with the repository.

## Dependencies

- `jq`: JSON parsing (brew install jq / apt install jq)
- Sound player: `afplay` (macOS) or `paplay`/`aplay` (Linux)

## Transcript Format

Claude Code provides JSONL transcripts where each line is:
```json
{"type":"assistant","message":{"content":[{"type":"text","text":"message content"}]}}
```

Hook extracts last assistant message using jq filter:
```sh
jq -s 'reverse | map(select(.type == "assistant" and .message.content[0].type == "text")) | .[0].message.content[0].text' -r
```
