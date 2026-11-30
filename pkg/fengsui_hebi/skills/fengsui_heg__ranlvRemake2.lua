local H = require "packages.fengsui.hegemony_util"
local Util = require "packages.fengsui.pkg.fengsui_hebi.util"
local ranlv = fk.CreateSkill { name = "fengsui_heg__ranlvRemake2" }
ranlv:addEffect(fk.Damaged, { can_trigger = function(self, _, target, player, data) return target ~= nil and player:hasShownSkill(self.name) and H.getGeneralsRevealedNum(player) == 2 and data and data.card and data.card:isCommonTrick() and data.from end,
    on_use = function(self, _, target, player)
      local room = player.room
      local place = Util.getSkillPlace(player, self.name)
      local wasChained = player.chained
      if place ~= nil then player:hideGeneral(place) end
      player:setChainState(true)
      if target:isAlive() then target:setChainState(true) end
      if wasChained then
        local tos = table.filter(room.alive_players, function(p) return H.compareKingdomWith(p, player) end)
        if #tos > 0 then
          local selected = room:askToChoosePlayers(player, {
            targets = tos, min_num = 1, max_num = 1, skill_name = self.name,
            prompt = "#fengsui_heg__ranlvRemake2-change", cancelable = true,
          })
          if selected and selected[1] then H.askToHebiOrTransform(room, selected[1], self.name, true) end
        end
      else room:setPlayerMark(player, "fengsui_heg__ranlvRemake2_used", 1) end
    end })

return ranlv
