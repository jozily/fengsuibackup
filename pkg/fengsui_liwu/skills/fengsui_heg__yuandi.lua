local H = require "packages.fengsui.hegemony_util"

local yuandi = fk.CreateSkill {
  name = "fengsui_heg__yuandi",
  tags = { Skill.Compulsory },
}

local seen_player_mark = "fengsui_heg__yuandi_seen"
local kingdom_visible = "@fengsui_heg__yuandi"
local recorded_kingdoms = "fengsui_heg__yuandi_kingdoms"
local vanguard_mark = "@!!vanguard"

-- 单亮中立者时 H.getKingdom 返回伪势力，不算一个已亮势力。
local function isNeutralPseudoKingdom(kingdom)
  return type(kingdom) == "string" and kingdom:find("^fengsui_neutral_-?%d+$") ~= nil
end

local function validKingdom(kingdom)
  return kingdom and kingdom ~= "unknown" and kingdom ~= "wild" and
    not isNeutralPseudoKingdom(kingdom)
end

local function updateKingdomVisible(room, owner)
  if not owner:hasShownSkill(yuandi.name) then return end
  local kingdoms = {}
  local recorded = room:getTag(recorded_kingdoms)
  if type(recorded) == "table" then
    for _, kingdom in ipairs(recorded) do
      table.insertIfNeed(kingdoms, Fk:translate(kingdom))
    end
  end
  for _, target in ipairs(room.players) do
    if target:getMark(vanguard_mark) > 0 then
      local kingdom = H.getKingdom(target)
      if validKingdom(kingdom) then
        table.insertIfNeed(kingdoms, Fk:translate(kingdom))
      end
    end
  end
  table.sort(kingdoms)
  room:setPlayerMark(owner, kingdom_visible, table.concat(kingdoms, " "))
end

-- 明置时刻本人尚未计入，故排除自己后检查同势力是否已有他人亮过将。
local function isFirstInKingdom(room, target, kingdom)
  for _, p in ipairs(room.players) do
    if p ~= target and (p.general ~= "anjiang" or p.deputyGeneral ~= "anjiang") and
        H.getKingdom(p) == kingdom then
      return false
    end
  end
  return true
end

local function canGrant(self, _, target, player)
  if not target or not target:isAlive() or not player:isAlive() then return false end
  if not player:hasSkill(yuandi.name, true) then return false end
  -- GeneralShown 与 GeneralRevealed 可能同一次明置都触发，按角色去重。
  if target:getMark(seen_player_mark) > 0 then return false end
  -- 已有“先驱”（含国战首亮规则自带的那枚）则不再补发。
  if target:getMark(vanguard_mark) > 0 then return false end
  local room = target.room
  local kingdom = H.getKingdom(target)
  if not validKingdom(kingdom) then return false end
  if room:getTag("fengsui_heg__yuandi_seen_" .. kingdom) then return false end
  return isFirstInKingdom(room, target, kingdom)
end

local function grant(self, _, target, player)
  local room = target.room
  room:setPlayerMark(target, seen_player_mark, 1)
  local kingdom = H.getKingdom(target)
  room:setTag("fengsui_heg__yuandi_seen_" .. kingdom, true)
  local kingdoms = room:getTag(recorded_kingdoms)
  if type(kingdoms) ~= "table" then kingdoms = {} end
  table.insertIfNeed(kingdoms, kingdom)
  room:setTag(recorded_kingdoms, kingdoms)
  H.addHegMark(room, target, "vanguard", 1)
  updateKingdomVisible(room, player)
end

yuandi:addEffect(fk.GeneralShown, {
  global = true,
  can_trigger = canGrant,
  on_use = grant,
})

-- 部分明置路径先改势力再发 GeneralRevealed，作兜底；seen_player_mark 保证幂等。
yuandi:addEffect(fk.GeneralRevealed, {
  global = true,
  can_trigger = canGrant,
  on_use = grant,
})

yuandi:addEffect(fk.GeneralRevealed, {
  can_refresh = function(self, _, target, player)
    return target == player and player:hasShownSkill(yuandi.name) and
      player:getMark(kingdom_visible) == 0
  end,
  on_refresh = function(self, _, target, player)
    updateKingdomVisible(player.room, player)
  end,
})

return yuandi
