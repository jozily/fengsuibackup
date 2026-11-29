-- 余愠（贾褒）—— 原残愠旧版效果，独立为余愠技能
-- 锁定技，当你死亡后，游戏继续。杀死你的角色执行奖惩后明置主将，变为野心家。
-- 所有野心家获得〖枯根〗并依次移除或变更副将。
local H = require "packages.fengsui.hegemony_util"

local yuyun = fk.CreateSkill {
  name = "fengsui_heg__yuyun",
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
yuyun:addEffect(fk.Deathed, {
  global = true,
  -- 死亡时固定播第3句「吾虽今日身死……」，与残愠一致。
  audio_index = 3,
  can_trigger = function(self, _, target, player)
    return target == player and player:hasSkill(yuyun.name, false, true)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- fk.Deathed 属触发类效果，audio_index 字段不会被自动读取，需手动广播台词。
    player:broadcastSkillInvoke(yuyun.name, 3)
    local killer = data.killer
    if killer and killer ~= player then becomeWild(room, killer) end
    -- 所有野心家获得枯根，然后依次移除或变更副将；
    -- 变更副将会触发枯根（失去一点体力并摸两张牌）。
    for _, p in ipairs(room:getAlivePlayers()) do
      if p.dead then goto continue end
      if H.isWildPlayer(p) then
        if not p:hasSkill("fengsui_heg__kugen", false, true) then
          room:handleAddLoseSkills(p, "fengsui_heg__kugen")
        end
        local choice = room:askToChoice(p, {
          choices = { "fengsui_yuyun_remove", "fengsui_yuyun_change" },
          skill_name = yuyun.name,
          prompt = "#fengsui_yuyun_choice",
        })
        if choice == "fengsui_yuyun_remove" then
          if H.hasGeneral(p, true) then H.removeGeneral(p, true) end
        else
          H.transformGeneral(room, p, false, false, 1, yuyun.name)
        end
      end
      ::continue::
    end
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__yuyun"] = "余愠",
  [":fengsui_heg__yuyun"] = "锁定技，当你死亡后，游戏继续。杀死你的角色执行奖惩后明置主将，变为野心家。然后所有野心家获得〖枯根〗并移除或变更副将。",
  ["#fengsui_yuyun_choice"] = "余愠：请选择移除副将或变更副将（变更副将后失去一点体力并摸两张牌）",
  ["fengsui_yuyun_remove"] = "移除副将",
  ["fengsui_yuyun_change"] = "变更副将",
  ["$fengsui_heg__yuyun1"] = "野心家们，到了清算的时刻了，快做出选择吧！哈哈哈哈......",
  ["$fengsui_heg__yuyun2"] = "父执晋柄，不能全其家；女承王门，终难释此愠。",
  ["$fengsui_heg__yuyun3"] = "吾虽今日身死，定要让此怨永远萦绕汝心！",
  ["$fengsui_heg__yuyun4"] = "母氏尚在永年，女魂先归泉下；此生未奉晨昏，唯余长恨。",
}

return yuyun
