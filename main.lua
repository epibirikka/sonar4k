lf = love.filesystem
lg = love.graphics
lw = love.window
la = love.audio

Song = require('song')
SongFile = require('songfile')
Filesystem = require('filesystem')
Player = require('player')
game = require('game')

function love.load()
	Filesystem:load()
	game:init()

	game:apply_song(Filesystem.songs[1]:generate_song(1))
end

function love.update(dt)
	game:update(dt)
end

function love.draw()
	game:draw()
end

function love.quit()
	Filesystem:handle_quit()
	return false
end
