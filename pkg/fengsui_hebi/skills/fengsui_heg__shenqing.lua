local H = require "packages.fengsui.hegemony_util"

local shenqing = fk.CreateSkill { name = "fengsui_heg__shenqing" }

-- X 为场上所有角色持有的珠联璧合标记总数，至少为 1。
local function companionMarkCount(room)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    n = n + (tonumber(p:getMark("@!!companion")) or 0)
  end
  return math.max(n, 1)
end

-- 新版：同势力角色的出牌阶段开始时，你弃 X 张牌，令其选择
-- 「摸 X+1 张牌」或「合璧」。X 至少为 1，触发者含申情自己。
shenqing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target:isAlive() and player:hasSkill(shenqing.name) and
      target.phase == Player.Play and H.compareKingdomWith(player, target)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = companionMarkCount(room)
    if #player:getCardIds("he") < x then return false end
    room:askToDiscard(player, {
      min_num = x,
      max_num = x,
      include_equip = true,
      skill_name = shenqing.name,
      prompt = "#fengsui_heg__shenqing-discard:::" .. x,
      cancelable = true,
    })
    local drawNum = x + 1
    -- 选项文本写成「键:::参数」，客户端 processPrompt 会把 %arg 换成实际数字。
    local drawChoice = ("fengsui_heg__shenqing_draw:::%d"):format(drawNum)
    local choices = { "fengsui_heg__shenqing_hebi", drawChoice }
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = shenqing.name,
      prompt = "#fengsui_heg__shenqing-choice:::" .. drawNum,
    })
    if not choice then return false end
    event:setCostData(self, { to = target, choice = choice, x = drawNum })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local cost = event:getCostData(self)
    local to = cost.to
    if not to or not to:isAlive() then return end
    if cost.choice == "fengsui_heg__shenqing_hebi" then
      H.askToHebiOrTransform(player.room, to, shenqing.name, true)
    else
      to:drawCards(cost.x, shenqing.name)
    end
  end,
})

Fk:loadTranslationTable {
  ["fengsui_heg__shenqing"] = "申情",
  [":fengsui_heg__shenqing"] = "同势力角色的出牌阶段开始时，你可以弃置X张牌，令其选择一项：1.摸X+1张牌（X为场上珠联璧合标记数且至少为1）；2.<a href='heg__hebi'>合璧</a>。",
  ["#fengsui_heg__shenqing-discard"] = "申情：弃置 %arg 张牌",
  ["#fengsui_heg__shenqing-choice"] = "申情：请选择一项（可摸 %arg 张牌）",
  ["fengsui_heg__shenqing_hebi"] = "合璧",
  ["fengsui_heg__shenqing_draw"] = "摸 %arg 张牌",
}

return shenqing
