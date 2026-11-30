local extension = Package:new("fengsui_guci")
extension.extensionName = "fengsui"
extension.game_modes_whitelist = { "new_heg_mode", "fengsui_heg__mode" }

-- 当前子包武将注册顺序
local renwan = General:new(extension, "fengsui_heg__renwan", "wei", 3, 3, General.Female)
renwan:addSkills { "fengsui_heg__lixi", "fengsui_heg__juansui" }

local xuelingyun = General:new(extension, "fengsui_heg__xuelingyun", "wei", 3, 3, General.Female)
xuelingyun:addSkills { "fengsui_heg__siqi", "fengsui_heg__qiaozhi" }

local guozhao = General:new(extension, "fengsui_heg__guozhao", "wei", 3, 3, General.Female)
guozhao:addCompanions("hs__caopi")
-- 尊位的「使用」与「打出/响应」已合并为单个 viewas 一体按钮，
-- 不再挂载 fengsui_heg__zunwei_vs（响应时会出现两个「尊位」按钮）。
guozhao:addSkills { "fengsui_heg__zunwei", "fengsui_heg__jiaoyu" }

local fengsui_heg__zhongyu = General:new(extension, "fengsui_heg__zhongyu", "wei", 3)
fengsui_heg__zhongyu:addSkills { "fengsui_heg__tijian", "fengsui_heg__huanghan" }

local yanrou = General:new(extension, "fengsui_heg__yanrou", "wei", 4)
yanrou:addCompanions("hs__caocao")
yanrou:addSkills { "fengsui_heg__choutao", "fengsui_heg__yongfan" }

local lixian = General:new(extension, "fengsui_heg__lixian", "shu", 3, 3, General.Female)
lixian:addCompanions("fengsui_heg__mamiao")
lixian:addSkills { "fengsui_heg__xunyun", "fengsui_heg__zhengchi" }

local fengsui_heg__limi = General:new(extension, "fengsui_heg__limi", "shu", 3)
fengsui_heg__limi:addCompanions("fengsui_heg__qiaozhou")  -- 取消李密与陈寿的珠联璧合，仅保留与谯周
fengsui_heg__limi:addSkill("fengsui_heg__ciying")
fengsui_heg__limi:addSkill("fengsui_heg__chendu")

local fengsui_heg__xujing = General:new(extension, "fengsui_heg__xujing", "shu", 3)
fengsui_heg__xujing:addCompanions("ld__fazheng")
fengsui_heg__xujing:addSkill("fengsui_heg__yuanyi")
fengsui_heg__xujing:addSkill("fengsui_heg__caixia")

local zhugezhan = General:new(extension, "fengsui_heg__zhugezhan", "shu", 4)
zhugezhan.mainMaxHpAdjustedValue = -1
zhugezhan:addCompanions("hs__zhugeliang")
zhugezhan:addSkills { "fengsui_heg__dishang", "fengsui_heg__fuyin" }

local mamiao = General:new(extension, "fengsui_heg__mamiao", "shu", 4)
mamiao:addCompanions("fengsui_heg__lixian")
mamiao:addSkill("fengsui_heg__zhangguan")

local zhanghuai = General:new(extension, "fengsui_heg__zhanghuai", "wu", 3)
zhanghuai.gender = General.Female
zhanghuai:addCompanions("ld__lukang")
zhanghuai:addSkills { "fengsui_heg__laoyan", "fengsui_heg__jueyan" }

-- 吴国武将之后

local xushi = General:new(extension, "fengsui_heg__xushi", "wu", 3, 3, General.Female)
xushi:addSkill("fengsui_heg__fuzhu")
xushi:addSkill("fengsui_heg__chenmeng")

local zhupeilan = General:new(extension, "fengsui_heg__zhupeilan", "wu", 3, 3, General.Female)
zhupeilan:addSkills { "fengsui_heg__tiaomu", "fengsui_heg__kuili" }

local xielingyu = General:new(extension, "fengsui_heg__xielingyu", "wu", 3, 3, General.Female)
xielingyu:addSkills { "fengsui_heg__xinyou", "fengsui_heg__yuandi" }

local heqi = General:new(extension, "fengsui_heg__heqi", "wu", 4)
heqi.deputyMaxHpAdjustedValue = -1
heqi:addSkills { "fengsui_heg__junwei", "fengsui_heg__chenji", "fengsui_heg__zhouwang" }

local fengsui_heg__fuhuanghou = General:new(extension, "fengsui_heg__fuhuanghou", "qun", 3)
fengsui_heg__fuhuanghou.gender = General.Female
fengsui_heg__fuhuanghou:addSkill("fengsui_heg__qujian")
fengsui_heg__fuhuanghou:addSkill("fengsui_heg__weiluan")

