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

local asserts = require 'testing.asserts'
local test_runner = require 'testing.test_runner'
local api = require 'levels.delayed_match'

local tests = {}

function tests.testChoices()
  local seen = {}
  local count = 0
  local scores = {}
  api._game = {addScore = function(_, value) scores[#scores + 1] = value end}

  for seed = 1, 128 do
    for _, side in ipairs{'north', 'south'} do
      scores = {}
      api:start(0, seed)
      local function spawn(slot)
        return api:updateSpawnVars{classname = slot}
      end
      local first, second = spawn('cue_one'), spawn('cue_two')
      local north, south = spawn('north'), spawn('south')
      local key = first.classname .. second.classname .. north.classname
      if not seen[key] then
        seen[key] = true
        count = count + 1
      end
      assert(north.classname ~= south.classname)
      asserts.EQ(api:pickup(tonumber(first.id)), -1)
      asserts.EQ(api:pickup(tonumber(second.id)), -1)
      assert(not api:hasEpisodeFinished(0))
      asserts.EQ(#scores, 0)

      local same = first.classname == second.classname
      local correct = same and 'strawberry_reward' or 'fungi_reward'
      local choice = spawn(side)
      api:pickup(tonumber(choice.id))
      assert(api:hasEpisodeFinished(0))
      api:pickup(tonumber(choice.id))
      asserts.EQ(#scores, 1)
      asserts.EQ(scores[1], choice.classname == correct and 1 or -1)
    end
  end
  asserts.EQ(count, 8)
end

return test_runner.run(tests)
