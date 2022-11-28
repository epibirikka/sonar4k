local base = {}

function base.sep_colon(s)
	return s:match('(%w+): ?(.+)')
end

function base:load_metadata()
	local file = self.difficulties[1]

	local general_hitted = false
	local metadata_hitted = false

	for line in file:lines() do
		if line == '[General]' and not general_hitted then
			general_hitted = true
		end
		
		if line == '[Metadata]' and not metadata_hitted then
			metadata_hitted = true
		end

		if general_hitted then
			if line == '' then
				general_hitted = false
			else
				local property, value = base.sep_colon(line)
				
				if property == 'AudioFilename' then
					self.audio_filename = self.path .. "/" .. value
				end
			end
		end

		if metadata_hitted then
			if line == '' then
				break
			else
				local property, value = base.sep_colon(line)

				if property == 'TitleUnicode' then
					self.song_name = value
				elseif property == 'ArtistUnicode' then
					self.artist_name = value
				end
			end
		end
	end

	file:seek(0)
end

function base:generate_song(difficulty_index)
	local file = self.difficulties[difficulty_index]

	if file == nil then
		print("invalid index:", difficulty_index)
		return
	end

	local song = Song()

	local lines = file:lines()
	local _l_line = ""

	 repeat
		_l_line = lines()
	 until _l_line == '[TimingPoints]'
	
	 -- TODO: read timingpoints
	 
	 repeat
		_l_line = lines()
	 until _l_line == '[HitObjects]'

	 for line in lines do
	 	 if line ~= '' then
			local position_str = 0
			local time_str = 0
			local release_str = 0
			
	 	 	position_str, time_str, release_str = line:match('(%d+),%d+,(%d+),%d+,%d+,(%d+)')
			
			-- TIL apparently, LUA PATTERNS return a number if you do \d
			song:new_note(math.floor(position_str * 4 / 512) + 1, time_str / 1000, release_str / 1000)
	 	 end
	 end

	 song.audio_filename = self.audio_filename
	 return song
end

function base:new(path)
	assert(lf.getInfo(path) ~= nil, "invalid path: " .. path)

	local difficulties = {}

	for _, file in ipairs(lf.getDirectoryItems(path)) do
		local ext = file:match('%.(%w+)$')
		
		if ext ~= nil and ext == "osu" then
			table.insert(difficulties, lf.newFile(path..'/'..file))
		end
	end

	self = setmetatable({
		song_name = "";
		artist_name = "";
		audio_filename = "";
			
		path = path;
		difficulties = difficulties;
	}, {__index=base})

	self:load_metadata()


	return self
end

return setmetatable(base, {__call=base.new})