local gongsunxiu = General:new(extension, "fengsui_heg__gongsunxiu", "qun", 4)
gongsunxiu:addCompanions("ld__gongsunyuan")
-- 蹑江暂不挂载：gongsunxiu:addSkills { "fengsui_heg__kuizhen", "fengsui_heg__niejiang" }
gongsunxiu:addSkills { "fengsui_heg__kuizhen" }

local liufuren = General:new(extension, "fengsui_heg__liufuren", "qun", 3, 3, General.Female)
liufuren:addSkills { "fengsui_heg__dulu", "fengsui_heg__shigong" }

local tianchou = General:new(extension, "fengsui_heg__tianchou", "qun", 4)
tianchou:addSkills { "fengsui_heg__shoujie" }

local yuantan = General:new(extension, "fengsui_heg__yuantan", "qun", 4)
yuantan:addCompanions("hs__yuanshao")
yuantan:addSkills { "fengsui_heg__qiaosi", "fengsui_heg__baizu" }

local zhouchu = General:new(extension, "fengsui_heg__zhouchu", "jin", 4)
zhouchu.subkingdom = "wu"
zhouchu:addSkills { "fengsui_heg__tuanfeng", "fengsui_heg__xuanhe" }

local shantao = General:new(extension, "fengsui_heg__shantao", "jin", 3)
shantao.subkingdom = "wei"
shantao:addSkills { "fengsui_heg__linzhe", "fengsui_heg__yamai" }

local zhanghua = General:new(extension, "fengsui_heg__zhanghua", "jin", 4)
zhanghua.mainMaxHpAdjustedValue = -1
zhanghua.subkingdom = "wei"
zhanghua:addCompanions("heg__yanghu")
zhanghua:addCompanions("ty_heg__yanghu")
zhanghua:addSkills { "fengsui_heg__cangjuan", "fengsui_heg__jianhe", "fengsui_heg__yinbing" }

local xuwen = General:new(extension, "fengsui_heg__xuwen", "jin", 3, 3, General.Female)
xuwen:addCompanions("heg__wangjun")
xuwen:addSkills { "fengsui_heg__fuhui", "fengsui_heg__mohua" }

local yangyan = General:new(extension, "fengsui_heg__yangyan", "jin", 3, 3, General.Female)
yangyan:addCompanions("fengsui_heg__yangzhi")
yangyan:addSkills { "fengsui_heg__xuanbei", "fengsui_heg__jiyuan" }

local yangzhi = General:new(extension, "fengsui_heg__yangzhi", "jin", 3, 3, General.Female)
yangzhi:addCompanions("fengsui_heg__yangyan")
yangzhi:addCompanions("fengsui_heg__yangjun")
yangzhi:addCompanions("heg__yangjun")
yangzhi:addSkills { "fengsui_heg__yisang", "fengsui_heg__jiubo" }

local xunguan = General:new(extension, "fengsui_heg__xunguan", "jin", 4, 4, General.Female)
xunguan:addSkills { "fengsui_heg__cimang", "fengsui_heg__quchi" }

local peixiu = General:new(extension, "fengsui_heg__peixiu", "jin", 3)
peixiu.subkingdom = "qun"
peixiu:addSkills { "fengsui_heg__juezhi", "fengsui_heg__yunie" }

local zhugejing = General:new(extension, "fengsui_heg__zhugejing", "jin", 4)
zhugejing.subkingdom = "qun"
zhugejing:addSkills { "fengsui_heg__heyi", "fengsui_heg__pijian", "fengsui_heg__zeyu" }

local qiaozhou = General:new(extension, "fengsui_heg__qiaozhou", "jin", 3)
qiaozhou.subkingdom = "shu"
qiaozhou:addCompanions("fengsui_heg__limi")  -- 取消谯周与陈寿的珠联璧合，仅保留与李密
qiaozhou:addSkills { "fengsui_heg__baoguo", "fengsui_heg__yuandao", "fengsui_heg__yunxing" }

local lujii = General:new(extension, "fengsui_heg__lujii", "jin", 3)
lujii.subkingdom = "wu"
lujii:addCompanions("ld__lukang")
lujii:addSkills { "fengsui_heg__lingzhi", "fengsui_heg__ruluo" }

local huoyi = General:new(extension, "fengsui_heg__huoyi", "jin", 4)
huoyi.subkingdom = "shu"
huoyi:addSkills { "fengsui_heg__liefa" }

local yangjun = General:new(extension, "fengsui_heg__yangjun", "wild", 4)
yangjun:addCompanions("fengsui_heg__yangzhi", "fengsui_heg__yangyan")
yangjun:addSkills { "fengsui_heg__guishang", "fengsui_heg__aobi" }

liufuren:addCompanions("hs__yuanshao")

assert(#extension.generals == 33, "fengsui_guci must register exactly 33 generals")

return extension
