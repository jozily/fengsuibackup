local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_liwu.util"

local xinyou = fk.CreateSkill {
  name = "fengsui_heg__xinyou",
  tags = { Skill.Compulsory },
}

local used_mark = "fengsui_heg__xinyou_used-turn"
local basic_used_mark = "fengsui_heg__xinyou_basic_used-turn"
local name_mark = "fengsui_heg__xinyou_name-turn"
local visible_mark = "@fengsui_heg__xinyou"
local vanguard_mark = "@!!vanguard"

local function skillRevealed(player)
  local place = U.getSkillPlace(player, xinyou.name)
  if place == nil then return false end
  return place and player.deputyGeneral ~= "anjiang" or
    (not place and player.general ~= "anjiang")
end

-- X = 场上存活角色的“先驱”总数 + 1，随标记增减实时变化。
local function getX(player)
  local n = 1
  for _, p in ipairs(player.room.players) do
    if p:isAlive() then n = n + (p:getMark(vanguard_mark) or 0) end
  end
  return n
end

local function updateVisible(room, player)
  room:setPlayerMark(player, visible_mark, tostring(getX(player)))
end

xinyou:addEffect(fk.GeneralRevealed, {
  can_refresh = function(self, _, target, player)
    return target == player and skillRevealed(player) and
      player:getMark(visible_mark) == 0
  end,
  on_refresh = function(self, _, target, player)
    player.room:setPlayerMark(player, visible_mark, tostring(getX(player)))
  end,
})

-- 先驱增减时刷新定格数字。
xinyou:addEffect(H.HegMarkChanged, {
  can_refresh = function(self, _, target, player, data)
    return data and data.markName == "vanguard" and player:hasSkill(xinyou.name, true)
  end,
  on_refresh = function(self, _, target, player)
    updateVisible(player.room, player)
  end,
})

xinyou:addEffect(fk.TurnStart, {
  can_refresh = function(self, _, target, player)
    return target == player and player:hasSkill(xinyou.name, true)
  end,
  on_refresh = function(self, _, target, player)
    local room = player.room
    room:setPlayerMark(player, used_mark, 0)
    room:setPlayerMark(player, basic_used_mark, 0)
    room:setPlayerMark(player, name_mark, 0)
    updateVisible(room, player)
  end,
})

-- 统计本回合所有基本牌的使用，包含心幽暗置时或被拒绝重铸的那些，
-- 避免后续牌被误判为「前X张」。
xinyou:addEffect(fk.PreCardUse, {
  can_refresh = function(self, _, target, player, data)
    return target == player and data and data.card and data.card.type == Card.TypeBasic and
      player:hasSkill(xinyou.name, true)
  end,
  on_refresh = function(self, _, target, player)
    player.room:setPlayerMark(player, basic_used_mark, player:getMark(basic_used_mark) + 1)
  end,
})

xinyou:addEffect(fk.PreCardUse, {
  can_trigger = function(self, _, target, player, data)
    if target ~= player or not player:hasSkill(xinyou.name, true) or not data.card or
        data.card.type ~= Card.TypeBasic then return false end
    if getX(player) < player:getMark(basic_used_mark) or #Card:getIdList(data.card) == 0 then
      return false
    end
    return true
  end,
  on_cost = function(self, _, target, player, data)
    if skillRevealed(player) then return true end
    local invoke = player.room:askToSkillInvoke(player, {
      skill_name = xinyou.name,
      prompt = "#fengsui_heg__xinyou-reveal",
    })
    if not invoke then return false end
    return U.revealSkillGeneral(player, xinyou.name)
  end,
  on_use = function(self, _, target, player, data)
    local room = player.room
    local card_name = data.card.trueName
    data.extraUse = true
    room:setPlayerMark(player, used_mark, player:getMark(used_mark) + 1)
    local names = player:getMark(name_mark)
    if type(names) ~= "string" then names = "" end
    if not string.find("|" .. names .. "|", "|" .. card_name .. "|", 1, true) then
      names = names == "" and card_name or (names .. "|" .. card_name)
      room:setPlayerMark(player, name_mark, names)
    end
    room:recastCard(Card:getIdList(data.card), player, xinyou.name)
    room.logic:breakEvent()
  end,
})

xinyou:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return skillRevealed(player) and card and card.type == Card.TypeBasic and
      player:getMark(used_mark) < getX(player)
  end,
})

xinyou:addEffect(fk.TurnEnd, {
  can_trigger = function(self, _, target, player)
    return target == player and skillRevealed(player) and
      player:getMark(used_mark) == 0 and H.allGeneralsRevealed(player)
  end,
  on_use = function(self, _, _, player)
    H.hideBySkillName(player, xinyou.name)
  end,
})

xinyou:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if not skillRevealed(player) or not card or card.type ~= Card.TypeBasic then return false end
    local x = getX(player)
    if x == 0 then return true end
    if player:getMark(used_mark) < x then return false end
    local names = player:getMark(name_mark)
    return type(names) ~= "string" or not string.find("|" .. names .. "|", "|" .. card.trueName .. "|", 1, true)
  end,
})

return xinyou
