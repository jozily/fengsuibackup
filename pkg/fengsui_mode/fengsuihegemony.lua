local heg_description = [==[
# 晋势力国战模式简介

本模式用于加入晋势力武将(紫气东来、金印紫绶)的多势力国战模式。

**游戏开始时，可选择随机禁用一个势力，此势力的武将将不会在本局游戏中出现**

其余规则与全扩国战模式规则一致。

]==]

local H = require "packages.fengsui.hegemony_util"
local W = require 'ui_emu.preferences'


local heg

---@class HegLogic: GameLogic
local HegLogic = {}
function HegLogic:assignRoles()
  local room = self.room
  for _, p in ipairs(room.players) do
    room:setPlayerProperty(p, "role_shown", false)
    p.role = "hidden"
    room:broadcastProperty(p, "role")
  end

  -- for adjustSeats
  if room:getSettings("firstdeadnextseat1") then
    local firstdaedid = (room:getSessionData() or {}).firstdeadnextseat1_record
    if firstdaedid and room:getSettings("showseat") == "heg_beforechoosegenerals" then
      local p = table.find(room.players, function (p1)
        return p1.id == firstdaedid
      end)
      if p then
        room:sendLog{
          type = "#firstdeadnextseat1",
          arg = p._splayer:getScreenName(),
          toast = true,
        }
        p.role = "lord"
        return
      end
    end
  end

  room.players[1].role = "lord"
end

--安排座位
function HegLogic:adjustSeats()
  local player_circle = {}
  local players = self.room.players
  local p = 1

  for i = 1, #players do
    if players[i].role == "lord" then
      p = i
      break
    end
  end
  for j = p, #players do
    table.insert(player_circle, players[j])
  end
  for j = 1, p - 1 do
    table.insert(player_circle, players[j])
  end

  --self.room:doBroadcastNotify("ShowToast", Fk:translate("#toast_"..self.room:getSettings("showseat")))

  --self.room.players = player_circle
  self.room:setTag("heg_showseat_record",table.simpleClone(player_circle))
  if self.room:getSettings("showseat") == "heg_beforechoosegenerals" then
    self.room:arrangeSeats(player_circle)
    for _, t in ipairs(players) do
      t:setMark("@seat", "seat#" .. tostring(t.seat))
      t:doNotify("SetPlayerMark", { t.id, "@seat", "seat#" .. tostring(t.seat)})
    end
  else
    --因为直接交换座位会显示真实座位，所以这里把每个人当一号位分别通知
    local playerid_circle = table.map(player_circle, Util.IdMapper)
    for _, t in ipairs(players) do
      local temp, circle = {}, {}
      for _, id in ipairs(playerid_circle) do
        if #circle > 0 then
          table.insert(circle, id)
        else
          if id ~= t.id then
            table.insert(temp, id)
          else
            table.insert(circle, id)
          end
        end
      end
      table.insertTable(circle, temp)
      self.room:doBroadcastNotify("ArrangeSeats", circle, {t})
    end
  end
end

