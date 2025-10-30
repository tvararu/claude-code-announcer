#!/bin/sh

echo "🎮 Installing Claude Code Announcer..."

INSTALL_DIR="$HOME/.claude/claude-code-announcer"
CLAUDE_DIR="$HOME/.claude"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

mkdir -p "$INSTALL_DIR/hooks"
mkdir -p "$INSTALL_DIR/sounds"

if [ ! -f "$INSTALL_DIR/hooks/announcer.sh" ]; then
    echo "❌ Error: announcer.sh not found in $INSTALL_DIR/hooks/"
    echo "   Please ensure you've cloned the repository to $INSTALL_DIR"
    exit 1
fi

chmod +x "$INSTALL_DIR/hooks/announcer.sh"
echo "✅ Made announcer.sh executable"

if [ ! -f "$SETTINGS_FILE" ]; then
    cat > "$SETTINGS_FILE" << 'EOF'
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$HOME/.claude/claude-code-announcer/hooks/announcer.sh"
          }
        ]
      }
    ]
  }
}
EOF
    echo "✅ Created settings.json with Stop hook"
else
    echo "⚠️  Settings file exists at $SETTINGS_FILE"
    echo "   Add this hook configuration manually:"
    # shellcheck disable=SC2016
    echo '   "Stop": [{"hooks": [{"type": "command", "command": "$HOME/.claude/claude-code-announcer/hooks/announcer.sh"}]}]'
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "❌ jq not found. Install with:"
    echo "   macOS: brew install jq"
    echo "   Linux: apt install jq"
    exit 1
fi
echo "✅ jq is installed"

PLAYER_FOUND=0
case "$(uname -s)" in
    Darwin)
        if command -v afplay >/dev/null 2>&1; then
            PLAYER_FOUND=1
            echo "✅ Sound player found: afplay"
        fi
        ;;
    Linux)
        if command -v paplay >/dev/null 2>&1; then
            PLAYER_FOUND=1
            echo "✅ Sound player found: paplay"
        elif command -v aplay >/dev/null 2>&1; then
            PLAYER_FOUND=1
            echo "✅ Sound player found: aplay"
        fi
        ;;
esac

if [ "$PLAYER_FOUND" -eq 0 ]; then
    echo "⚠️  No sound player found"
fi

SOUND_COUNT=$(find "$INSTALL_DIR/sounds" -name "*.wav" -o -name "*.aiff" | wc -l | tr -d ' ')
if [ "$SOUND_COUNT" -eq 0 ]; then
    echo "⚠️  No sound files found in $INSTALL_DIR/sounds/"
    echo "   Required: headshot.wav, doublekill.wav, multikill.wav, ultrakill.wav, monsterkill.wav"
else
    echo "✅ Found $SOUND_COUNT sound file(s)"
fi

echo ""
echo "✅ Installation complete!"
echo ""
echo "Next steps:"
echo "1. Run: claude"
echo "2. Run: /hooks (to verify installation)"
echo "3. Ask Claude a question and see if you're right! 🎮"
