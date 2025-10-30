# Claude Code Announcer

Unreal Tournament announcer sounds for Claude Code responses.

## What is this?

A Claude Code Stop hook that plays iconic UT announcer sounds when Claude confirms you're right. Build up kill streaks with consecutive correct responses!

## Kill Streak System

- **1st correct**: 🎮 HEADSHOT!
- **2nd consecutive**: 🎮 DOUBLE KILL!
- **3rd consecutive**: 🎮 MULTI KILL!
- **4th consecutive**: 🎮 ULTRA KILL!
- **5th+ consecutive**: 🎮 MONSTER KILL!

**Note**: Your streak automatically resets if more than 1 hour passes between correct responses.

## Requirements

- [Claude Code](https://claude.ai/code)
- `jq` - JSON processor
  - macOS: `brew install jq`
  - Linux: `apt install jq`
- Sound player (built-in on macOS, `paplay`/`aplay` on Linux)

## Installation

1. Clone this repository to `~/.claude/claude-code-announcer`:
```sh
git clone https://github.com/tvararu/claude-code-announcer ~/.claude/claude-code-announcer
cd ~/.claude/claude-code-announcer
```

2. Run the install script:
```sh
./install.sh
```

3. Verify installation:
```sh
claude
/hooks
```

You should see the announcer hook listed.

## Usage

Just use Claude Code normally! When Claude's response contains "absolutely right" (case-insensitive), you'll hear the announcer sound based on your current streak.

Example:
```
You: "Should I use const here?"
Claude: "You're absolutely right! Using const is the correct choice."
🎮 HEADSHOT!

You: "And this should be async?"
Claude: "Absolutely right! That function should be async."
🎮 DOUBLE KILL! (Streak: 2)
```

## Customization

### Change Trigger Phrase

Edit the `TRIGGER_PATTERN` variable at the top of `hooks/announcer.sh`:

```sh
TRIGGER_PATTERN="absolutely right"  # Change to whatever you want
```

The pattern is case-insensitive and matches anywhere in Claude's response.

### Reset Your Streak

```sh
rm ~/.claude/claude-code-announcer/state
```

## Development

```sh
mise test          # Run tests
mise shellcheck    # Lint shell scripts
mise ci            # Run both
```

## Troubleshooting

### No sound playing?

1. Check sound files exist:
```sh
ls -la ~/.claude/claude-code-announcer/sounds/
```

2. Test sound player:
```sh
afplay ~/.claude/claude-code-announcer/sounds/headshot.wav  # macOS
paplay ~/.claude/claude-code-announcer/sounds/headshot.wav  # Linux
```

### Hook not triggering?

Check debug logs:
```sh
tail -f /tmp/claude-announcer-debug.log
```

## How It Works

1. Claude Code calls the Stop hook after each response
2. Hook receives JSON with path to conversation transcript
3. Parses transcript to extract last assistant message
4. Checks for trigger pattern ("absolutely right")
5. Increments streak counter in `~/.claude/claude-code-announcer/state`
6. Plays corresponding sound based on streak level

## License

[WTFPL](LICENSE).
