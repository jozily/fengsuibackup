-- 慈映（李密）
-- 当你于回合外需要使用或打出一张基本牌或普通锦囊牌时，若当前回合角色未确定势力
-- 或为大势力，你可以交给其X张牌，然后视为使用或打出之（X为本局游戏此技能发动次数）。
local H = require "packages.fengsui.hegemony_util"
local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local CardNameUI = require "packages.fengsui.pkg.card_name_ui"

local ciying = fk.CreateSkill{
  name = "fengsui_heg__ciying",
}

local times_mark = "fengsui_heg__ciying_times"

local function allCardNames()
  return U.getNationalCardNames({"basic", "trick"})
end

local function canInvoke(player)
  local room = Fk:currentRoom()
  local current = room and room.current
  if not (current and current ~= player and
      (current.kingdom == "unknown" or H.isBigKingdomPlayer(current))) then return false end
  -- 交牌前置为代价：手里牌不够就根本不给按钮，堵死空城无限白嫖印牌。
  return #player:getCardIds("he") >= player:getMark(times_mark) + 1
end

ciying:addEffect("viewas", {
  pattern = ".",
  prompt = "#fengsui_heg__ciying-active",
  interaction = function(self, player)
    local all_names = allCardNames()
    local names = player:getViewAsCardNames(ciying.name, all_names)
    return CardNameUI.create(ciying.name, names, all_names)
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {},
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = ciying.name
    return card
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player, response)
    return canInvoke(player)
  end,
  -- 牌尚未使用/打出时先付代价：交给当前回合角色X张牌。
  -- 付不起则返回技能名取消本次转化，绝不出现「先白嫖再补交」的空城漏洞。
  before_use = function(self, player)
    local room = player.room
    local count = player:getMark(times_mark) + 1
    local current = room.current
    if not current or current.dead or current == player then return ciying.name end
    if #player:getCardIds("he") < count then return ciying.name end
    local cards = U.chooseCardsFromList(room, player, player:getCardIds("he"), count, count,
      "#fengsui_heg__ciying-give:::" .. count, ciying.name, false)
    if not cards or #cards ~= count then return ciying.name end
    room:setPlayerMark(player, times_mark, count)
    room:moveCardTo(cards, Card.PlayerHand, current, fk.ReasonGive, ciying.name, nil, false, player)
  end,
})

return ciying
