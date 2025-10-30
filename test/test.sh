#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR" || exit

export CLAUDE_ANNOUNCER_SOUNDS_DIR="$PROJECT_DIR/sounds"

echo "=== Claude Code Announcer Tests ==="
echo ""

rm -f ~/.claude/claude-code-announcer/state

echo "Test 1: No trigger (should be silent)"
echo '{"transcript_path":"'"$SCRIPT_DIR/no-trigger.jsonl"'"}' | ./hooks/announcer.sh 2>&1 | grep "🎮" || echo "  ✓ No output (correct)"
echo ""

echo "Test 2: Full kill streak progression"
rm -f ~/.claude/claude-code-announcer/state
for _ in 1 2 3 4 5 6; do
    echo '{"transcript_path":"'"$SCRIPT_DIR/positive.jsonl"'"}' | ./hooks/announcer.sh 2>&1 | grep "🎮"
done
echo ""

echo "Test 3: Verify streak persists"
STREAK=$(cat ~/.claude/claude-code-announcer/state 2>/dev/null || echo "0")
echo "  Current streak: $STREAK"
echo ""

echo "Test 4: Streak resets after 1 hour timeout"
mkdir -p ~/.claude/claude-code-announcer
echo "5" > ~/.claude/claude-code-announcer/state
touch -t 202301010000 ~/.claude/claude-code-announcer/state
echo '{"transcript_path":"'"$SCRIPT_DIR/positive.jsonl"'"}' | ./hooks/announcer.sh 2>&1 | grep "HEADSHOT" > /dev/null && echo "  ✓ Reset to HEADSHOT after timeout" || echo "  ✗ Failed to reset"
echo ""

echo "=== Tests Complete ==="
