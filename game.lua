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
		table.insert(self.p1.notes, note)
	end
end

function m:calculate_draw_angle(time)
	return (time * 2) - (math.pi * 0.25)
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

	local _s_radius = 40
	local l_radius = 0
	local radiuses = {}

	lg.setColor(1, 1, 1)
	lg.setLineWidth(1)

	for layer = 1, 6 do
		l_radius = _s_radius + ((layer - 1) * 50)
		table.insert(radiuses, l_radius)
		lg.circle('line', 0, 0, l_radius)
	end


	for _, note in ipairs(self.p1.notes) do
		local radius = radiuses[note.track + 1] + 25

		if note._clap then
			lg.setColor(1, 0.2, 0.3)
		else
			lg.setColor(0.2, 0.1, 1)
		end

		if note.is_hold then
			lg.setLineWidth(15)
			lg.arc('line', 'open', 0, 0, radius, self:calculate_draw_angle(note.render_time), self:calculate_draw_angle(note.release_time))
			lg.setLineWidth(1)
		else
			local sin, cos = self:calculate_draw_circle(note.render_time)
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
