local base = {}

function base:buffer_notes(current_time, buffer_time_offset)
	local t = current_time + buffer_time_offset
	local notes = {}

	if #self.preloaded_notes >= self.preload_index then
		local item = self.preloaded_notes[self.preload_index]

		while item ~= nil and (item.time <= t) do
			table.insert(notes, item)
			self.preload_index = self.preload_index + 1
			item = self.preloaded_notes[self.preload_index]
		end
	end

	return notes
end

function base:new_note(track, time, release_time)
	release_time = release_time or -1

	local n_note = {
		time = time;
		render_time = time;
		is_hold = release_time > 0;
		release_time = release_time;
		track = track;
		remove = false;

		holding = true;
		not_holded_miss = false;
	}

	table.insert(self.preloaded_notes, n_note)
	return n_note
end

function base:reset()
	self.preload_index = 1
end

function base:new()
	self = setmetatable({
		timing_points = {};
		preloaded_notes = {};
		preload_index = 1;
		audio_filename = "";
	}, {__index=base})

	return self
end

return setmetatable(base, {__call=base.new})
