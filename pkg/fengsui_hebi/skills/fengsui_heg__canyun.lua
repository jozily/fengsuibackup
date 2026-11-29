-- 残愠（贾褒）—— 旧版存档 Remake（已由合并版 init.lua 中的新版残愠取代挂载）
-- 锁定技，你死亡后，杀死你的角色于执行奖惩后明置主将并变为野心家，
-- 然后所有野心家角色依次选择一项：1.移除副将并失去一点体力；2.获得〖枯根〗。
local H = require "packages.fengsui.hegemony_util"

local canyunRemake = fk.CreateSkill {
  name = "fengsui_heg__canyunRemake",
  tags = { Skill.Compulsory },
  related_skills = { "fengsui_heg__kugen" },
}

local function becomeWild(room, player)
  if not player or player.dead then return false end
  if player.general == "anjiang" then
    player:revealGeneral(false)
  end
  if H.isWildPlayer(player) then return false end
  room:setPlayerMark(player, "__heg_wild", 1)
  room:setPlayerProperty(player, "kingdom", "wild")
  H.wildChooseKingdom(player, player.general)
  return true
end

-- 奖惩在 fk.BuryVictim 结算（含除虫的 ignorePunishment），变野心家须放到其后的 fk.Deathed。
canyunRemake:addEffect(fk.Deathed, {
  global = true,
  can_trigger = function(self, _, target, player)
    return target == player and player:hasSkill(canyunRemake.name, false, true)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local killer = data.killer
    if killer and killer ~= player then becomeWild(room, killer) end
    for _, p in ipairs(room:getAlivePlayers()) do
      if p.dead then goto continue end
      if H.isWildPlayer(p) then
        local choice = room:askToChoice(p, {
          choices = { "fengsui_heg__canyunRemake_remove", "fengsui_heg__canyunRemake_gain" },
          skill_name = canyunRemake.name,
          prompt = "#fengsui_heg__canyunRemake-choice",
        })
        if choice == "fengsui_heg__canyunRemake_remove" then
          if H.hasGeneral(p, true) then
            H.removeGeneral(p, true)
          end
          room:loseHp(p, 1, canyunRemake.name)
        else
          room:handleAddLoseSkills(p, "fengsui_heg__kugen")
        end
      end
      ::continue::
    end
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__canyunRemake"] = "残愠",
  [":fengsui_heg__canyunRemake"] = "锁定技，你死亡后，杀死你的角色于执行奖惩后明置主将并变为野心家，然后所有野心家角色依次选择一项：1.移除副将并失去一点体力；2.获得〖枯根〗。",
  ["#fengsui_heg__canyunRemake-choice"] = "残愠：请选择一项",
  ["fengsui_heg__canyunRemake_remove"] = "移除副将并失去一点体力",
  ["fengsui_heg__canyunRemake_gain"] = "获得〖枯根〗",
}

return canyunRemake
