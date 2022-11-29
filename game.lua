local m = {
	audio = nil;
	p1 = nil;
	song = nil;
}

function m:update(dt)
	self.p1.timer = self.audio:tell()
	self.p1:update(dt)

	if self.p1.timer >= 0 and self.audio and not self.audio:isPlaying() then
		self.audio:play()
	end

	for _, note in ipairs(self.song:buffer_notes(self.p1.timer, 2)) do
		self.p1.notes[note] = note
	end
end

function m:calculate_draw_angle(time)
	return (time * 0.75) - (math.pi * 0.25)
end

function m:calculate_draw_circle(time)
	local _tcal = self:calculate_draw_angle(time)
	return math.sin(_tcal), math.cos(_tcal)
end

function m:draw()
	lg.push()

	local t = self.p1.timer

	local width, height = lg.getDimensions()
	lg.translate(width*0.5, height*0.5)

	local _s_radius = 20
	local l_radius = 0
	local radiuses = {}

	lg.setColor(1, 1, 1)
	lg.setLineWidth(1)

	for layer = 1, 6 do
		l_radius = _s_radius + ((layer - 1) * 50)
		table.insert(radiuses, l_radius)
		lg.circle('line', 0, 0, l_radius)
	end

	for note, settings in pairs(self.p1.render_notes) do
		local opacity = note.is_hold and 1 or (settings.appear_transition)
		
		local radius = radiuses[4 - note.track + 2] + 25
		
		lg.setColor(unpack(({{1, 0, 0, opacity}, {0, 1, 0, opacity}, {0, 1, 1, opacity}, {1, 1, 0, opacity}})[note.track]))

		local sin, cos = self:calculate_draw_circle(note.render_time)
		lg.circle('fill', cos * radius, sin * radius, 10 * (note.is_hold and 1 or settings.appear_transition))

		if note.is_hold then
			lg.setLineWidth(20)
			lg.arc('line', 'open', 0, 0, radius, self:calculate_draw_angle(note.render_time), self:calculate_draw_angle(note.render_time + (note.release_time - note.render_time) * settings.appear_transition))
			lg.setLineWidth(1)
		
			sin, cos = self:calculate_draw_circle(note.release_time)
			lg.circle('fill', cos * radius, sin * radius, 10)
		end
	end
	
	lg.setColor(1, 1, 1)
	lg.setLineWidth(1)
	lg.line(-l_radius, 0, -_s_radius, 0)
	lg.line(_s_radius, 0, l_radius, 0)
	
	lg.line(0, -_s_radius, 0, -l_radius)
	lg.line(0, _s_radius, 0, l_radius)

	-- TODO: i should make sync to bpm for cool stuff
	local sin, cos = self:calculate_draw_circle(t)

	lg.setColor(1, 0, 0)
	lg.setLineWidth(5)
	lg.line(cos * _s_radius, sin * _s_radius, cos * l_radius, sin * l_radius)

	lg.pop()
end

function m:apply_song(song)
	self.song = song
	self.song:reset()
	self.audio = la.newSource(self.song.audio_filename, "stream")
	self.audio:setVolume(0.5)
	self.p1:load_od(5)
end

function m:init()
	self.p1 = Player()
end

return m
