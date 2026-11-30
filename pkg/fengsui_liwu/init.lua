local extension = Package:new("fengsui_liwu")
extension.extensionName = "fengsui"
extension.game_modes_whitelist = { "new_heg_mode", "fengsui_heg__mode" }

-- 当前子包武将注册顺序
local sunsuo = General:new(extension, "fengsui_heg__sunsuo", "wei", 3, 3, General.Female)
sunsuo:addSkills { "fengsui_heg__fenshuang", "fengsui_heg__yingmian" }

local liuxun = General:new(extension, "fengsui_heg__liuxun", "wei", 3,3, General.Female)
liuxun:addSkill("fengsui_heg__neixi")
liuxun:addSkill("fengsui_heg__wuli")

local zhangyu = General:new(extension, "fengsui_heg__zhangyu", "shu", 3)
zhangyu:addSkills { "fengsui_heg__yuzhao", "fengsui_heg__gumeng" }

local wuxian = General:new(extension, "fengsui_heg__wuxian", "shu", 3, 3, General.Female)
wuxian:addCompanions("hs__liubei")
wuxian:addCompanions("ol_heg__wuyi")
wuxian:addSkills { "fengsui_heg__guixiang", "fengsui_heg__fumian" }

local fengsui_heg__heji = General:new(extension, "fengsui_heg__heji", "wu", 3, 3, General.Female)
-- 孙鸢不再与何姬构成珠联璧合（2026-11-13 移除）。
fengsui_heg__heji:addSkills { "fengsui_heg__guru", "fengsui_heg__weihou" }

local lutan = General:new(extension, "fengsui_heg__lutan", "wu", 3, 3, General.Female)
lutan:addCompanions("ld__lukang")
lutan:addSkills { "fengsui_heg__anliu", "fengsui_heg__kuanqu" }

local douwu = General:new(extension, "fengsui_heg__douwudoumiao", "qun", 4, 4, General.Bigender)
douwu:addSkills { "fengsui_heg__bahuan", "fengsui_heg__youhuan" }

local zhanghuan = General:new(extension, "fengsui_heg__zhanghuan", "qun", 4)
zhanghuan:addSkills { "fengsui_heg__yiju", "fengsui_heg__shuguo" }

local jiabao = General:new(extension, "fengsui_heg__jiabao", "jin", 3, 3, General.Female)
jiabao:addSkills { "fengsui_heg__gaofan", "fengsui_heg__yuyun" }

local weijie = General:new(extension, "fengsui_heg__weijie", "jin", 3)
weijie:addSkills { "fengsui_heg__shenyu", "fengsui_heg__siji" }

weijie:addCompanions("fengsui_heg__wangqian")


Fk:loadTranslationTable{
  ["fengsui_heg__zhongyu"] = "钟毓",
  ["#fengsui_heg__zhongyu"] = "煌兴时砭",
  ["designer:fengsui_heg__zhongyu"] = "公冶长风",
  ["illustrator:fengsui_heg__zhongyu"] = "官方",
  ["cv:fengsui_heg__zhongyu"] = "暂无",
  ["fengsui_heg__tijian"] = "提谏",
  [":fengsui_heg__tijian"] = "与你势力相同的角色于其回合内使用的第X张牌指定目标后，你可令此牌任一目标重铸X张牌（X为此牌牌名字数）。",
  ["#fengsui_heg__tijian-invoke"] = "提谏：是否令此牌任一目标重铸X张牌？",
  ["#fengsui_heg__tijian-target"] = "提谏：选择此牌的一个目标",
  ["fengsui_heg__huanghan"] = "惶汉",
  [":fengsui_heg__huanghan"] = "当你受到伤害后，你可以摸X张牌并弃置此技能本轮发动次数张牌（X为造成伤害的牌的牌名字数且至少为1）。",
  ["#fengsui_heg__huanghan-invoke"] = "惶汉：是否摸 %arg 张牌并弃置本轮发动次数张牌？",
  ["@[fengsui_heg__huanghan]"] = "惶汉",
  ["$fengsui_heg__tijian1"] = "盛暑行师，兵者所慎，实非至尊动轫之时。",
  ["$fengsui_heg__tijian2"] = "水旱不时，帑藏空虚，凡此之类，可须丰年。",
  ["$fengsui_heg__huanghan1"] = "臣一介凡夫，睹龙颜、摄龙威，敢不惶恐。",
  ["$fengsui_heg__huanghan2"] = "帝王者，臣子之君父，父威如煌，安敢不惧。",
  ["~fengsui_heg__zhongyu"] = "毓愿偿吾弟之罪，以身代死。",
}

