-- usage: osascript notify_macos.applescript "<text>" ["<title>"] ["<sound name>"]
-- Text, title and sound come in through argv, so quotes/backslashes in the text need no escaping.
on run argv
	set theText to item 1 of argv
	set theTitle to "Study agent"
	if (count of argv) > 1 then
		if item 2 of argv is not "" then set theTitle to item 2 of argv
	end if
	if (count of argv) > 2 then
		if item 3 of argv is not "" then
			display notification theText with title theTitle sound name (item 3 of argv)
			return
		end if
	end if
	display notification theText with title theTitle
end run