function HegLogic:chooseGenerals()
  local room = self.room
  local rawNum = room:getSettings('generalNum')
  -- 选将数跟随房间设置值，不设上限（设置页可填 3~18）；低于 5 时保底 5 框。
  -- 旧写法 math.max(num, 5) 会把所有低于 5 的设置一律抬成 5，
  -- 之后又曾用 math.min(num, 9) 把高于 9 的设置砍成 9，两者都会让界面选的数字失效。
  local num = math.max(tonumber(rawNum) or 5, 5)
  local generalNum = num
  fk.qWarning(string.format("[fengsui-heg] 选将数设置 raw=%s -> %d, 人数=%d",
    tostring(rawNum), generalNum, #room.players))
  room:doBroadcastNotify("ShowToast", Fk:translate("#fengsuihegInitialNotices"))

  local lord = room:getLord() --[[@as ServerPlayer]]
  room:setCurrent(lord)
  lord.role = "hidden"

  local trskingdoms={
  ["wei"]="<b><font color='blue'>魏</font>",
  ["shu"]="<b><font color='red'>蜀</font>",
  ["wu"]="<b><font color='green'>吴</font>",
  ["qun"]="<b><font color='grey'>群</font>",
  ["jin"]="<b><font color='purple'>晋</font>",
}

  local allKingdoms = {} ---@type string[]
  table.forEach(room.general_pile, function(name)
    table.insertIfNeed(allKingdoms, Fk.generals[name].kingdom) -- 假设不会有只出现在副势力的势力
  end)
  table.removeOne(allKingdoms, "fengsui_neutral_old")
  table.removeOne(allKingdoms, "fengsui_neutral")
  table.removeOne(allKingdoms, "wild")
  if #allKingdoms > 4 and not room:getSettings("notBanToFourKingdoms") then
    local kingdoms = table.random(allKingdoms, 4)
    local unused = table.filter(allKingdoms, function(k)
      return not table.contains(kingdoms, k)
    end)
    local chinese_kingdoms = {}--转换成中文
    for _, kingdom in ipairs(unused) do
      table.insert(chinese_kingdoms, trskingdoms[kingdom])
    end
     for i = #room.general_pile, 1, -1 do
      local g = Fk.generals[room.general_pile[i]]
      if table.contains(unused, g.kingdom) or table.contains(unused, g.subkingdom) then
        table.remove(room.general_pile, i)
      end
    end
  -- 然后把武将牌堆弄好
    allKingdoms = kingdoms
    --禁势力动画，再公布结果
    room:doSuperLightBox("packages/fengsui/pkg/fengsui_effect/qml/Bankingdoms_" .. unused[1] .. ".qml")
    --空读条挡座位
    room:delay(3600)
    room:sendLog{
      type = "#KingdomFiltered",
      arg = table.concat(chinese_kingdoms, " "),
      toast = true,
    }
    room:setBanner("@heg_bankingdom", chinese_kingdoms)
  end
    table.sort(allKingdoms)

  -- 群雄割据：常规势力之间自由组合，中立者/野心家不进入本局选将牌堆。
  local warlordsOn = (function()
    local value = room:getSettings("fengsui_warlords")
    return value == true or value == 1 or value == "1" or value == "true"
  end)()
  if warlordsOn then
    for i = #room.general_pile, 1, -1 do
      local g = Fk.generals[room.general_pile[i]]
      if g and (g.kingdom == "wild" or g.kingdom == "fengsui_neutral_old" or
        g.kingdom == "fengsui_neutral") then
        table.remove(room.general_pile, i)
      end
    end
    room:sendLog{ type = "#fengsui_warlords_filter", toast = true }
  end

  -- 中立者/野心家总控已改为「禁用所有野心家/中立者」：开启后一类不留，
  -- 一键全禁。数量选项从总控里独立出来，不再受它开关约束——两项各自
  -- 独立生效：数量 N>0 时，从房间里「已被禁将列表排除之外」仍可用的
  -- 中立者/野心家里随机保留 N 个；N=0 则该类一个都不留。
  -- 两者都关闭且数量都为 0 时本段不介入，两类武将维持默认全部启用。
  -- 群雄割据按自身规则已把两类剔除，这里不再处理。
  local masterValue = room:getSettings("fengsui_enable_neutral_wild")
  local masterOn = masterValue == true or masterValue == 1 or
    masterValue == "1" or masterValue == "true"

  -- 数量选项脱离总控独立读取（不再有 masterOn and 的前置条件）。
  local randomNeutral = math.max(0, tonumber(room:getSettings("fengsui_random_neutral")) or 0)
  local randomWild = math.max(0, tonumber(room:getSettings("fengsui_random_wild")) or 0)
  if not warlordsOn and (masterOn or randomNeutral > 0 or randomWild > 0) then
    local function isNeutralKingdom(k)
      return k == "fengsui_neutral" or k == "fengsui_neutral_old"
    end
    -- 候选一律以房间将池为准：它已被 Fk:canUseGeneral 按禁将列表过滤，
    -- 因此天然只包含「未被禁用的」中立者/野心家。补回可见中立将时也
    -- 必须再查一次禁将，避免把玩家已经禁掉的武将偷渡回池。
    local function available(name)
      return name and not (room.disabled_generals and table.contains(room.disabled_generals, name))
    end
    for name, g in pairs(Fk.generals) do
      if g and not g.hidden and isNeutralKingdom(g.kingdom) and available(name) and
        not table.contains(room.general_pile, name) then
        table.insert(room.general_pile, name)
      end
    end
    -- 中立者候选按势力全量匹配：所有中立势力且未被房间禁用的武将都进入候选；
    -- 本局最终保留几名仍由「随机中立者武将数量」设置项决定，数量逻辑不改动。
    local neutralCandidates = {}
    for name, g in pairs(Fk.generals) do
      if g and isNeutralKingdom(g.kingdom) and available(name) then
        table.insert(neutralCandidates, name)
      end
    end
    local wildCandidates = table.filter(room.general_pile, function(name)
      local g = Fk.generals[name]
      return g and g.kingdom == "wild" and available(name)
    end)
    -- 总控开启即全禁：该类不保留任何一张；数量选项独立时只保留指定的 N 张。
    local selectedNeutral = masterOn and {} or
      table.random(neutralCandidates, math.min(randomNeutral, #neutralCandidates))
    local selectedWild = masterOn and {} or
      table.random(wildCandidates, math.min(randomWild, #wildCandidates))
    local selected = table.connect(selectedNeutral, selectedWild)
    local selectedSet = {}
    for _, name in ipairs(selected) do selectedSet[name] = true end
    for i = #room.general_pile, 1, -1 do
      local generalName = room.general_pile[i]
      local g = Fk.generals[generalName]
      if g and (g.kingdom == "wild" or isNeutralKingdom(g.kingdom)) and not selectedSet[generalName] then
        table.remove(room.general_pile, i)
      end
    end
    if #selectedNeutral > 0 then room:setBanner("@&enable_neutral_generals", selectedNeutral) end
    if #selectedWild > 0 then room:setBanner("@&enable_wildgenerals", selectedWild) end
    if #selected > 0 then
      room:sendLog{ type = "#fengsui_random_neutral_wild", arg = table.concat(table.map(selected, Util.TranslateMapper), " "), toast = true }
    else
      room:sendLog{ type = "#fengsui_neutral_wild_banned", toast = true }
    end
  end

  -- 拾遗包五名武将（周宣[无梦]/陈寿/孙鸢/刘徽/王徽风）本身是隐藏武将：
  -- 武将一览可见，但默认不进入任何将池。与「开启九变篇」绑定——开启时直接
  -- 把这五将插入选将池，关闭时不介入；玩家在武将一栏手动禁用者不插入。
  -- 放在所有势力/群雄/中立过滤之后，避免干扰"禁势力到四势力"等既有规则。
  local nineGenVal = room:getSettings("fengsui_enable_nine_variations")
  local nineGenOn = nineGenVal == true or nineGenVal == 1 or
    nineGenVal == "1" or nineGenVal == "true"
  local NINE_VARIATION_GENERALS = {
    "fengsui_heg__zhouxuan", "fengsui_heg__chenshou", "fengsui_heg__sunyuan",
    "fengsui_heg__liuhui", "fengsui_heg__wanghuifeng",
  }
  for _, name in ipairs(NINE_VARIATION_GENERALS) do
    if nineGenOn then
      local disabledByRoom = room.disabled_generals and
        table.contains(room.disabled_generals, name)
      if Fk.generals[name] and not disabledByRoom then
        table.insertIfNeed(room.general_pile, name)
      end
    else
      table.removeOne(room.general_pile, name)
    end
  end

  local players = room.players
  local generals = room:getNGenerals(#players * generalNum)
  table.shuffle(generals)
  -- askToChooseIniticalGeneral 在传入 generals 时按 #generals/#players 平分，
  -- 将池不足会让实际框数少于设置值，这里把差额记进日志便于排查。
  if #generals < #players * generalNum then
    fk.qWarning(string.format("[fengsui-heg] 将池不足：请求 %d 张，实得 %d 张，每人实际 %d 框",
      #players * generalNum, #generals, math.floor(#generals / #players)))
  end
   local dat, ext = room:askToChooseIniticalGeneral(lord, {
    targets = players,
    num = num,
    generals = generals,
    needDeputy = true,
    isHeg = true,
    skipSetup = true,
    enabledKingdoms = allKingdoms,
  })

  for _, player in ipairs(players) do
    local general, deputy = table.unpack(dat[player])
    room:setPlayerGeneral(player, general, true)
    room:setDeputyGeneral(player, deputy)

    room:setPlayerMark(player, "__heg_general", general)
    room:setPlayerMark(player, "__heg_deputy", deputy)

    if Fk.generals[general].kingdom == "wild" then
      room:setPlayerMark(player, "__heg_wild", 1)
    end
    room:setPlayerGeneral(player, "anjiang", true)
    room:setDeputyGeneral(player, "anjiang")
    local kingdomChosen = ext[player].kingdom
    room:setPlayerMark(player, "__heg_kingdom", kingdomChosen) -- 变野后变为wild
    room:setPlayerMark(player, "__heg_init_kingdom", kingdomChosen) -- 保存初始势力
  end
end

function HegLogic:broadcastGeneral()
  local room = self.room
  local players = room.players

  if self.room:getSettings("showseat") == "heg_afterchoosegenerals" then
    self.room:arrangeSeats(room:getTag("heg_showseat_record"))
  end

  for _, p in ipairs(players) do
    assert(p.general ~= "")
    local general = Fk.generals[p:getMark("__heg_general")]
    local deputy = Fk.generals[p:getMark("__heg_deputy")]
    local dmaxHp = deputy.maxHp + deputy.deputyMaxHpAdjustedValue
    local gmaxHp = general.maxHp + general.mainMaxHpAdjustedValue
    p.maxHp = (dmaxHp + gmaxHp) // 2
    -- p.hp = math.floor((deputy.hp + general.hp) / 2)
    p.hp = p.maxHp
    -- p.shield = math.min(general.shield + deputy.shield, 5)
    p.shield = 0
    -- TODO: setup AI here

    room:broadcastProperty(p, "general")
    room:broadcastProperty(p, "deputyGeneral")
    room:broadcastProperty(p, "maxHp")
    room:broadcastProperty(p, "hp")
    room:broadcastProperty(p, "shield")

    p.role = p:getMark("__heg_wild") == 1 and "wild" or p:getMark("__heg_kingdom") -- general.kingdom -- 为了死亡时log有势力提示

    if (dmaxHp + gmaxHp) % 2 == 1 then
      p:setMark("HalfMaxHpLeft", 1)
      p:doNotify("SetPlayerMark", { p.id, "HalfMaxHpLeft", 1})
    end
    if general:isCompanionWith(deputy) then
      p:setMark("CompanionEffect", 1)
      p:doNotify("SetPlayerMark", { p.id, "CompanionEffect", 1})
    end
  end
end

function HegLogic:prepareDrawPile()
  GameLogic.prepareDrawPile(self)

  local room = self.room

  -- 九变篇「奇珍牌弃牌堆」：开启时挂上全局监听技能并在左上角显示牌堆，
  -- 关闭时不显示（技能内部也会再判一次开关）。
  local nineOn = false
  local nineVal = room:getSettings("fengsui_enable_nine_variations")
  nineOn = nineVal == true or nineVal == 1 or nineVal == "1" or nineVal == "true"
  if nineOn then
    if Fk.skills["#fengsui_qizhen_pile"] then
      room:addSkill(Fk.skills["#fengsui_qizhen_pile"])
    end
    room:setBanner("@$fengsui_qizhen_discard", {})
  end

  local allianceCards = table.clone(H.allianceCards)
  local addAllianceMark = function(c)
    for i = #allianceCards, 1, -1 do
      local cc = allianceCards[i]
      if c.name == cc[1] and c.suit == cc[2] and c.number == cc[3] then
        room:setCardMark(c, "@@alliance-public", 1)
        table.remove(allianceCards, i)
        break
      end
    end
  end
  for _, cid in ipairs(room.draw_pile) do
    addAllianceMark(Fk:getCardById(cid))
  end
  for _, cid in ipairs(room.void) do
    addAllianceMark(Fk:getCardById(cid))
  end
end

local function addHegSkill(player, skill, room)
  player:addFakeSkill(skill)
  local toget = {table.unpack(skill.related_skills)}
  table.insert(toget, skill)
  for _, s in ipairs(toget) do
    if s:isInstanceOf(TriggerSkill) then
      room.logic:addTriggerSkill(s)
    end
  end
end

function HegLogic:attachSkillToPlayers()
  local room = self.room
  local players = room.alive_players

  for _, p in ipairs(players) do
    -- UI
    p:setMark("@seat", "seat#" .. tostring(p.seat))
    p:doNotify("SetPlayerMark", { p.id, "@seat", "seat#" .. tostring(p.seat)})

    local general = Fk.generals[p:getMark("__heg_general")]
    local skills = general:getSkillNameList(true)
    local hasRevealSkill = false
    for _, sn in ipairs(skills) do
      local s = Fk.skills[sn]
      if not s:hasTag(Skill.DeputyPlace) then
        addHegSkill(p, s, room)
        if not hasRevealSkill and s:hasTag(Skill.Compulsory) then
          hasRevealSkill = true
        end
      end
    end

    local deputy = Fk.generals[p:getMark("__heg_deputy")]
    if deputy then
      skills = deputy:getSkillNameList(true)
      for _, sn in ipairs(skills) do
        local s = Fk.skills[sn]
        if not s:hasTag(Skill.MainPlace) then
          addHegSkill(p, s, room)
          if not hasRevealSkill and s:hasTag(Skill.Compulsory) then
            hasRevealSkill = true
          end
        end
      end
    end

    local revealVal = room:getSettings("fengsui_reveal_count")
    local revealCount = (revealVal == "无限") and -1 or (tonumber(revealVal) or 0)
    if hasRevealSkill and revealCount ~= 0 then
      p:addFakeSkill("reveal_skill&")
      room:setPlayerMark(p, "fengsui_reveal_max", revealCount)
      room:setPlayerMark(p, "fengsui_reveal_remain", revealCount > 0 and revealCount or -1)
    end
  end

    -- 观看下家副将
  if room:getSettings("heg__watchDeputy") then
    room:sendLog{
      type = "#WatchNextPlayerDeputyLog",
    }
    local req = Request:new(players, "CustomDialog")
    req.focus_text = "watch_nextGeneral"
    local path = "packages/fengsui/pkg/fengsui_effect/qml/KnownBothBox.qml"
    for _, p in ipairs(players) do
      local next = p:getNextAlive()
      local dat = {next.general, next:getMark("__heg_deputy"), tostring(next.seat)}
      req:setData(p, {
        path = path,
        data = dat,
      })
      p:doNotify("GameLog", {
        type = "#Watch_general",
        from = p.id,
        to = {next.id},
        arg = next:getMark("__heg_deputy"),
      })
    end
    req:ask()
  end

  room:doBroadcastNotify("ShowToast", Fk:translate("#fengsuihegInitialNotices"))
end

local heg_getlogic = function()
  local h = GameLogic:subclass("HegLogic")
  for k, v in pairs(HegLogic) do
    h[k] = v
  end
  return h
end

heg = fk.CreateGameMode{
  name = "fengsui_heg__mode",
  minPlayer = 2,
  maxPlayer = 10,
  main_mode = "heg_mode",
  rule = "zeheg_rule",
  logic = heg_getlogic,
  is_counted = function(self, room)
    return #room.players >= 6
  end,
  whitelist = {
    "new_heg_generals",
    "new_heg_zqdl",
    "new_heg_ld",
    "new_heg_jyzs",
    "new_heg_kann",
    "new_heg_zhbh",
    "new_heg_zfxp",
    "new_heg_offline",

    "hegemony_cards",
    "strategic_advantage",
    "nine_variations",
    "lordcards",
    "jyzs_cards",
    "kanncards",

    "fengsui_hebi",
    "fengsui_cards",
    "fengsui_liwu",
    "fengsui_qingluan",
    "fengsui_guci",
    "fengsui_shiyi",
  },
  winner_getter = function(self, victim)
    local room = victim.room
    local alive = table.filter(room.alive_players, function(p)
      return not p.surrendered
    end)
    local kingdom = ""
    if #alive == 1 then
      kingdom = alive[1].role
    end

      local winner -- = alive[1]
      for _, p in ipairs(alive) do
        if p.kingdom ~= "unknown" then
          winner = p
          break
        end
      end
    if not winner then return "" end
      kingdom = H.getKingdom(winner)
      local i = H.getKingdomPlayersNum(room, true)[kingdom]
      for _, p in ipairs(alive) do
        if not H.compareExpectedKingdomWith(p, winner, nil, true) then
          return ""
        end
        if p.kingdom == "unknown" then
          i = i + 1
        end
      end
       if i > #room.players // 2 and not H.getHegLord(room, winner) then return "" end
      for _, p in ipairs(room.players) do
        if p.general == "anjiang" then
          room:setPlayerProperty(p, "general", p:getMark("__heg_general"))
        end
        if p.deputyGeneral == "anjiang" then
          room:setPlayerProperty(p, "deputyGeneral", p:getMark("__heg_deputy"))
        end
      end
    return kingdom
  end,
  surrender_func = function(self, playedTime)
    local winner
    local kingdomCheck = true
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      -- 场上有未明置的主将时不能投降
      if p.general == "anjiang" then
        kingdomCheck = false
        break
      end
      if p ~= Self then
        if not winner then
          winner = p
        elseif not H.compareKingdomWith(winner, p, nil, true) then
          kingdomCheck = false
          break
        end
      end
    end
    return { { text = "heg: besieged on all sides", passed = kingdomCheck } }
  end,

  build_draw_pile = function(self)
    -- 「开启九变篇」开关与扩展包勾选绑定：
    --   开 → 强制启用九变篇包、自动关闭势备篇包；
    --   关 → 关闭九变篇包，势备篇不自动开回（玩家需手动勾选才生效）。
    -- 这两个包都是纯卡牌包（无武将），改禁用包不会影响选将。
    -- 必须在 GameMode.buildDrawPile 之前改 disabled_packs，因为 getAllCardIds
    -- 就是按它过滤卡片的。self 是 GameMode 没有 room 字段，用 Fk:currentRoom()。
    local room = Fk:currentRoom()
    local nineOn = false
    if room and room.getSettings then
      local value = room:getSettings("fengsui_enable_nine_variations")
      nineOn = value == true or value == 1 or value == "1" or value == "true"
    end
    if room and room.disabled_packs then
      if nineOn then
        table.removeOne(room.disabled_packs, "nine_variations")
        table.insertIfNeed(room.disabled_packs, "strategic_advantage")
      else
        table.insertIfNeed(room.disabled_packs, "nine_variations")
        -- 势备篇保持玩家原本的勾选状态，不自动开回：需手动勾选才进牌堆。
      end
    end

    local draw, void = GameMode.buildDrawPile(self)

    -- 兜底：即使外部改了禁用包，也按开关再剔除一次对方包的特色牌，
    -- 保证两篇互斥。基础牌（杀/闪/桃/酒/无懈/火杀/雷杀）不参与，始终齐全。

    -- 通用基础牌白名单：这些牌在两包里只是额外的花色/点数实例，始终留在牌堆。
    local BASIC_CARD_NAMES = {
      slash = true, jink = true, peach = true, analeptic = true,
      nullification = true, heg__nullification = true,
      fire__slash = true, thunder__slash = true,
    }
    -- 按包名剔除其特色牌（跳过基础牌）
    local removeSpecialties = function(packName)
      for i = #draw, 1, -1 do
        local card = Fk:getCardById(draw[i])
        if card and card.package and card.package.name == packName
          and not BASIC_CARD_NAMES[card.name] then
          table.insert(void, table.remove(draw, i))
        end
      end
    end
    if nineOn then
      removeSpecialties("strategic_advantage")  -- 开九变篇：剔除势备篇特色牌
      -- 九州鼎：照官方国战，开局从牌堆移入 void，随后由 zeheg_rule 的 GameStart
      -- effect 置于弃牌堆（此处只处理开局牌堆；洗牌后的处理在 zeheg_rule）。
      -- 只有开九变篇才处理：关九变篇时九州鼎已被上面的互斥剔除进 void，
      -- 开局 effect 不会再把它放回弃牌堆，避免关九变篇仍出现九州鼎。
      for i = #draw, 1, -1 do
        local card = Fk:getCardById(draw[i])
        if card and card.name == "nine_tripod_cauldrons" then
          table.insert(void, table.remove(draw, i))
        end
      end
    else
      removeSpecialties("nine_variations")      -- 关九变篇：剔除九变篇特色牌
    end

    for i = #draw, 1, -1 do
      local card = Fk:getCardById(draw[i])
      if H.convertCards[card.name] then
        local name = H.convertCards[card.name]
        if table.find(draw, function(c)
          return Fk:getCardById(c).name == name
        end) then
          local id = table.remove(draw, i)
          table.insert(void, id)
        end
      end
    end

    return draw, void
  end,
  reward_punish = function (self, victim, killer)
    local room = victim.room
    -- 怀香/绝嗣只改变本回合的显示势力，奖惩仍按其原势力结算。
    local function rewardKingdom(p)
      if not p then return "unknown" end
      if p.kingdom == "unknown" then
        local original = p:getMark("fengsui_heg__huaixiang_original_kingdom-turn")
        if type(original) ~= "string" or original == "" then
          original = p:getMark("fengsui_heg__juesi_original_kingdom")
        end
        if type(original) == "string" and original ~= "" then return original end
      end
      return H.getKingdom(p)
    end
    local function sameKingdomCount(p)
      local kingdom = rewardKingdom(p)
      if kingdom == "unknown" then return 0 end
      return #table.filter(room.alive_players, function(x) return rewardKingdom(x) == kingdom end)
    end
    local reward = {victim = victim, killer = killer, replaced = false}
    local shangmuReward = victim:getMark("fengsui_heg__shangmu_reward")
    if killer and shangmuReward > 0 then
      if not killer.dead then
        killer:drawCards(shangmuReward, "fengsui_heg__shangmu")
        if killer.deputyGeneral ~= "anjiang" then killer:hideGeneral(true) end
        H.transformGeneral(room, killer, false, false, 1, "fengsui_heg__shangmu")
      end
      room:setPlayerMark(victim, "fengsui_heg__shangmu_reward", 0)
      return
    end
    local duoshouReward = victim:getMark("fengsui_toaru__heg__duoshou_reward")
    if killer and duoshouReward > 0 then
      if not killer.dead then killer:drawCards(duoshouReward, "fengsui_toaru__heg__duoshou") end
      room:setPlayerMark(victim, "fengsui_toaru__heg__duoshou_reward", 0)
      return
    end
    if killer and killer:isAlive() and rewardKingdom(killer) ~= "unknown" then
      room.logic:trigger(H.KillRewardExecuting, killer, reward)
    end
    if killer and not reward.replaced then
      if rewardKingdom(killer) ~= "unknown" and not killer.dead then
        local times = 1
        if room:getBanner("additional_reward") then --贾充
          times = 1 + room:getBanner("additional_reward")
        end
        -- 因为建国，修改奖惩；如果还没建国
        if killer.kingdom == "wild" and killer:getMark("__heg_construct_wild") == 0 and killer:getMark("__heg_join_wild") == 0 then
          killer:drawCards(times * 3, "kill")
        elseif rewardKingdom(killer) == rewardKingdom(victim) then
          if not (room.logic:getCurrentEvent():findParent(GameEvent.Death, true).data.extra_data or {}).ignorePunishment then --朱灵
          killer:throwAllCards("he")
          end
        else
          killer:drawCards(times * (sameKingdomCount(victim) + 1), "kill")
        end
      end
    end
    if string.find(victim.general, "lord") then
      local players = (table.filter(room.players, function(p) return
        (p:getMark("__heg_kingdom") == victim.kingdom or (p.dead and p.kingdom == victim.kingdom)) and p ~= victim and p.kingdom ~= "wild"
      end))
      room:sortByAction(players)
      local function wildChooseKingdom(player, generalName)
        local allKingdoms ={"wei", "shu", "wu", "qun", "jin", "unknown", "hidden"}

        local choice
        local all_choices = table.clone(H.wildKingdoms)
        local choices = table.clone(all_choices)
        for _, p in ipairs(room.players) do
          table.removeOne(choices, p.role)
        end
        if player.general == generalName and H.kingdomMapper[generalName] and H.kingdomMapper[generalName] ~= player.role then -- 野心家钦定
          if table.contains(choices, H.kingdomMapper[generalName]) then
            choice = H.kingdomMapper[generalName]
          else
            choice = room:askToChoice(player, {
              choices = choices,
              skill_name = "fengsuiheg_rule",
              prompt = "#wild-choose",
              cancelable = false,
              all_choices = all_choices,
            })
          end
        elseif table.contains(allKingdoms, player.role) then
          choice = room:askToChoice(player, {
            choices = choices,
            skill_name = "fengsuiheg_rule",
            prompt = "#wild-choose",
            cancelable = false,
            all_choices = all_choices,
          })
        end
        if choice then
          player.role = choice
          room:setPlayerProperty(player, "role_shown", true)
          room:broadcastProperty(player, "role")
          room:sendLog{
            type = "#WildChooseKingdom",
            from = player.id,
            arg = choice,
            arg2 = "wild",
          }
        end
      end
      for _, p in ipairs(players) do
        local oldKingdom = p.kingdom
        room:setPlayerMark(p, "__heg_kingdom", "wild")
        if oldKingdom ~= "unknown" then
          room:setPlayerProperty(p, "kingdom", "wild")
          if not p.dead then
            wildChooseKingdom(p, p.general)
          end
        end
      end
    end
  end,
  friend_enemy_judge = function (self, targetOne, targetTwo)
    return H.compareExpectedKingdomWith(targetOne, targetTwo)
  end,
}

heg.ui_settings = {
  --君主替换
   W.PreferenceGroup {
    title = "hegemony_special_rule",

    W.SwitchRow {
      _settingsKey = "heg__lordconvert",
      title = "heg_settings__lordconvert",
    },

  --公布座次时机
    W.ComboRow {
      _settingsKey = 'showseat',
      title = 'heg__showseat',
      model = {
        'heg_afterchoosegenerals',
        'heg_beforechoosegenerals',
      }
    },
  },

  --查看下家副将
  W.PreferenceGroup {
    title = "hegemony_additional_rule",

    --鏖战版本
    W.SwitchRow {
      _settingsKey = "oldBattleRoyal",
      title = "heg_old_battle_royal",
    },

    W.SwitchRow {
      _settingsKey = "heg__watchDeputy",
      title = "heg_watch_next_deputy",
   },
    --洗牌鏖战
    W.SwitchRow {
      _settingsKey = "enterBattleRoyalOnFirstShuffle",
      title = "heg_enter_battle_royal_on_first_shuffle",
    },

    W.SwitchRow {
      _settingsKey = "notBanToFourKingdoms",
      title = "fengsui_no_ban_kingdom",
    },

    W.SwitchRow {
      _settingsKey = "fengsui_warlords",
      title = "fengsui_warlords",
    },

    -- 群雄割据子功能：势力固定跟随主将，不再取主副将势力并集。
    W.SwitchRow {
      _settingsKey = "fengsui_warlords_kingdom_follow_main",
      title = "fengsui_warlords_kingdom_follow_main",
    },

    -- 双势力武将只能做副将，不能占据主将位。
    W.SwitchRow {
      _settingsKey = "fengsui_double_general_only_deputy",
      title = "fengsui_double_general_only_deputy",
    },

    -- 九变篇：开启后本局把九变牌（奇珍等）加入牌堆；关闭则不放。
    W.SwitchRow {
      _settingsKey = "fengsui_enable_nine_variations",
      title = "fengsui_enable_nine_variations",
    },

    W.SwitchRow {
      _settingsKey = "fengsui_enable_neutral_wild",
      title = "fengsui_enable_neutral_wild",
    },

    -- 数量选项已从「禁用所有野心家/中立者」总控中独立出来，始终可用。
    W.ComboRow {
      _settingsKey = "fengsui_random_neutral",
      title = "fengsui_random_neutral",
      model = { "0", "1", "2", "3", "4", "5" },
    },

    W.ComboRow {
      _settingsKey = "fengsui_random_wild",
      title = "fengsui_random_wild",
      model = { "0", "1", "2", "3", "4", "5" },
    },

    W.ComboRow {
      _settingsKey = "fengsui_reveal_count",
      title = "fengsui_reveal_count",
      model = { "0", "1", "3", "5", "10", "无限" },
    },

    W.SwitchRow {
      _settingsKey = "fengsui_remove_fuli",
      title = "fengsui_remove_fuli",
    },

    --首死下局一号位
    W.SwitchRow {
      _settingsKey = "firstdeadnextseat1",
      title = "heg__firstdeadnextseat1",
    },

    -- 智能 AI 对局：不勾选时完全走引擎原版 AI
    W.SwitchRow {
      _settingsKey = "fengsui_smart_ai",
      title = "fengsui_smart_ai",
    },
  },
 }

local notice = "此模式为<b><font color='red'>烽燧燎原专属扩展国战模式</b><br><b><font color='purple'>开局随机禁用一个势力</font></b>"

Fk:loadTranslationTable{
  ["fengsui_heg__mode"] = "燎原之战",
  [":fengsui_heg__mode"] = heg_description,
  ["zeheg_rule"] = "亮将",
  ["fengsuiheg_rule"] = "国战规则",
  ["revealAll"] = "全部明置",
  ["@heg_bankingdom"] = "禁用势力  ",
  ["#KingdomFiltered"] = "本局禁用势力为: %arg",
  ["#fengsui_random_neutral_wild"] = "本局随机中立者/野心家：%arg",
  ["#fengsui_warlords_filter"] = "群雄割据：中立者与野心家武将已退出本局选将",

  ["fengsui_smart_ai"] = "开启 智能AI对局",
  ["help: fengsui_smart_ai"] = "勾选后，本局人机使用烽燧增强 AI（会评估势力人数、血线、手牌代价与补刀机会）；不勾选则完全使用游戏原版 AI。",
  ["hegemony_special_rule"] = "特殊规则",
  ["heg_settings__lordconvert"] = "君主替换",
  ["help: heg_settings__lordconvert"] = "满足条件时可将同名普通武将替换为君主武将",
  ["heg__showseat"] = "公布座次时机",
  ["heg_afterchoosegenerals"] = "选将后公布座次",
  ["heg_beforechoosegenerals"] = "选将前公布座次",
  ["hegemony_additional_rule"] = "国战附加规则",
  ["heg_old_battle_royal"] = "19版鏖战",
  ["help: heg_old_battle_royal"] = "进入鏖战后，牌堆中的【桃】视为【杀】或【闪】",
  ["heg_watch_next_deputy"] = "观看下家副将",
  ["help: heg_watch_next_deputy"] = "游戏开始前观看下家的副将",
  ["fengsui_no_ban_kingdom"] = "关闭开局禁用一个势力",
  ["help: fengsui_no_ban_kingdom"] = "勾选后，开局不再随机禁用一个势力。默认不勾选，开局照常随机禁用一个势力。",
  ["fengsui_warlords"] = "群雄割据",
  ["help: fengsui_warlords"] = "开启后可自由组合不同势力的武将，禁用中立者和野心家武将；同一势力人数达到全场人数的三分之一后，该势力的下一名角色成为野心家。",
  ["fengsui_warlords_kingdom_follow_main"] = "群雄割据：势力跟随主将",
  ["help: fengsui_warlords_kingdom_follow_main"] = "群雄割据的子功能。开启后角色势力固定取主将势力，不再由主副将势力共同决定。仅在开启「群雄割据」时有效。",
  ["fengsui_double_general_only_deputy"] = "双势力武将只能做副将",
  ["help: fengsui_double_general_only_deputy"] = "开启后，带双势力（有副势力）的武将不能放在主将位，只能作为副将出场。",
  ["fengsui_enable_nine_variations"] = "开启九变篇",
  ["help: fengsui_enable_nine_variations"] = "本开关与扩展包勾选绑定。开启后强制启用「国战·九变篇」牌堆（奇珍装备等）并自动关闭「国战·势备篇」；关闭后九变篇牌堆关闭，势备篇不会自动开启，需在扩展包中手动勾选才生效。两包的杀、闪、桃、酒、无懈等基础牌始终保留。",
  ["fengsui_enable_neutral_wild"] = "禁用所有野心家/中立者",
  ["help: fengsui_enable_neutral_wild"] = "开启后本局一键禁用全部野心家与中立者武将，一个都不留。下方两项数量设置已独立于本开关，可单独使用。群雄割据按自身规则处理，不受本开关影响。",
  ["fengsui_random_neutral"] = "随机中立者武将数量（独立）",
  ["fengsui_random_wild"] = "随机野心家武将数量（独立）",
  ["@&enable_neutral_generals"] = "本局中立者",
  ["@&enable_wildgenerals"] = "本局野心家",
  ["#fengsui_neutral_wild_banned"] = "本局中立者与野心家武将已全部禁用",
  ["#wild-choose"] = "野心家建国：选择你要成为的势力！",
  ["#wild_join-choose"] = "加入建国",
  ["help: fengsui_random_neutral"] = "独立于「禁用所有野心家/中立者」开关，随时可用。从房间禁将列表之外仍未被禁用的中立者武将里随机保留指定数量（0至5，0 表示一个都不留，其余中立者全部禁用）。<br>中立者可与任意势力武将组合，和双势力组合开局需自选势力，不可与野心家或另一名中立者组合；单独明置时仍视为未确定势力，亮出另一张武将牌后确定势力。",
  ["help: fengsui_random_wild"] = "独立于「禁用所有野心家/中立者」开关，随时可用。从房间禁将列表之外仍未被禁用的野心家武将里随机保留指定数量（0至5，0 表示一个都不留，其余野心家全部禁用）。",
  ["fengsui_reveal_count"] = "出牌阶段主动亮将次数",
  ["help: fengsui_reveal_count"] = "0 表示本局出牌阶段不出现亮将按钮；1/3/5/10 表示每名角色每出牌阶段可主动亮将的次数，亮将按钮上显示本阶段剩余次数，用尽后按钮不可用；无限表示不限次数，亮将按钮不显示次数。回合开始时的主动亮将不计入。",
  ["fengsui_neutral_rule_help"] = "中立者机制：中立者可与魏、蜀、吴、群、晋势力武将组合；单独明置时仍视为未确定势力，亮出另一张武将牌后确定势力；不可与野心家或另一名中立者组合。",
  ["help: fengsui_neutral_rule_help"] = "中立者机制：中立者可与魏、蜀、吴、群、晋势力武将组合；单独明置时仍视为未确定势力，亮出另一张武将牌后确定势力；不可与野心家或另一名中立者组合。",
  ["fengsui_remove_fuli"] = "删除【赋礼】事件",
  ["help: fengsui_remove_fuli"] = "开启后，鏖战事件池不再包含【赋礼】。",
  ["heg_enter_battle_royal_on_first_shuffle"] = "第一次洗牌进入鏖战",
  ["heg__firstdeadnextseat1"] = "首死玩家下局成为一号位",

  ["#fengsuihegInitialNotices"] = notice
}

-- 出牌阶段主动亮将次数：给核心 reveal_skill& 挂上右上角剩余次数角标与用尽禁用闸门
-- 此顶层代码在客户端与服务端加载本文件时都会执行，使角标在客户端也能显示
-- 不改动核心文件；仅在 fengsui 模式（fengsui_reveal_max > 0）时生效，非 fengsui 模式不影响原行为
do
  local revealSkill = Fk.skills["reveal_skill&"]
  if revealSkill and revealSkill.canUse and not revealSkill.__fengsui_reveal_patched then
    local origCanUse = revealSkill.canUse
    revealSkill.canUse = function(self, player, card, extra_data)
      if (player:getMark("fengsui_reveal_max") or 0) <= 0 then
        return origCanUse(self, player, card, extra_data)
      end
      if player.phase ~= Player.Play then return false end
      if (player:getMark("fengsui_reveal_remain") or 0) <= 0 then return false end
      return origCanUse(self, player, card, extra_data)
    end
    revealSkill.times = function(self, player)
      if (player:getMark("fengsui_reveal_max") or 0) <= 0 then return -1 end
      return player:getMark("fengsui_reveal_remain")
    end
    revealSkill.__fengsui_reveal_patched = true
  end
end

return heg
