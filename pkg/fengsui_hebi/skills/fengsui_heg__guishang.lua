local H = require "packages.fengsui.hegemony_util"

local guishang = fk.CreateSkill { name = "fengsui_heg__guishang" }

local function chooseKingdomTargets(room, player)
  local candidates = table.filter(room.alive_players, function(p)
    return p ~= player and p.kingdom ~= "unknown" and p.kingdom ~= "wild" and
      H.getKingdom(p) ~= H.getKingdom(player)
  end)
  if #candidates == 0 then return {} end
  local chosen = room:askToChoosePlayers(player, {
    targets = candidates, min_num = 1, max_num = 2,
    skill_name = guishang.name, prompt = "#fengsui_heg__guishang", cancelable = true,
  })
  -- 描述要求势力互不相同；玩家若选中同势力角色，只保留先选中的那个。
  local result, seen = {}, {}
  for _, p in ipairs(chosen) do
    local kingdom = H.getKingdom(p)
    if not seen[kingdom] then
      seen[kingdom] = true
      table.insert(result, p)
    end
  end
  return result
end

guishang:addEffect("active", {
  prompt = "#fengsui_heg__guishang",
  card_num = 0, target_num = 0,
  can_use = function(self, player)
    return player.phase == Player.Play and player:usedSkillTimes(self.name, Player.HistoryPhase) < 2
  end,
  card_filter = function() return false end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = chooseKingdomTargets(room, player)
    if #targets == 0 then return end
    local _, commandData = H.askToCommand(player, { tos = targets, skill_name = guishang.name })
    local succeeded = {}
    for _, p in ipairs(commandData and commandData.succeed_list or {}) do succeeded[p] = true end
    for _, to in ipairs(targets) do
      if to:isAlive() and player:isAlive() then
        local from, target_player
        if succeeded[to] then from, target_player = to, player else from, target_player = player, to end
        if from:isAlive() and target_player:isAlive() then
          room:useVirtualCard("befriend_attacking", nil, from, { from, target_player }, guishang.name, true)
        end
      end
    end
  end,
})

return guishang
