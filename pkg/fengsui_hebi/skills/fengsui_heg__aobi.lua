local aobi = fk.CreateSkill {
  name = "fengsui_heg__aobi",
  tags = { Skill.Compulsory },
}

local previousUser = "fengsui_heg__aobi_previous_user-turn"
local previousTargets = "fengsui_heg__aobi_previous_targets-turn"

local function targetIds(data)
  return table.map(data and data.tos or {}, function(p) return p.id end)
end

aobi:addEffect(fk.CardUseFinished, {
  global = true,
  can_trigger = function(self, _, target, player, data)
    return target and player:hasSkill(aobi.name) and player.room.current == player and data and data.tos
  end,
  on_use = function(self, _, target, player, data)
    local room = player.room
    local oldUser = player:getMark(previousUser)
    local oldTargets = player:getTableMark(previousTargets)
    local currentTargets = targetIds(data)
    if oldUser == target.id then
      local common = table.filter(currentTargets, function(id) return table.contains(oldTargets, id) end)
      for _, id in ipairs(common) do
        local p = room:getPlayerById(id)
        if p and p:isAlive() then p:drawCards(1, aobi.name) end
      end
    end
    room:setPlayerMark(player, previousUser, target.id)
    room:setPlayerMark(player, previousTargets, #currentTargets > 0 and currentTargets or 0)
  end,
})

aobi:addEffect(fk.AfterCardsMove, {
  global = true,
  mute = true,
  can_refresh = function(self, _, _, player, data)
    return data ~= nil
  end,
  on_refresh = function(self, _, _, player, data)
    for _, move in ipairs(data) do
      if move.to and move.toArea ~= Card.Processing and move.moveInfo then
        player.room:addPlayerMark(move.to, "fengsui_heg__aobi_gained-turn", #move.moveInfo)
      end
    end
  end,
})

aobi:addEffect(fk.TurnEnd, {
  can_trigger = function(self, _, target, player)
    return target == player and player:hasSkill(aobi.name)
  end,
  on_use = function(self, _, _, player)
    local room = player.room
    local gained = "fengsui_heg__aobi_gained-turn"
    -- 只统计本回合获得过牌的角色。
    local withCards = table.filter(room.alive_players, function(p)
      return p:getMark(gained) > 0
    end)
    if #withCards == 0 then return end
    local min = math.huge
    for _, p in ipairs(withCards) do
      min = math.min(min, p:getMark(gained))
    end
    local least = table.filter(withCards, function(p) return p:getMark(gained) == min end)
    -- 获得牌唯一最少者，对其他获得过牌的角色各造成 1 点伤害；并列最少则不结算。
    if #least ~= 1 then return end
    local source = least[1]
    for _, p in ipairs(withCards) do
      if p ~= source and source:isAlive() and p:isAlive() then
        room:damage { from = source, to = p, damage = 1, skillName = aobi.name }
      end
    end
  end,
})

return aobi