Fk:loadTranslationTable{
  ["fengsui_heg__zhanghuan"] = "张奂",
  ["#fengsui_heg__zhanghuan"] = "正节之身",
  ["designer:fengsui_heg__zhanghuan"] = "公冶长风",
  ["illustrator:fengsui_heg__zhanghuan"] = "官方",
  ["cv:fengsui_heg__zhanghuan"] = "暂无",
  ["fengsui_heg__yiju"] = "义拒",
  [":fengsui_heg__yiju"] = "锁定技，当与你势力相同的角色成为“戍国”牌的目标后，取消之。当你失去“戍国”牌后，若此时为你的回合内，你摸一张牌，否则你弃置一张牌。",
  ["fengsui_heg__shuguo"] = "戍国",
  [":fengsui_heg__shuguo"] = "每回合结束时，若当前回合角色弃置过牌且花色均不同，你可以获得其中一张。",
  ["#fengsui_heg__shuguo-choose"] = "戍国：你可以获得当前回合角色弃置的一张牌",
  ["@@fengsui_heg__shuguo"] = "戍国",
  ["@@fengsui_heg__shuguo-inhand"] = "戍国",
  ["$fengsui_heg__yiju1"] = "董卓之缣，如豺狼之皮，浸透腥膻、臭不可闻！",
  ["$fengsui_heg__yiju2"] = "如此不义之物，安敢污我门庭！",
  ["$fengsui_heg__shuguo1"] = "奂不才，愿效定远故事，持节万里、靖清朔漠！",
  ["$fengsui_heg__shuguo2"] = "劲弩射天狼，既于燕然勒石，不须麟阁列像。",
  ["~fengsui_heg__zhanghuan"] = "如此边关月，不照故园秋。",

  ["fengsui_heg__xuelingyun"] = "薛灵芸",
  ["#fengsui_heg__xuelingyun"] = "红绣织情",
  ["designer:fengsui_heg__xuelingyun"] = "公冶长风",
  ["illustrator:fengsui_heg__xuelingyun"] = "官方",
  ["cv:fengsui_heg__xuelingyun"] = "暂无",
  ["fengsui_heg__siqi"] = "思泣",
  [":fengsui_heg__siqi"] = "当你受到伤害后，你可以亮出牌堆底的X张牌并获得其中的基本牌和装备牌（X为同势力角色数）。",
  ["#fengsui_heg__siqi-invoke"] = "思泣：是否亮出牌堆底并获得其中的基本牌和装备牌？",
  ["fengsui_heg__qiaozhi"] = "巧织",
  [":fengsui_heg__qiaozhi"] = "当你的牌每回合首次因使用或弃置而进入弃牌堆后，若其中有红色牌，你可展示之并将之置于牌堆底，然后与当前回合角色依次摸一张牌。",
  ["#fengsui_heg__qiaozhi-invoke"] = "巧织：是否展示所有这些红牌并将其置于牌堆底，然后与当前回合角色依次摸一张牌？",
  ["$fengsui_heg__siqi1"] = "不觉红泪尽，别时惟啼声。",
  ["$fengsui_heg__siqi2"] = "红泪清歌，此去难归。",
  ["$fengsui_heg__qiaozhi1"] = "金丝绕指柔，丝缕织成愁。",
  ["$fengsui_heg__qiaozhi2"] = "与谁同坐，明月，霓裳，我。",
  ["~fengsui_heg__xuelingyun"] = "露初晞，夜来归，谁复对月夜织衣。",
}


Fk:loadTranslationTable{
  ["fengsui_heg__zhouxuan"] = "周宣",
  ["#fengsui_heg__zhouxuan"] = "醒踌者",
  ["designer:fengsui_heg__zhouxuan"] = "公冶长风",
  ["illustrator:fengsui_heg__zhouxuan"] = "官方",
  ["cv:fengsui_heg__zhouxuan"] = "暂无",
  ["fengsui_heg__wumei"] = "寤寐",
  [":fengsui_heg__wumei"] = "当你明置或暗置此武将牌时，你摸两张牌且可以视为使用一张<a href=':tricky_heist'>【巧取豪夺】</a>，然后若你因此获得奇珍牌，你本回合使用牌无次数限制。",
  ["#fengsui_heg__wumei"] = "寤寐：你可以视为使用【巧取豪夺】",
  ["fengsui_heg__jiemeng"] = "解梦",
  [":fengsui_heg__jiemeng"] = "当你受到伤害后，你可以视为对一名确定势力的角色使用一张<a href=':overbearing'>【咄咄逼人】</a>，若其因此受到伤害且你武将牌均明置，你暗置此武将牌。",
  ["#fengsui_heg__jiemeng"] = "解梦：你可以视为对一名确定势力的角色使用【咄咄逼人】",
    ["$fengsui_heg__wumei1"] = "大梦落雪三千丈，可将暮鸿筑玉京。",
      ["$fengsui_heg__wumei2"] = "雪者水之形也，冰者雪之骨也，其态左而其质右。",
  ["$fengsui_heg__wumei3"] = "梦中所见，皆是心中未平之事。",
  ["$fengsui_heg__wumei4"] = "一枕黄粱未醒，且看风雪换人间。",
          ["$fengsui_heg__jiemeng1"] = "暮雪纷飞，寒气盈野，煨红泥火炉，饮新醅绿蚁。",
      ["$fengsui_heg__jiemeng2"] = "骚客履薄冰，不知梦外落雪、梦中霜寒。",
  ["$fengsui_heg__jiemeng3"] = "梦可解，局难解，唯以此身试之。",
  ["$fengsui_heg__jiemeng4"] = "若问吉凶，且看今夜谁先惊醒。",
  ["~fengsui_heg__zhouxuan"] = "雪漫青山处，不见夜归人。",
}


