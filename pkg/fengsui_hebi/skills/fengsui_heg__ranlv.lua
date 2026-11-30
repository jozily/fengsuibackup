local H = require "packages.fengsui.hegemony_util"
local Util = require "packages.fengsui.pkg.fengsui_hebi.util"
local ranlv = fk.CreateSkill { name = "fengsui_heg__ranlv" }
ranlv:addEffect(fk.Damaged, { can_trigger = function(self, _, target, player, data) return target ~= nil and player:hasShownSkill(self.name) and H.getGeneralsRevealedNum(player) == 2 and data and data.card and data.card:isCommonTrick() and data.from end,
    on_use = function(self, _, target, player)
      local room = player.room
      local place = Util.getSkillPlace(player, self.name)
      if place ~= nil then player:hideGeneral(place) end
      player:setChainState(true)
      if target:isAlive() then target:setChainState(true) end
      -- 新版：不再要求「你已横置」，合璧对象直接锁定为本次受伤角色本人。
      if target:isAlive() and H.compareKingdomWith(player, target) then
        H.askToHebiOrTransform(room, target, self.name, true)
      end
    end })

return ranlv
