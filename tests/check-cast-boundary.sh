#!/bin/sh
# Fails if src/cast/ calls the Gradio JSON helpers instead of Cast.Utils.
# `using Gradio` stays allowed: CastService still returns Gradio messages.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

if [ ! -d src/cast ]; then
    echo "error: src/cast is missing" >&2
    exit 1
fi

# Match qualified and unqualified call sites, but not comments: cast-util.vala
# mentions Gradio.JsonUtil on purpose to explain why the copy exists.
status=0
matches=$(grep -rnE '\bJsonUtil\.' --include='*.vala' src/cast) || status=$?
if [ "$status" -gt 1 ]; then
    echo "error: cast-boundary grep failed" >&2
    exit 1
fi
matches=$(printf '%s\n' "$matches" |
    grep -vE ':[0-9]+:[[:space:]]*//' || true)
if [ -n "$matches" ]; then
    printf '%s\n' "$matches" >&2
    echo "error: src/cast must use Cast.Utils, not Gradio.JsonUtil" >&2
    exit 1
fi

echo "src/cast uses Cast.Utils"