Fk:loadTranslationTable{
  ["fengsui_heg__chenshou"] = "陈寿",
  ["#fengsui_heg__chenshou"] = "犁山者",
  ["designer:fengsui_heg__chenshou"] = "公冶长风",
  ["illustrator:fengsui_heg__chenshou"] = "官方",
  ["cv:fengsui_heg__chenshou"] = "暂无",
  ["fengsui_heg__dianmo"] = "点墨",
  [":fengsui_heg__dianmo"] = "你可以将一张红色/黑色装备牌当【无懈可击】/<a href=':rob__jink'>【掠闪】</a>使用；当你使用奇珍牌后，你可以与一名装备区牌数量小于你的角色交换装备区的所有牌。",
  ["#fengsui_heg__dianmo-use"] = "点墨：你可以将一张装备牌当【无懈可击】或【掠闪】使用",
  ["#fengsui_heg__dianmo-swap"] = "点墨：你可以与一名装备区牌数较少的角色交换装备区的所有牌",
  ["fengsui_heg__fuzai"] = "覆载",
  ["fengsui_heg__fuzaiRemake"] = "覆载·改",
  [":fengsui_heg__fuzai"] = "锁定技，若你未装备宝物，你视为装备<a href=':nine_tripod_cauldrons'>【九州鼎】</a>。当其他角色装备<a href=':nine_tripod_cauldrons'>【九州鼎】</a>后，你需弃置装备区所有牌并变更副将。",
  [":fengsui_heg__fuzaiRemake"] = "锁定技，若你未装备宝物，你视为装备<a href=':nine_tripod_cauldrons'>【九州鼎】</a>。当其他角色装备<a href=':nine_tripod_cauldrons'>【九州鼎】</a>后，你需选择一项：1.弃置装备区所有牌并变更副将；2.视为使用一张<a href=':part_ways'>【分道扬镳】</a>。",
  ["fengsui_heg__fuzai_discard"] = "弃置装备区所有牌并变更副将",
  ["fengsui_heg__fuzai_partways"] = "视为使用【分道扬镳】",
  ["$fengsui_heg__dianmo1"] = "秉笔直书，善恶自有后世评说。",
  ["$fengsui_heg__dianmo2"] = "一字落简，便存兴亡之实。",
  ["$fengsui_heg__dianmo3"] = "史家之墨，不为尊者讳。",
  ["$fengsui_heg__dianmo4"] = "旧闻互异，当参校而定其真。",
  ["$fengsui_heg__fuzai1"] = "九州之重，当载于信史之中。",
  ["$fengsui_heg__fuzai2"] = "国有兴替，典册不可随之湮没。",
  ["$fengsui_heg__fuzai3"] = "承前人之遗事，启后世之明鉴。",
  ["$fengsui_heg__fuzai4"] = "覆载万象，方成一家之言。",
  ["~fengsui_heg__chenshou"] = "著述未竟，唯愿后人续之……",
}


