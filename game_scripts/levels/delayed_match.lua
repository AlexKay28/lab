--[[

This program is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 2 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License along
with this program; if not, write to the Free Software Foundation, Inc.,
51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
]]

-- Compare two fruit cues, then choose strawberry for same or fungi for different.
local make_map = require 'common.make_map'
local pickups = require 'common.pickups'
local random = require 'common.random'
local custom_observations = require 'decorators.custom_observations'
local setting_overrides = require 'decorators.setting_overrides'
local game = require 'dmlab.system.game'

local api = {_game = game}
local IDS = {cue_one = '1', cue_two = '2', north = '3', south = '4'}

-- The bends hide previous cues from the next cue and from the junction.
local ENTITY_LAYER = [[
*************
*P   X     **
********** **
********** **
*     Y    **
* ***********
* *********L*
* ********* *
* ********* *
*           *
*********** *
*********** *
***********R*
*************
]]

function api:init(params)
  make_map.seedRng(1)
  self._map = make_map.makeMap{
      mapName = 'delayed_match',
      mapEntityLayer = ENTITY_LAYER,
      pickups = {X = 'cue_one', Y = 'cue_two', L = 'north', R = 'south'},
  }
end

function api:start(episode, seed)
  random:seed(seed)
  local cues = {'apple_reward', 'lemon_reward'}
  local first = random:choice(cues)
  local second = random:choice(cues)
  local same = 'strawberry_reward'
  local different = 'fungi_reward'
  local north, south = same, different
  if random:uniformInt(0, 1) == 1 then
    north, south = south, north
  end
  self._items = {cue_one = first, cue_two = second, north = north, south = south}
  self._target = first == second and same or different
  self._finished = false
end

function api:nextMap()
  return self._map
end

function api:updateSpawnVars(vars)
  local slot = vars.classname
  if slot == 'info_player_start' then
    vars.angle = '0'
    vars.randomAngleRange = '0'
  elseif self._items[slot] then
    vars.classname = self._items[slot]
    vars.id = IDS[slot]
  end
  return vars
end

function api:createPickup(classname)
  return pickups.defaults[classname]
end

-- Returning a respawn time overrides the built-in reward for each fruit.
function api:pickup(id)
  if not self._finished and (id == 3 or id == 4) then
    local choice = id == 3 and self._items.north or self._items.south
    self._game:addScore(choice == self._target and 1 or -1)
    self._finished = true
  end
  return -1
end

function api:hasEpisodeFinished(timeSeconds)
  return self._finished
end

custom_observations.decorate(api)
setting_overrides.decorate{
    api = api,
    apiParams = {episodeLengthSeconds = 60},
    decorateWithTimeout = true,
}

return api
