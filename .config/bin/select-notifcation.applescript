#!/usr/bin/osascript

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Select Notification
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🔔
# @raycast.packageName Developer Utils

# Documentation:
# @raycast.description Selects the first macOS notification, expanding a same-app stack first
# @raycast.author joshmedeski
# @raycast.authorURL https://raycast.com/joshmedeski

# Notes on the NotificationCenter accessibility tree:
#   - Notifications hang off: scroll area 1 of group 1 of group 1 of window 1.
#   - The shape varies with how many app cards are on screen:
#       * one app card  -> "group 1 of scroll area 1 ..." IS the notification leaf
#       * many app cards -> that group is a holder whose group 1..N are the leaves
#     so we descend group 1 repeatedly until we reach the first leaf.
#   - Same-app notifications collapse into ONE leaf whose actions are "press",
#     "Close"/"Clear All", plus one action per alternate BUTTON the notification
#     carries. alerter names its action button "Show", so performing "Show" here
#     reports @ACTIONCLICKED to alerter -- not the content click the caller wants.
#     Only "press" produces @CONTENTCLICKED.
#   - "press" on a collapsed stack expands it rather than opening anything; a
#     second "press" then opens the topmost (newest) notification. On a lone
#     notification the first "press" opens it outright, so a blind second press
#     would open whatever unrelated notification surfaced behind it. The leaf's
#     static text is used as an identity check: same text after the first press
#     means the stack merely expanded and a second press is warranted.

# Returns a reference to the first (topmost) notification leaf, or missing value.
on firstNotificationLeaf()
	tell application "System Events" to tell process "NotificationCenter"
		if (count of windows) is 0 then return missing value
		try
			set leaf to a reference to (group 1 of scroll area 1 of group 1 of group 1 of window 1)
			repeat while (count of groups of leaf) > 0
				set leaf to a reference to (group 1 of leaf)
			end repeat
			return leaf
		on error
			return missing value
		end try
	end tell
end firstNotificationLeaf

# Text of the leaf, used to tell "the stack expanded" apart from "the
# notification opened and a different one is now on top".
on leafIdentity(leaf)
	if leaf is missing value then return missing value
	tell application "System Events"
		try
			return (value of static texts of leaf) as string
		on error
			return missing value
		end try
	end tell
end leafIdentity

on pressLeaf(leaf)
	tell application "System Events"
		try
			perform (first action of leaf whose description is "press")
		on error
			try
				click leaf
			end try
		end try
	end tell
end pressLeaf

set leaf to firstNotificationLeaf()
if leaf is missing value then return
set beforeID to leafIdentity(leaf)

pressLeaf(leaf)
# Long enough for a stack's expand animation to settle. Pressing again while
# the cards are still in motion lands on two of them and opens both.
delay 1

# Nothing left on screen: the press opened a lone notification. Done.
set leaf to firstNotificationLeaf()
if leaf is missing value then return

# Same card still on top: the press only expanded a collapsed stack, so press
# again to open its topmost notification. A different card means the first
# press already opened one -- leave the rest alone.
if leafIdentity(leaf) is beforeID then pressLeaf(leaf)
