

local m = {songs={}}

function m:load()
	lf.setIdentity('sonar4k')

	if not lf.getInfo('songs') then
		lf.createDirectory('songs')
	end

	for _, path in ipairs(lf.getDirectoryItems('songs')) do
		local n_songfile = SongFile(("songs/%s"):format(path))
		table.insert(self.songs, n_songfile)
		break
	end
end

function m:handle_quit()
	for _, song in ipairs(self.songs) do
		for _, difficulty in ipairs(song.difficulties) do
			difficulty:close()
		end
	end
end

return m
