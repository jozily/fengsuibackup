local extension = Package:new("fengsui_qingluan")
extension.extensionName = "fengsui"
extension.game_modes_whitelist = { "new_heg_mode", "fengsui_heg__mode" }

-- 当前子包武将注册顺序
local hulie = General:new(extension, "fengsui_heg__hulie", "jin", 4)
hulie:addSkills { "fengsui_heg__kunshi", "fengsui_heg__fudao" }

local zuti = General:new(extension, "fengsui_heg__zuti", "jin", 4)
zuti:addSkills { "fengsui_heg__kangying", "fengsui_heg__jietu" }

local fengsui_heg__wangrong = General:new(extension, "fengsui_heg__wangrong", "jin", 3)
fengsui_heg__wangrong:addCompanions("fengsui_heg__shantao")
fengsui_heg__wangrong:addCompanions("fengsui_heg__hejiao")
fengsui_heg__wangrong:addSkill("fengsui_heg__fumiao")
fengsui_heg__wangrong:addSkill("fengsui_heg__ruwu")

local fengsui_heg__xiejiu = General:new(extension, "fengsui_heg__xiejiu", "jin", 3)
fengsui_heg__xiejiu.gender = General.Female
fengsui_heg__xiejiu:addSkill("fengsui_heg__yuchen")
fengsui_heg__xiejiu:addSkill("fengsui_heg__guitu")

local wangqian = General:new(extension, "fengsui_heg__wangqian", "jin", 3, 3, General.Female)
wangqian:addSkills { "fengsui_heg__yaxi", "fengsui_heg__xiarong" }

local lemin = General:new(extension, "fengsui_heg__lemin", "jin", 3, 3, General.Female)
lemin:addSkills { "fengsui_heg__juanyi", "fengsui_heg__lishi" }

local shanxia = General:new(extension, "fengsui_heg__shanxia", "jin", 4)
shanxia:addSkills { "fengsui_heg__kuohu", "fengsui_heg__qiongbu" }

local songyi = General:new(extension, "fengsui_heg__songyi", "jin", 3)
songyi:addSkills { "fengsui_heg__qinghuang", "fengsui_heg__pinliu" }

local jin_yueguang = General:new(extension, "fengsui_heg__jinsister", "jin", 3, 3, General.Female)
jin_yueguang:addSkills { "fengsui_heg__jiaosu", "fengsui_heg__yaoming", "fengsui_heg__chuguang" }

local biyu = General:new(extension, "fengsui_heg__biyu", "jin", 3, 3, General.Female)
biyu:addSkills { "fengsui_heg__qusheng", "fengsui_heg__jinshi" }

local xixuan = General:new(extension, "fengsui_heg__xixuan", "jin", 3, 3, General.Female)
xixuan:addSkills { "fengsui_heg__nizi", "fengsui_heg__buge" }

local wangxizhi = General:new(extension, "fengsui_heg__wangxizhi", "jin", 4)
wangxizhi:addSkills { "fengsui_heg__fuyang", "fengsui_heg__zhuiji", "fengsui_heg__tishi" }

local wenqiao = General:new(extension, "fengsui_heg__wenqiao", "jin", 4)
wenqiao:addSkills { "fengsui_heg__shangmu", "fengsui_heg__dunmeng" }

local hejiao = General:new(extension, "fengsui_heg__hejiao", "jin", 3)
hejiao:addSkills { "fengsui_heg__jiezhi", "fengsui_heg__qingsong" }

local simayou = General:new(extension, "fengsui_heg__simayou", "jin", 3)
simayou:addSkills { "fengsui_heg__zhenchao", "fengsui_heg__jude" }
simayou:addCompanions("fengsui_heg__jiabao")

local hanmi = General:new(extension, "fengsui_heg__hanmi", "jin", 4)
hanmi.mainMaxHpAdjustedValue = -1
hanmi:addCompanions("fengsui_heg__jiawu")
hanmi:addCompanions("fengsui_heg__hanshou")
hanmi:addSkills { "fengsui_heg__chengtiao", "fengsui_heg__juesi", "fengsui_heg__menyin" }

local jiami = General:new(extension, "fengsui_heg__jiami", "jin", 3)
-- 贾谧是韩谧的变更武将，必须能被 changeHero 正常加载；不作为隐藏武将注册。
jiami.hidden = true
jiami:addCompanions("fengsui_heg__panan")
jiami:addCompanions("fengsui_heg__lujii")
jiami:addSkills { "fengsui_heg__yanyu", "fengsui_heg__duanyuan" }

local zuosi = General:new(extension, "fengsui_heg__zuosizuofen", "jin", 3, 3, General.Bigender)
zuosi:addSkills { "fengsui_heg__yandu", "fengsui_heg__chongjing", "fengsui_heg__aishan" }

local zhugelian = General:new(extension, "fengsui_heg__zhugelian", "jin", 3, 3, General.Female)
zhugelian:addSkills { "fengsui_heg__chaohua", "fengsui_heg__qiju" }

wangqian:addCompanions("fengsui_heg__weijie")
lemin:addCompanions("heg__simaying")
biyu:addCompanions("heg__simaliang")
xixuan:addCompanions("fengsui_heg__wangxizhi")
wangxizhi:addCompanions("fengsui_heg__xixuan")
zhugelian:addCompanions("heg__simazhou")

assert(#extension.generals == 19, "fengsui_qingluan must register exactly 19 generals")

return extension
