-- Polaris opener — a thin macOS wrapper so .md files can be opened with (and
-- set as default to) Polaris from Finder. It forwards the file to the
-- installed CLI binary (~/.local/bin/polaris).
--
-- Interim: this exists because Polaris ships today as a Unix binary, not a
-- .app bundle. macOS default-app associations need a bundle that declares it
-- handles markdown — this is the smallest thing that does. The durable fix is
-- a proper signed/notarized Polaris.app (PLAN §5 Phase 5).

on run
	-- Double-clicking the app icon (no document): open an empty Polaris.
	launchPolaris("")
end run

on open theFiles
	-- Finder opened one or more documents with us: forward each path.
	repeat with f in theFiles
		launchPolaris(POSIX path of f)
	end repeat
end open

on launchPolaris(filePath)
	set binPath to (POSIX path of (path to home folder)) & ".local/bin/polaris"
	set cmd to quoted form of binPath
	if filePath is not "" then
		set cmd to cmd & " " & quoted form of filePath
	end if
	-- Background + detach so this wrapper can quit while Polaris keeps running.
	do shell script cmd & " > /dev/null 2>&1 &"
end launchPolaris
