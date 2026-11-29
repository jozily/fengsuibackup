local XUNGGUAN = "fengsui_heg__xunguan"
local REVEALED_MARK = "__fengsui_cimang_revealed"

local cimang = fk.CreateSkill { name = "fengsui_heg__cimang" }

cimang:addEffect(fk.GeneralRevealed, {
  can_trigger = function(self, _, target, player, data)
    -- 明全部（revealGenerals）的 data 同时带 m、d 两个键，只要其中之一是
    -- 荀灌就满足旧条件，导致荀灌早已明置、这次明的是另一张时也触发刺芒。
    -- 用标记保证同一张荀灌牌每次「由暗转明」只结算一次。
    return target == player and player:hasSkill(self.name) and data and
      (data.m == XUNGGUAN or data.d == XUNGGUAN) and
      player:getMark(REVEALED_MARK) == 0 and
      #player.room.draw_pile > 0
  end,
  on_cost = function(self, _, _, player)
    -- 无论是否发动，这次明置机会都消耗掉，避免明全部时反复弹询问。
    player.room:setPlayerMark(player, REVEALED_MARK, 1)
    return player.room:askToSkillInvoke(player, {
      skill_name = self.name, prompt = "#fengsui_heg__cimang-invoke",
    })
  end,
  on_use = function(self, _, _, player)
    local room = player.room
    local id = room.draw_pile[#room.draw_pile]
    if not id then return end
    room:obtainCard(player, id, true, fk.ReasonPrey, player, self.name)
    if player.dead or room:getCardOwner(id) ~= player then return end
    room:askToUseRealCard(player, {
      pattern = {id}, skill_name = self.name, cancelable = false,
      prompt = "#fengsui_heg__cimang-use",
      extra_data = { bypass_distances = true, bypass_times = true, extraUse = true },
    })
  end,
})

-- 荀灌被暗置后清除标记，下次再明置此武将牌可重新触发刺芒。
cimang:addEffect(fk.GeneralHidden, {
  global = true,
  can_refresh = function(self, _, target, player, data)
    return target == player and data == XUNGGUAN and player:getMark(REVEALED_MARK) ~= 0
  end,
  on_refresh = function(self, _, _, player)
    player.room:setPlayerMark(player, REVEALED_MARK, 0)
  end,
})

return cimang