Fk:loadTranslationTable{
  ["fengsui_heg__sunyuan"] = "孙鸢",
  ["#fengsui_heg__sunyuan"] = "履尘者",
  ["designer:fengsui_heg__sunyuan"] = "公冶长风",
  ["illustrator:fengsui_heg__sunyuan"] = "官方",
  ["cv:fengsui_heg__sunyuan"] = "暂无",
  ["fengsui_heg__dongxin"] = "恫心",
  [":fengsui_heg__dongxin"] = "当你受到或造成伤害后，你可以视为对伤害来源或目标使用一张<a href=':reveal_intention'>【图穷匕见】</a>并与其各摸一张牌，然后你可重铸至多等同于此次伤害值张牌并使用其中的【杀】（不计入次数）。",
  ["#fengsui_heg__dongxin-discard"] = "恫心：你可以重铸至多等同于此次伤害值张牌，并依次使用其中的【杀】",
  ["#fengsui_heg__dongxin-use"] = "恫心：你可以使用弃牌堆中的此【杀】",
    ["$fengsui_heg__dongxin1"] = "三军胆裂非因剑，一念慑魂自威仪！",
  ["$fengsui_heg__dongxin2"] = "战鼓未擂心先乱，何不卸甲拜红妆？",
  ["$fengsui_heg__dongxin3"] = "心胆俱寒，便是千军也自溃。",
  ["$fengsui_heg__dongxin4"] = "恫心夺志，破阵只在一念之间。",
  ["~fengsui_heg__sunyuan"] = "此月曾照闺中……",
}


Fk:loadTranslationTable{
  ["fengsui_heg__liuhui"] = "刘徽",
  ["#fengsui_heg__liuhui"] = "精算者",
  ["designer:fengsui_heg__liuhui"] = "公冶长风",
  ["illustrator:fengsui_heg__liuhui"] = "官方",
  ["cv:fengsui_heg__liuhui"] = "暂无",
  ["fengsui_heg__jieshu"] = "解术",
  [":fengsui_heg__jieshu"] = "当你于回合内使用牌指定目标后，你可视为使用一张与原牌合法目标相同的普通锦囊牌，然后此技能失效直至你使用奇珍牌或一张与此牌合法目标相同的实体牌。",
  ["#fengsui_heg__jieshu"] = "解术：你可以使用一张与原牌合法目标相同的普通锦囊牌",
  ["@fengsui_heg__jieshu"] = "解术失效",
  ["@fengsui_heg__jieshu_name"] = "解术·",
      ["$fengsui_heg__jieshu1"] = "累乘除以成九数者，可以加减解之。",
    ["$fengsui_heg__jieshu2"] = "数有其理，见筹一可知沙数。",
  ["$fengsui_heg__jieshu3"] = "万法虽繁，皆可归于一算。",
  ["$fengsui_heg__jieshu4"] = "以术破术，方知变化无穷。",
  ["~fengsui_heg__liuhui"] = "算学如海，穷我一生，只得杯水。",
}


Fk:loadTranslationTable{
  ["fengsui_heg__wanghuifeng"] = "王惠风",
  ["#fengsui_heg__wanghuifeng"] = "戮时者",
  ["designer:fengsui_heg__wanghuifeng"] = "公冶长风",
  ["illustrator:fengsui_heg__wanghuifeng"] = "官方",
  ["cv:fengsui_heg__wanghuifeng"] = "暂无",
  ["fengsui_heg__dilie"] = "砥烈",
  [":fengsui_heg__dilie"] = "当你造成伤害后，你可以重铸任意张非基本牌；当你受到伤害后，若你的武器栏没有牌，你可以随机将弃牌堆中的一张奇珍牌或伤害来源装备区的一张牌置入你的对应装备栏，若此牌为武器牌，你可以对伤害来源造成1点伤害。",
  ["#fengsui_heg__dilie-recast"] = "砥烈：你可以重铸任意张非基本牌",
  ["#fengsui_heg__dilie-choice"] = "砥烈：选择随机置入对应装备栏的牌的来源",
  ["fengsui_heg__dilie_curio"] = "弃牌堆中的奇珍牌",
  ["fengsui_heg__dilie_source_equip"] = "伤害来源装备区的牌",
  ["#fengsui_heg__dilie-damage"] = "砥烈：是否对 %dest 造成1点伤害？",
  ["$fengsui_heg__dilie1"] = "烈节在心，岂因危迫而改！",
  ["$fengsui_heg__dilie2"] = "宁折此身，不坠家门清望。",
  ["$fengsui_heg__dilie3"] = "刀兵虽厉，难夺我守志之心。",
  ["$fengsui_heg__dilie4"] = "我皇太子妇，司徒公之女，胡羌小丑，敢欲干我乎？",
  ["~fengsui_heg__wanghuifeng"] = "宗族倾覆，妾亦不独生……",
}

Fk:appendKingdomMap("fengsui_neutral_old", { "wei", "shu", "wu", "qun", "jin" })
Fk:appendKingdomMap("fengsui_neutral", { "wei", "shu", "wu", "qun", "jin" })
require("packages.fengsui.pkg.fengsui_liwu.liwu_neutral_compat").install()

assert(#extension.generals == 10, "fengsui_liwu must register exactly 10 generals")
require "packages.fengsui.pkg.fengsui_liwu.option_translations"

return extension
