local Compat = {}

local installed = false
local neutralKingdom = "fengsui_neutral_old"
local neutralAllKingdom = "fengsui_neutral"
local baseKingdoms = { "wei", "shu", "wu", "qun", "jin" }
local warlordsMode = false

local function settingOn(room, key)
  local value = room:getSettings(key)
  return value == true or value == 1 or value == "1" or value == "true"
end

-- 群雄割据开关的动态读取：优先模块内显式旗标（服务端 chooseGenerals 赋值），
-- 其次读当前房间设置（服务端与客户端均可；读不到时视为关闭，不影响主玩法）。
local function warlordsActive()
  if Fk._fengsuiWarlords ~= nil then return Fk._fengsuiWarlords end
  local ok, room = pcall(function() return Fk:currentRoom() end)
  if ok and room and room.getSettings then
    return settingOn(room, "fengsui_warlords")
  end
  return false
end

-- 群雄割据的子功能「势力跟随主将」：开启后，群雄割据里角色的势力固定取
-- 主将势力，不再取主副将势力并集。仅在群雄割据开启时才有意义。
local function warlordsKingdomFollowMain()
  local ok, room = pcall(function() return Fk:currentRoom() end)
  if ok and room and room.getSettings then
    return settingOn(room, "fengsui_warlords_kingdom_follow_main")
  end
  return false
end

-- 功能开关「双势力只能做副将」：开启后，带副势力(subkingdom)的武将不能
-- 占据主将位，只能作为副将出场。
local function doubleGeneralOnlyDeputy()
  local ok, room = pcall(function() return Fk:currentRoom() end)
  if ok and room and room.getSettings then
    return settingOn(room, "fengsui_double_general_only_deputy")
  end
  return false
end

local function generalKingdoms(general)
  local kingdoms = {}
  for _, kingdom in ipairs({ general.kingdom, general.subkingdom }) do
    if kingdom then
      local mapped = Fk:getKingdomMap(kingdom)
      if #mapped > 0 then
        table.insertTableIfNeed(kingdoms, mapped)
      else
        table.insertIfNeed(kingdoms, kingdom)
      end
    end
  end
  return kingdoms
end

local function canPair(general, deputy)
  if not general or not deputy or general == deputy then return false end
  if warlordsMode or warlordsActive() then
    local function ordinary(g)
      return g.kingdom ~= "wild" and g.kingdom ~= neutralKingdom and
        g.kingdom ~= neutralAllKingdom and
        table.find(generalKingdoms(g), function(k) return table.contains(baseKingdoms, k) end) ~= nil
    end
    return ordinary(general) and ordinary(deputy)
  end
  if general.name == "fengsui_toaru__heg__xunyu" then return false end
  if deputy.kingdom == "wild" then return false end
  if deputy.name == "fengsui_toaru__heg__xunyu" then
    return general.kingdom ~= neutralKingdom and general.kingdom ~= neutralAllKingdom and
      general.kingdom ~= "wild" and
      table.find(generalKingdoms(general), function(kingdom)
        return table.contains(baseKingdoms, kingdom)
      end) ~= nil
  end
  if general.kingdom == neutralAllKingdom and deputy.kingdom == neutralAllKingdom then return false end
  if general.kingdom == neutralAllKingdom and deputy.kingdom == "wild" then return false end
  if deputy.kingdom == neutralAllKingdom and general.kingdom == "wild" then return false end
  if general.kingdom == neutralAllKingdom then
    return deputy.kingdom ~= neutralKingdom and table.find(generalKingdoms(deputy), function(kingdom)
      return table.contains(baseKingdoms, kingdom)
    end) ~= nil
  end
  if deputy.kingdom == neutralAllKingdom then
    return general.kingdom ~= neutralKingdom and table.find(generalKingdoms(general), function(kingdom)
      return table.contains(baseKingdoms, kingdom)
    end) ~= nil
  end
  if general.kingdom == "wild" then
    return deputy.kingdom ~= "wild" and deputy.kingdom ~= neutralKingdom and deputy.kingdom ~= neutralAllKingdom
  end
  if general.kingdom == neutralKingdom and deputy.kingdom == neutralKingdom then return false end
  return table.find(generalKingdoms(general), function(kingdom)
    return table.contains(generalKingdoms(deputy), kingdom)
  end) ~= nil
