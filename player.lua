local base = {}

-- For BPMS, the sonar will change its speed depending on how fast the BPM is.
--

_clap = la.newSource("clap.ogg", "static");

function base:new()
	self = setmetatable({
		timer = -2;
		notes = {};
		judgements = nil;
	}, {__index=base})
	
	return self
end

function base:load_od(level)
	self.judgements = {
		500 - (20 * level), -- lazy miss
		188 - (3 * level), -- early miss
		151 - (3 * level),
		127 - (3 * level),
		97 - (3 * level),
		64 - (3 * level),
		16
	}

	for i, v in ipairs(self.judgements) do
		self.judgements[i] = v / 1000
	end
end

function base:closest_note(track)

end

function base:update(dt)
	for _, note in ipairs(self.notes) do
		local diff = note.time - self.timer
		
		local clapped = diff <= 0

		if clapped and not note._clap then
			_clap:clone():play()
			note._clap = true
		end

		if note.is_hold and diff <= 0  then
			local release_diff = note.release_time - self.timer
			note.render_time = self.timer
			note.remove	= release_diff <= 0
		else
			note.remove	= diff <= -self.judgements[1]
		end
	end

	-- TODO: i should do a different approach than doing the while and this
	
	for i = #self.notes, 1, -1 do
		local note = self.notes[i]

		if note and note.remove then
			table.remove(self.notes, i)
		end
	end	
end

return setmetatable(base, {__call=base.new})
