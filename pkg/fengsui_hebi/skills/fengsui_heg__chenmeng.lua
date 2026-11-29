local H = require "packages.fengsui.hegemony_util"

local chenmeng = fk.CreateSkill{
  name = "fengsui_heg__chenmeng",
}

-- X 为与其形成队列的角色数，至少为 1
local function formationCount(room, player)
  local n = 0
  for _, p in ipairs(room.alive_players) do
    if H.inFormationRelation(player, p) then n = n + 1 end
  end
  return math.max(n, 1)
end

chenmeng:addEffect("active", {
  global = true,
  anim_type = "control",
  prompt = "#fengsui_heg__chenmeng",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    local room = player.room or Fk:currentRoom()
    if not room or #room.draw_pile == 0 then return false end
    local owner = table.find(room.alive_players, function(p)
      return p:hasSkill(chenmeng.name) and H.inFormationRelation(p, player)
    end)
    return owner ~= nil and player:usedSkillTimes(chenmeng.name, Player.HistoryPhase) == 0
  end,
  card_filter = function() return false end,
  target_filter = function() return false end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = room:askToChoice(player, {
      choices = { "fengsui_heg__chenmeng_top", "fengsui_heg__chenmeng_bottom" },
      skill_name = chenmeng.name,
      prompt = "#fengsui_heg__chenmeng-side",
    })
    local fromTop = choice == "fengsui_heg__chenmeng_top"
    local x = math.min(formationCount(room, player), #room.draw_pile)

    -- getNCards 只返回 id、不移动牌；先移入处理区，观星后统一放回，避免重复置入牌堆
    local cards = room:getNCards(x, fromTop and "top" or "bottom")
    local viewing = table.filter(cards, function(id)
      return room:getCardArea(id) == Card.DrawPile
    end)
    room:moveCardTo(viewing, Card.Processing, nil, fk.ReasonPut,
      chenmeng.name, nil, false, player, nil, player)

    local result = room:askToArrangeCards(player, {
      skill_name = chenmeng.name,
      card_map = { {}, viewing, "替换", "其余" },
      max_limit = { 1, x },
      min_limit = { 1, x - 1 },
      prompt = "#fengsui_heg__chenmeng-put",
      free_arrange = true,
    })
    local chosen = result[1][1] or viewing[1]

    -- 统一按“从外侧向内侧”排列：顶部为牌堆顶往下，底部为牌堆底往上
    local ordered = fromTop and viewing
      or table.reverse(table.slice(viewing, 1, #viewing + 1))
    local outer = ordered[1]
    local target = {}
    if chosen == outer then
      -- 选中的正是牌堆顶/底原有的那张，牌堆顺序不变
      target = table.slice(ordered, 1, #ordered + 1)
    else
      -- 选中的牌放到最外侧，原最外侧那张移到选中牌原先的位置
      table.insert(target, chosen)
      for _, id in ipairs(ordered) do
        if id ~= chosen and id ~= outer then
          table.insert(target, id)
        end
      end
      table.insert(target, outer)
    end

    -- 牌堆顶按 index 1 逐个插入会逆序，牌堆底按末尾逐个插入保持顺序，
    -- 两种情形传入的 ids 都是 target 的逆序
    local moveInfo = { ---@type CardsMoveInfo
      ids = table.reverse(target),
      toArea = Card.DrawPile,
      moveReason = fk.ReasonPut,
      proposer = player,
      skillName = chenmeng.name,
      moveVisible = false,
      visiblePlayers = player,
    }
    if not fromTop then
      moveInfo.drawPilePosition = -1
    end
    room:moveCards(moveInfo)
  end,
})

return chenmeng