end

-- 群雄割据允许常规势力之间自由组合，但中立者与野心家不进入牌堆配对。
local function canPairForRoom(general, deputy, room)
  if room and settingOn(room, "fengsui_warlords") then
    if not general or not deputy or general == deputy then return false end
    local function ordinary(g)
      return g.kingdom ~= "wild" and g.kingdom ~= neutralKingdom and
        g.kingdom ~= neutralAllKingdom and
        table.find(generalKingdoms(g), function(k) return table.contains(baseKingdoms, k) end) ~= nil
    end
    return ordinary(general) and ordinary(deputy)
  end
  return canPair(general, deputy)
end

local function neutralPairKingdoms(general, deputy, enabledKingdoms)
  if not general or not deputy or general == deputy then return nil end
  local other
  if general.kingdom == neutralAllKingdom then
    other = deputy
  elseif deputy.kingdom == neutralAllKingdom then
    other = general
  else
    return nil
  end
  if other.kingdom == "wild" or other.kingdom == neutralKingdom or other.kingdom == neutralAllKingdom then
    return {}
  end
  return table.filter(generalKingdoms(other), function(kingdom)
    return table.contains(baseKingdoms, kingdom) and
      (not enabledKingdoms or #enabledKingdoms == 0 or table.contains(enabledKingdoms, kingdom))
  end)
end

local function xunyuDeputyKingdoms(general, deputy, enabledKingdoms)
  if not general or not deputy or deputy.name ~= "fengsui_toaru__heg__xunyu" then return nil end
  return table.filter(generalKingdoms(general), function(kingdom)
    return table.contains(baseKingdoms, kingdom) and
      (not enabledKingdoms or #enabledKingdoms == 0 or table.contains(enabledKingdoms, kingdom))
  end)
end

local function installChooseRule()
  Fk.choose_general_rule["heg_general_choose"] = {
    name = "heg_general_choose",
    card_filter = function(toSelect, selected, data, extraData)
      if #selected == extraData.n then return false end
      if #selected == 0 then
        return table.find(data, function(name)
          return canPair(Fk.generals[toSelect], Fk.generals[name])
        end) ~= nil
      end
      return table.every(selected, function(name)
        return canPair(Fk.generals[name], Fk.generals[toSelect])
      end)
    end,
    feasible = function(selected, data, extraData)
      if #selected ~= extraData.n then return false end
      for i = 1, #selected do
        for j = i + 1, #selected do
          if not canPair(Fk.generals[selected[i]], Fk.generals[selected[j]]) then return false end
        end
      end
      return true
    end,
    prompt = function(data, extraData)
      if extraData.prompt then return extraData.prompt end
      local prompt = Fk:translate("#AskForChooseGenerals")
      prompt = prompt:gsub("%%1", Fk:translate(extraData.skillName or "Fight"))
      return prompt:gsub("%%2", math.floor(extraData.n))
    end,
    default_choice = function(data, extraData)
      if extraData.n == 1 then return table.random(data, 1) end
      for i = 1, #data - 1 do
        for j = i + 1, #data do
          if canPair(Fk.generals[data[i]], Fk.generals[data[j]]) then
            return { data[i], data[j] }
          end
        end
      end
      return {}
    end,
  }
end

local function chooseGenerals(self)
  local room = self and self.room
  if not room then return end
  warlordsMode = settingOn(room, "fengsui_warlords")
  -- 与 fengsui_mode/fengsuihegemony.lua 的 chooseGenerals 保持一致：
  -- 选将数跟随房间设置值，不设上限（设置页可填 3~18）；低于 5 时保底 5 框。
  -- 旧写法 math.max(num, 5) 会把所有低于 5 的设置一律抬成 5，
  -- 之后又曾用 math.min(num, 9) 把高于 9 的设置砍成 9，两者都会让界面选的数字失效。
  local rawNum = room:getSettings("generalNum")
  local generalNum = math.max(tonumber(rawNum) or 5, 5)
  fk.qWarning(string.format("[fengsui-heg-compat] 选将数设置 raw=%s -> %d, 人数=%d",
    tostring(rawNum), generalNum, #room.players))
  room:doBroadcastNotify("ShowToast", Fk:translate("#HegInitialNotice"))

  local lord = room:getLord()
  room:setCurrent(lord)
  lord.role = "hidden"

  local allKingdoms = {}
  table.forEach(room.general_pile, function(name)
    table.insertTableIfNeed(allKingdoms, generalKingdoms(Fk.generals[name]))
  end)
  table.removeOne(allKingdoms, "wild")
  table.removeOne(allKingdoms, neutralKingdom)
  table.removeOne(allKingdoms, neutralAllKingdom)
  if settingOn(room, "fengsui_warlords") then
    for i = #room.general_pile, 1, -1 do
      local g = Fk.generals[room.general_pile[i]]
      if g and (g.kingdom == "wild" or g.kingdom == neutralKingdom or
          g.kingdom == neutralAllKingdom) then
        table.remove(room.general_pile, i)
      end
    end
    allKingdoms = {}
    table.forEach(room.general_pile, function(name)
      table.insertTableIfNeed(allKingdoms, generalKingdoms(Fk.generals[name]))
    end)
  end
  if #allKingdoms > 4 and not room:getSettings("notBanToFourKingdoms") then
    local kingdoms = table.random(allKingdoms, 4)
    local unused = table.filter(allKingdoms, function(kingdom)
      return not table.contains(kingdoms, kingdom)
    end)
    room:doSuperLightBox("packages/fengsui/pkg/fengsui_effect/qml/Bankingdoms_" .. unused[1] .. ".qml")
    room:delay(3600)
    room:sendLog{
      type = "#KingdomFiltered",
      arg = table.concat(table.map(unused, Util.TranslateMapper), " "),
      arg2 = table.concat(table.map(kingdoms, Util.TranslateMapper), " "),
      toast = true,
    }
    for i = #room.general_pile, 1, -1 do
      local general = Fk.generals[room.general_pile[i]]
      if general.kingdom ~= neutralKingdom and general.kingdom ~= neutralAllKingdom and
        not table.find(generalKingdoms(general), function(kingdom)
          return table.contains(kingdoms, kingdom)
        end) then
        table.remove(room.general_pile, i)
      end
    end
    allKingdoms = kingdoms
  end
  table.sort(allKingdoms)
  room:setBanner("all_kingdoms", allKingdoms)

  local players = room.players
  local generals = room:getNGenerals(#players * generalNum)
  if #generals < #players * generalNum then
    fk.qWarning(string.format("[fengsui-heg-compat] 将池不足：请求 %d 张，实得 %d 张，每人实际 %d 框",
      #players * generalNum, #generals, math.floor(#generals / #players)))
  end
  table.shuffle(generals)
  local req = Request:new(players, "AskForGeneral")
  req.timeout = room:getSettings("generalTimeout")
  local fallbackPairs = {}
  for i = 1, #generals - 1 do
    for j = i + 1, #generals do
      if canPairForRoom(Fk.generals[generals[i]], Fk.generals[generals[j]], room) then
        table.insert(fallbackPairs, { generals[i], generals[j] })
      end
    end
  end
  local fallbackIndex = 0
  for index, player in ipairs(players) do
    local choices = table.slice(generals, (index - 1) * generalNum + 1, index * generalNum + 1)
    table.sort(choices, function(a, b) return Fk.generals[a].kingdom > Fk.generals[b].kingdom end)
    for i = 1, #choices - 1 do
      for j = i + 1, #choices do
        if canPairForRoom(Fk.generals[choices[i]], Fk.generals[choices[j]], room) then
          req:setDefaultReply(player, { choices[i], choices[j] })
          break
        end
      end
      if req.default_reply[player.id] then break end
    end
    if not req.default_reply[player.id] then
      fallbackIndex = fallbackIndex + 1
      req:setDefaultReply(player, fallbackPairs[fallbackIndex] or fallbackPairs[1])
    end
    req:setData(player, { choices, 2, false, true })
  end

  local selected = {}
  for _, player in ipairs(players) do
    local result = req:getResult(player)
    if type(result) ~= "table" or #result ~= 2 or
      not canPairForRoom(Fk.generals[result[1]], Fk.generals[result[2]], room) then
      result = req.default_reply[player.id]
    end
    assert(type(result) == "table" and #result == 2, "no legal hegemony general pair was offered")
    local general, deputy = result[1], result[2]
    room:setPlayerGeneral(player, general, true)
    room:setDeputyGeneral(player, deputy)
    table.insertTableIfNeed(selected, { general, deputy })
    room:setPlayerMark(player, "__heg_general", general)
    room:setPlayerMark(player, "__heg_deputy", deputy)
    room:setPlayerGeneral(player, "anjiang", true)
    room:setDeputyGeneral(player, "anjiang")
  end

  generals = table.filter(generals, function(general) return not table.contains(selected, general) end)
  room:returnToGeneralPile(generals)

  req = Request:new(players, "AskForChoices")
  req.focus_text = "AskForKingdom"
  req.receive_decode = false
  for _, player in ipairs(players) do
    local general = Fk.generals[player:getMark("__heg_general")]
    local deputy = Fk.generals[player:getMark("__heg_deputy")]
    local kingdoms
    local xunyuKingdoms = xunyuDeputyKingdoms(general, deputy, allKingdoms)
    if xunyuKingdoms ~= nil then
      kingdoms = xunyuKingdoms
    elseif general.kingdom == "wild" then
      kingdoms = generalKingdoms(deputy)
      room:setPlayerMark(player, "__heg_wild", 1)
    elseif general.kingdom == neutralAllKingdom then
      kingdoms = table.filter(generalKingdoms(deputy), function(kingdom)
        return table.contains(allKingdoms, kingdom)
      end)
    elseif deputy.kingdom == neutralAllKingdom then
      kingdoms = table.filter(generalKingdoms(general), function(kingdom)
        return table.contains(allKingdoms, kingdom)
      end)
    elseif settingOn(room, "fengsui_warlords") then
      kingdoms = table.filter(table.connect(generalKingdoms(general), generalKingdoms(deputy)), function(kingdom)
        return table.contains(baseKingdoms, kingdom) and table.contains(allKingdoms, kingdom)
      end)
      table.insertTableIfNeed(kingdoms, table.filter(allKingdoms, function(k) return not table.contains(kingdoms, k) end))
    else
      local deputyKingdoms = generalKingdoms(deputy)
      kingdoms = table.filter(generalKingdoms(general), function(kingdom)
        return table.contains(deputyKingdoms, kingdom) and table.contains(allKingdoms, kingdom)
      end)
    end

    if not table.contains(allKingdoms, "wu") and
      (player:getMark("__heg_deputy") == "mouxusheng" or player:getMark("__heg_general") == "mouxusheng") then
      table.insertIfNeed(kingdoms, "wu")
      table.insertIfNeed(allKingdoms, "wu")
    end
    assert(#kingdoms > 0, "neutral general pair has no available kingdom")
    req:setData(player, {
      kingdoms, allKingdoms, { 1, 1 }, false, "AskForKingdom", "#ChooseHegInitialKingdom", false, true,
    })
    req:setDefaultReply(player, room:tableRandomPick(kingdoms, 1))
  end
  req:ask()
  for _, player in ipairs(players) do
    local kingdom = req:getResult(player)[1]
    room:setPlayerMark(player, "__heg_kingdom", kingdom)
    room:setPlayerMark(player, "__heg_init_kingdom", kingdom)
  end
end

function Compat.install()
  if installed then return end
  installed = true
  if not Fk._fengsuiNeutralAllWrapped then
    local originalGetKingdomInHegemony = Fk.getKingdomInHegemony
    local originalCanMatchInHegemony = Fk.canMatchInHegemony
    Fk.getKingdomInHegemony = function(self, general, deputy, enabledKingdoms)
      if warlordsActive() then
        -- 群雄割据：常规势力自由组合，候选势力取主副将势力并集与基础势力的交集。
        local g = self.generals[general]
        local d = self.generals[deputy or ""]
        if not g or not d or not canPair(g, d) then return {} end
        -- 子功能「势力跟随主将」：只取主将势力，副将势力不再参与决定角色势力。
        local pool = warlordsKingdomFollowMain()
          and generalKingdoms(g)
          or table.connect(generalKingdoms(g), generalKingdoms(d))
        return table.filter(pool, function(k)
          return table.contains(baseKingdoms, k) and
            (not enabledKingdoms or #enabledKingdoms == 0 or table.contains(enabledKingdoms, k))
        end)
      end
      local xunyuKingdoms = xunyuDeputyKingdoms(self.generals[general], self.generals[deputy or ""], enabledKingdoms)
      if xunyuKingdoms ~= nil then return xunyuKingdoms end
      local kingdoms = neutralPairKingdoms(self.generals[general], self.generals[deputy or ""], enabledKingdoms)
      if kingdoms ~= nil then return kingdoms end
      return originalGetKingdomInHegemony(self, general, deputy, enabledKingdoms)
    end
    Fk.canMatchInHegemony = function(self, general, deputy, enabledKingdoms)
      -- 「双势力只能做副将」：带副势力的武将不能放在主将位（第一个参数）。
      -- 只在开启该开关时限制；主副将顺序由调用方决定，换过来即可正常配对。
      if doubleGeneralOnlyDeputy() then
        local main = self.generals[general]
        if main and main.subkingdom and main.subkingdom ~= "" then return false end
      end
      if warlordsActive() then
        return canPair(self.generals[general], self.generals[deputy])
      end
      if general == "fengsui_toaru__heg__xunyu" then return false end
      if self.generals[deputy] and self.generals[deputy].kingdom == "wild" then return false end
      if deputy == "fengsui_toaru__heg__xunyu" then
        local main = self.generals[general]
        if not main or main.kingdom == neutralKingdom or main.kingdom == neutralAllKingdom or
          main.kingdom == "wild" then
          return false
        end
        return table.find(generalKingdoms(main), function(k)
          return table.contains(baseKingdoms, k) and
            (not enabledKingdoms or #enabledKingdoms == 0 or table.contains(enabledKingdoms, k))
        end) ~= nil
      end
      local kingdoms = neutralPairKingdoms(self.generals[general], self.generals[deputy], enabledKingdoms)
      if kingdoms ~= nil then return #kingdoms > 0 end
      return originalCanMatchInHegemony(self, general, deputy, enabledKingdoms)
    end
    Fk._fengsuiNeutralAllWrapped = true
  end
  local mode = require "packages.hegemony.pkg.gamemodes.new_hegemony_mode"
  if not mode._fengsuiDuoshouWrapped then
    local originalReward = mode.deathRewardAndPunish
    mode.deathRewardAndPunish = function(self, victim, killer)
      local reward = victim:getMark("fengsui_toaru__heg__duoshou_reward")
      if killer and reward > 0 then
        if not killer.dead then killer:drawCards(reward, "fengsui_toaru__heg__duoshou") end
        victim.room:setPlayerMark(victim, "fengsui_toaru__heg__duoshou_reward", 0)
        return
      end
      return originalReward(self, victim, killer)
    end
    mode._fengsuiDuoshouWrapped = true
  end
  table.insertTableIfNeed(mode.whitelist, {
    "fengsui_hebi", "fengsui_liwu", "fengsui_qingluan", "fengsui_guci", "fengsui_shiyi", "fengsui_cards", "fengsui_effect",
  })
  installChooseRule()
  local originalLogic = mode.logic
  mode.logic = function()
    installChooseRule()
    local logic = originalLogic()
    logic.chooseGenerals = chooseGenerals
    return logic
  end
end

return Compat
