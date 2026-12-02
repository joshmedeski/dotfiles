#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Office Lights
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖
# @raycast.description Style the office lights
# @raycast.argument1 { "type": "text", "placeholder": "Describe lighting" }

# Documentation:
# @raycast.author joshmedeski
# @raycast.authorURL https://raycast.com/joshmedeski

export PATH="$HOME/go/bin:$HOME/.local/bin:/opt/homebrew/bin:$PATH"
sesh window connect --background --target "home assistant" --command "claude -p $(printf %q "$1") && exit"
