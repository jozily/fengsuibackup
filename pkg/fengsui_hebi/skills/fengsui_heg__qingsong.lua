local U = require "packages.fengsui.pkg.fengsui_hebi.util"
local H = require "packages.fengsui.hegemony_util"
local qingsong = fk.CreateSkill {
  name = "fengsui_heg__qingsong",
}
local givenMark = "fengsui_heg__qingsong_given-turn"

local function hasActualSkill(player)
  for _, isDeputy in ipairs({ false, true }) do
    local general = Fk.generals[H.getActualGeneral(player, isDeputy)]
    if general and table.contains(general:getSkillNameList(true), qingsong.name) then
      return true
    end
  end
  return false
end

local function canTriggerCard(card)
  return card and (card.type == Card.TypeBasic or card:isCommonTrick())
end

qingsong:addEffect(fk.TargetConfirmed, {
  global = true,
  anim_type = "defensive",
  can_trigger = function(self, _, target, player, data)
    return target == player and not player.dead and hasActualSkill(player) and
      canTriggerCard(data and data.card) and not player:isKongcheng() and
      table.find(player:getCardIds("h"), function(id)
        local card = Fk:getCardById(id)
        return card.type ~= data.card.type and canTriggerCard(card)
      end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local card = data.card
    local room = player.room
    local candidates = table.filter(player:getCardIds("h"), function(id)
      local hand_card = Fk:getCardById(id)
      return hand_card.type ~= card.type and
        canTriggerCard(hand_card)
    end)
    local targets = table.filter(room:getOtherPlayers(player), function(p)
      return p:getMark(givenMark) == 0
    end)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      pattern = tostring(Exppattern { id = candidates }),
      skill_name = self.name,
      prompt = "#fengsui_heg__qingsong-give",
      cancelable = true,
    })
    if #tos == 0 or #cards == 0 then return false end
    event:setCostData(self, { card = cards[1], to = tos[1] })
    return true
  end,
  on_use = function(self, event, _, player)
    local room = player.room
    local cost = event:getCostData(self)
    local given = Fk:getCardById(cost.card, true)
    if not given or room:getCardOwner(cost.card) ~= player then return end
    room:moveCardTo(cost.card, Card.PlayerHand, cost.to, fk.ReasonGive,
      self.name, nil, true, player)
    room:setPlayerMark(cost.to, givenMark, 1)
    if player:isAlive() then player:drawCards(1, self.name) end
  end,
})

return qingsong
