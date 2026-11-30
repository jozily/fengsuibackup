local H = require "packages.fengsui.hegemony_util"

local shenqing = fk.CreateSkill { name = "fengsui_heg__shenqingRemake4" }

-- X 为场上所有角色持有的珠联璧合标记总数。
local function companionMarkCount(room)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    n = n + (tonumber(p:getMark("@!!companion")) or 0)
  end
  return n
end

-- 新版：受到伤害后 / 出牌阶段开始时，令一名同势力角色合璧或摸 X+1 张牌。
local function commonCost(self, event, player)
  local room = player.room
  local x = companionMarkCount(room)
  local drawNum = x + 1
  -- 选项文本写成「键:::参数」，客户端 processPrompt 会把 %arg 换成实际数字，
  -- 这样摸牌项显示的是本局此刻的张数，而不是一个固定的 X。
  local drawChoice = ("fengsui_heg__shenqingRemake4_draw:::%d"):format(drawNum)
  local choices = { "fengsui_heg__shenqingRemake4_hebi", drawChoice }
  -- 只对同势力角色生效：合璧本身需要同势力，摸牌一项也不该跳出势力。
  local targets = table.filter(room.alive_players, function(p)
    return H.compareKingdomWith(p, player)
  end)
  if #targets == 0 then return false end
  local tos = room:askToChoosePlayers(player, {
    targets = targets,
    min_num = 1,
    max_num = 1,
    prompt = "#fengsui_heg__shenqingRemake4-invoke",
    skill_name = shenqing.name,
    cancelable = true,
  })
  if #tos == 0 then return false end
  local choice = room:askToChoice(player, {
    choices = choices,
    skill_name = shenqing.name,
    prompt = "#fengsui_heg__shenqingRemake4-choice:::" .. drawNum,
  })
  event:setCostData(self, { to = tos[1], choice = choice, x = drawNum })
  return true
end

local function commonUse(self, event, player)
  local cost = event:getCostData(self)
  local to = cost.to
  if not to or not to:isAlive() then return end
  if cost.choice == "fengsui_heg__shenqingRemake4_hebi" then
    H.askToHebiOrTransform(player.room, to, shenqing.name, true)
  else
    to:drawCards(cost.x, shenqing.name)
  end
end

shenqing:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenqing.name)
  end,
  on_cost = function(self, event, target, player, data)
    return commonCost(self, event, player)
  end,
  on_use = function(self, event, target, player, data)
    commonUse(self, event, player)
  end,
})

shenqing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenqing.name) and
      player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    return commonCost(self, event, player)
  end,
  on_use = function(self, event, target, player, data)
    commonUse(self, event, player)
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__shenqingRemake4"] = "申情",
  [":fengsui_heg__shenqingRemake4"] = "当你受到伤害后或出牌阶段开始时，你可以令一名同势力角色摸X+1张牌或选择是否<a href='heg__hebi'>合璧</a>（X为场上珠联璧合标记数）。",
  ["#fengsui_heg__shenqingRemake4-invoke"] = "申情：选择一名同势力角色",
  ["#fengsui_heg__shenqingRemake4-choice"] = "申情：请选择一项（可摸 %arg 张牌）",
  ["fengsui_heg__shenqingRemake4_hebi"] = "令该角色选择是否合璧",
  ["fengsui_heg__shenqingRemake4_draw"] = "令该角色摸 %arg 张牌",
}

return shenqing
