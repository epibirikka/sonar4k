local base = {}

-- For BPMS, the sonar will change its speed depending on how fast the BPM is.
--

function base:new()
	self = setmetatable({
		timer = -2;
		notes = {};
		render_notes = {};
		press = {false, false, false, false};

		judgements = nil;
		
		user = true;	
	}, {__index=base})
	
	return self
end

function base:load_od(level)
	self.miss_window  = (500 - (20 * level)) / 1000

	self.judgments = {
		188 - (3 * level), -- early miss
		151 - (3 * level),
		127 - (3 * level),
		97 - (3 * level),
		64 - (3 * level),
		16
	}

	for i, v in ipairs(self.judgments) do
		self.judgments[i] = v / 1000
	end
end

function base:closest_note(track)
	local closest_note
	local current_time = math.huge

	for note in pairs(self.notes) do
		if note.track == track and note.time < current_time then
			closest_note = note
			current_time = note.time
		end
	end

	return closest_note
end

function base:closest_judgment(window)
	for i, this_window in ipairs(self.judgments) do
		if window > this_window then
			return i
		end
	end

	return #self.judgments
end

function base:score(judgment_index)
	print((
		{
			'miss';
			'bad';
			'good';
			'great';
			'perfect';
			'marvelous'
		}
	)[judgment_index], judgment_index)
end

function base:hit(track, released)
	local note = self:closest_note(track)

	if note == nil then
		return
	end

	local hit_window = math.abs(note.time - self.timer)
	
	if (note.time - self.timer) > self.miss_window then
		return
	end

	self:score(self:closest_judgment(hit_window))
	note.remove = true
end

function base:user_input()
	for i, key in ipairs({'z', 'x', 'n', 'm'}) do
		if lk.isDown(key) then
			if not self.press[i] then
				print(i)
				self:hit(i)
			end

			self.press[i] = true
		else
			if self.press[i] then
				
			end

			self.press[i] = false
		end	
	end
end

function base:update(dt)
	if self.user then
		self:user_input()
	end

	for note in pairs(self.notes) do
		local diff = note.time - self.timer
		local release_diff = note.release_time - self.timer

		if diff <= -self.miss_window then
			if note.is_hold then
				if not note.not_holded_miss then
					-- self:score(1)
				end

				note.not_holded_miss = true
				note.remove = release_diff <= -self.miss_window
			else
				-- self:score(1)
				note.remove = true
			end
		end

		-- render
		local render = self.render_notes[note]

		if render == nil and not note.remove then
			render = self:prepare_render_note(note)
			self.render_notes[note] = render
		end

		if note.remove then
			self.notes[note] = nil
		end
	end

	for note, render in pairs(self.render_notes) do
		render.appear_transition = render.appear_transition + ((1 - render.appear_transition) * (dt * 10))
	end
	
end

function base:prepare_render_note(note)
	local render = {
		note = note;
		appear_transition = 0;
		hit_transition = 0;
	}

	return render
end

return setmetatable(base, {__call=base.new})
