--Eternal Morpher custom card pack: shared constants and helpers
--Loaded by every card script of the pack with Duel.LoadScript("eternal_morpher_utility.lua")
EMU=EMU or {}

--archetypes (custom setcodes)
SET_ETERNAL            = 0xe50
SET_ETERNAL_MORPHER    = 0x1e50
SET_ARCHONTES          = 0xe51
SET_PYRO_ARCHONTES     = 0x1e51
SET_DIVINE_EM          = 0xe52
SET_DRACONIAN          = 0xe53
SET_RIFT               = 0xe54
SET_VANISHED_REALM     = 0xe55
SET_TWILIGHT_KNIGHT    = 0xe56
SET_MATRIX_SOLDIER     = 0xe57
SET_FORSAKEN           = 0xe58
SET_EXE                = 0xe59
SET_SOULBURNER         = 0xe5a
SET_DARK_TUNER_EM      = 0x600
SET_DARK_SYNCHRO_EM    = 0x601
COUNTER_GLITCH         = 0xe5b

--"Void Summon" (Rift mechanic) is a Special Summon with this summon type
EMU.SUMMON_VOID        = SUMMON_TYPE_SPECIAL+0x5e
EMU.FLAG_VOID          = 270407000

function EMU.IsVoidSummoned(c)
	return c:IsSummonType(EMU.SUMMON_VOID)
end

--Pendulum Zone placement ------------------------------------------------------
--Move c to its controller's Pendulum Zone (face-down for "Set it in your Pendulum Zone")
function EMU.PlaceInPZone(c,tp,facedown)
	if not Duel.CheckPendulumZones(tp) then return false end
	local pos=facedown and POS_FACEDOWN or POS_FACEUP
	if Duel.MoveToField(c,tp,tp,LOCATION_PZONE,pos,true) then
		if facedown then
			--cannot be flipped/activated until your next turn
			c:RegisterFlagEffect(EMU.FLAG_VOID+1,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN,0,1)
		end
		return true
	end
	return false
end
--kinds of trigger for "...: You can place this card in your Pendulum Zone"
EMU.PZ_DESTROYED=1      --If this card (in the Monster Zone) is destroyed
EMU.PZ_DESTROYED_ANY=2  --If this card is destroyed (anywhere)
EMU.PZ_DESTROYED_OPP=3  --destroyed by an opponent's card effect
EMU.PZ_DESTROYED_BTL=4  --destroyed by battle
EMU.PZ_LEAVE=5          --If this card leaves the field
EMU.PZ_LEAVE_OPP=6      --leaves the field by opponent's card effect
EMU.PZ_DESTROYED_RITUAL=7 --If this Ritual Summoned card is destroyed
function EMU.AddPZoneTrigger(c,id,strid,kind,facedown,oath)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,strid))
	e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	if kind==EMU.PZ_LEAVE or kind==EMU.PZ_LEAVE_OPP then
		e:SetCode(EVENT_LEAVE_FIELD)
	else
		e:SetCode(EVENT_DESTROYED)
	end
	e:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
		local c=e:GetHandler()
		if kind==EMU.PZ_DESTROYED_ANY then return true end
		if not (c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)) then return false end
		if kind==EMU.PZ_DESTROYED_OPP or kind==EMU.PZ_LEAVE_OPP then
			return rp==1-tp and r&REASON_EFFECT~=0 and c:IsPreviousControler(tp)
		elseif kind==EMU.PZ_DESTROYED_BTL then
			return r&REASON_BATTLE~=0
		elseif kind==EMU.PZ_DESTROYED_RITUAL then
			return c:IsSummonType(SUMMON_TYPE_RITUAL)
		end
		return true
	end)
	if oath then e:SetCountLimit(1,{id,oath}) end
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		local c=e:GetHandler()
		if chk==0 then return Duel.CheckPendulumZones(tp) and not c:IsForbidden() end
		if c:IsLocation(LOCATION_GRAVE) then Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0) end
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) and not c:IsForbidden() then EMU.PlaceInPZone(c,tp,facedown) end
	end)
	c:RegisterEffect(e)
	return e
end
--"If this card would be destroyed, you can place it in your Pendulum Zone instead"
function EMU.AddPZoneDestroyReplace(c,id,strid,battle_or_effect_only,count)
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e:SetCode(EFFECT_DESTROY_REPLACE)
	e:SetRange(LOCATION_MZONE)
	if count then e:SetCountLimit(count) end
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
		local c=e:GetHandler()
		if chk==0 then return not c:IsReason(REASON_REPLACE) and Duel.CheckPendulumZones(tp) and not c:IsForbidden()
			and (not battle_or_effect_only or c:IsReason(REASON_BATTLE|REASON_EFFECT)) end
		return Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,strid))
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
		EMU.PlaceInPZone(e:GetHandler(),tp,false)
	end)
	c:RegisterEffect(e)
	return e
end

--"Trap Pendulum": a Pendulum card Set face-down in the Pendulum Zone can be flipped face-up
--(like activating a Set Trap) starting from your next turn.
function EMU.AddTrapPendulum(c,id,strid)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,strid))
	e:SetType(EFFECT_TYPE_QUICK_O)
	e:SetCode(EVENT_FREE_CHAIN)
	e:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e:SetRange(LOCATION_PZONE)
	e:SetCondition(function(e) local c=e:GetHandler() return c:IsFacedown() and c:GetFlagEffect(EMU.FLAG_VOID+1)==0 end)
	e:SetOperation(function(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) and c:IsFacedown() then Duel.ChangePosition(c,POS_FACEUP) end end)
	c:RegisterEffect(e)
	return e
end

--Void Summon procedure --------------------------------------------------------
--matfilter(c,tp,sc) : candidate material filter, loc1/loc2 : locations (self / opponent)
--goal(sg,tp,sc) : true if sg is a valid full set; min/max : material count
--extracon(tp,sc) : extra summoning condition
--matdest : what happens to the materials (default: sent to the GY)
function EMU.AddVoidProcedure(c,id,matfilter,loc1,loc2,min,max,goal,extracon)
	c:EnableReviveLimit()
	local function getmats(tp,sc)
		return Duel.GetMatchingGroup(function(mc) return mc~=sc and matfilter(mc,tp,sc) end,tp,loc1,loc2,nil)
	end
	local function rescon(sc)
		return function(sg,e,tp,mg)
			local ok=(not goal or goal(sg,tp,sc))
			local zone_ok=Duel.GetLocationCountFromEx(tp,tp,sg:Filter(Card.IsLocation,nil,LOCATION_MZONE):Filter(Card.IsControler,nil,tp),sc)>0
			return ok and zone_ok,not zone_ok and false
		end
	end
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,15))
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(EFFECT_SPSUMMON_PROC)
	e:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e:SetRange(LOCATION_EXTRA)
	e:SetValue(EMU.SUMMON_VOID)
	e:SetCondition(function(e,c)
		if c==nil then return true end
		local tp=c:GetControler()
		if extracon and not extracon(tp,c) then return false end
		local mg=getmats(tp,c)
		return #mg>=min and aux.SelectUnselectGroup(mg,e,tp,min,max,rescon(c),0)
	end)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
		local mg=getmats(tp,c)
		local sg=aux.SelectUnselectGroup(mg,e,tp,min,max,rescon(c),1,tp,HINTMSG_TOGRAVE,nil,nil,true)
		if #sg>0 then sg:KeepAlive() e:SetLabelObject(sg) return true end
		return false
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
		local sg=e:GetLabelObject()
		if not sg then return end
		c:SetMaterial(sg)
		Duel.SendtoGrave(sg,REASON_MATERIAL+REASON_RULE)
		sg:DeleteGroup()
	end)
	c:RegisterEffect(e)
	return e
end

--Divine-Beast "Eternal Morpher Form" Normal Summon: Tribute 3 monsters from either side of the field
function EMU.AddGodSummon(c,id,strid)
	--standard 3-Tribute requirement, but monsters on either field can be Tributed
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,strid))
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(function(e,c,minc,zone,relzone,exeff)
		if c==nil then return true end
		if minc>3 then return false end
		local tp=c:GetControler()
		local mg=Duel.GetMatchingGroup(Card.IsReleasable,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		return Duel.CheckTribute(c,3,3,mg,tp,zone)
	end)
	e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c,minc,zone,relzone,exeff)
		local mg=Duel.GetMatchingGroup(Card.IsReleasable,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		local sg=Duel.SelectTribute(tp,c,3,3,mg,tp,zone,true)
		if sg and #sg>0 then sg:KeepAlive() e:SetLabelObject(sg) return true end
		return false
	end)
	e1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
		local sg=e:GetLabelObject()
		c:SetMaterial(sg)
		if sg:IsExists(Card.IsControler,1,nil,1-tp) then
			c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD&~RESET_TOFIELD,0,1)
		end
		Duel.Release(sg,REASON_SUMMON|REASON_MATERIAL)
		sg:DeleteGroup()
	end)
	e1:SetValue(SUMMON_TYPE_TRIBUTE)
	c:RegisterEffect(e1)
	--If you used your opponent's monster(s) for this Summon, banish this card during the End Phase
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,strid+1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(function(e) return e:GetHandler():GetFlagEffect(id)>0 end)
	e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0) end)
	e2:SetOperation(function(e) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.Remove(c,POS_FACEUP,REASON_EFFECT) end end)
	c:RegisterEffect(e2)
	--Unaffected by other cards' effects
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetValue(function(e,te) return te:GetOwner()~=e:GetOwner() end)
	c:RegisterEffect(e3)
end
--Pendulum Effect shared by the 3 "Eternal Morpher Form" gods:
--You can only Pendulum Summon Divine-Beast monsters; you can also Pendulum Summon Divine-Beast monsters from your GY.
function EMU.AddGodPendulum(c,id,strid)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_PZONE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(function(e,c,sump,sumtype) return not c:IsRace(RACE_DIVINE) and (sumtype&SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM end)
	c:RegisterEffect(e1)
	EMU.AddGYPendulum(c,id,strid,function(tc) return tc:IsRace(RACE_DIVINE) end,LOCATION_PZONE)
end
--Pendulum Summon that can also Summon monsters from the GY matching gyf.
--range: location of the card granting it; destroy_ep: destroy the monsters Summoned from the GY during the End Phase
function EMU.AddGYPendulum(c,id,strid,gyf,range,destroy_ep)
	local function scales(tp)
		local l=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
		local r=Duel.GetFieldCard(tp,LOCATION_PZONE,1)
		if not l or not r then return nil end
		local a,b=l:GetLeftScale(),r:GetRightScale()
		if a>b then a,b=b,a end
		return a,b
	end
	local function candidates(e,tp,a,b)
		local g=Duel.GetMatchingGroup(Pendulum.Filter,tp,LOCATION_HAND|LOCATION_EXTRA,0,nil,e,tp,a,b)
		local gy=Duel.GetMatchingGroup(function(tc)
			local lv=tc.pendulum_level or tc:GetLevel()
			return gyf(tc) and lv>a and lv<b and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_PENDULUM,tp,false,false) and not tc:IsForbidden()
		end,tp,LOCATION_GRAVE,0,nil)
		return g,gy
	end
	local function rescon(ft1,ft2,ft)
		return function(sg,e,tp,mg)
			local ex=sg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)
			local mm=#sg-ex
			return ex<=ft2 and mm<=ft1 and #sg<=ft,ex>ft2 or mm>ft1 or #sg>ft
		end
	end
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,strid))
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(EFFECT_SPSUMMON_PROC_G)
	e:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_DISABLE)
	e:SetRange(range)
	e:SetValue(SUMMON_TYPE_PENDULUM)
	e:SetCondition(function(e,c,inchain,re,rp)
		if c==nil then return true end
		local tp=c:GetControler()
		if inchain or Duel.GetFlagEffect(tp,10000000)>0 then return false end
		local a,b=scales(tp)
		if not a then return false end
		local g,gy=candidates(e,tp,a,b)
		if #gy==0 then return false end
		local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)
		return ft1>0 or (ft2>0 and #g:Filter(Card.IsLocation,nil,LOCATION_EXTRA)>0)
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c,sg,inchain)
		local a,b=scales(tp)
		local g,gy=candidates(e,tp,a,b)
		g:Merge(gy)
		local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)
		local ft=Duel.GetUsableMZoneCount(tp)
		if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft1=math.min(ft1,1) ft2=math.min(ft2,1) ft=1 end
		local sel=aux.SelectUnselectGroup(g,e,tp,1,ft,rescon(ft1,ft2,ft),1,tp,HINTMSG_SPSUMMON,nil,nil,true)
		if not sel or #sel==0 then return end
		sg:Merge(sel)
		Duel.RegisterFlagEffect(tp,10000000,RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,1)
		Duel.Hint(HINT_CARD,0,id)
		if destroy_ep then
			local dg=sel:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
			if #dg>0 then
				dg:KeepAlive()
				local turn=Duel.GetTurnCount()
				local de=Effect.CreateEffect(e:GetHandler())
				de:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				de:SetCode(EVENT_PHASE+PHASE_END)
				de:SetCountLimit(1)
				de:SetOperation(function(de)
					local kg=dg:Filter(function(tc) return tc:IsLocation(LOCATION_MZONE) and tc:GetTurnID()==turn and tc:IsSummonType(SUMMON_TYPE_PENDULUM) end,nil)
					if #kg>0 then Duel.Hint(HINT_CARD,0,id) Duel.Destroy(kg,REASON_EFFECT) end
					dg:DeleteGroup()
				end)
				de:SetReset(RESET_PHASE+PHASE_END)
				Duel.RegisterEffect(de,tp)
			end
		end
	end)
	c:RegisterEffect(e)
	return e
end
--generic small helpers ----------------------------------------------------------
--"You can only use each effect of X once per turn" style count limit helper
function EMU.Opt(e,id,n) e:SetCountLimit(1,{id,n}) end
--negate the effects of a face-up card until end of turn (with Trap Monster handling)
function EMU.NegateCard(tc,c,reset)
	reset=reset or RESETS_STANDARD_PHASE_END
	tc:NegateEffects(c,reset)
end
--true if a card/effect being activated would affect (target or operate on) a monster you control
function EMU.AffectsYourMonster(re,tp,ev)
	if re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		if g and g:IsExists(function(c) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end,1,nil) then return true end
	end
	for _,cat in ipairs({CATEGORY_DESTROY,CATEGORY_REMOVE,CATEGORY_TOHAND,CATEGORY_TODECK,CATEGORY_TOGRAVE,CATEGORY_CONTROL,CATEGORY_DISABLE,CATEGORY_POSITION,CATEGORY_ATKCHANGE,CATEGORY_DEFCHANGE,CATEGORY_RELEASE,CATEGORY_TOEXTRA}) do
		local ex,tg,ct,p,loc=Duel.GetOperationInfo(ev,cat)
		if ex then
			if tg and tg:IsExists(function(c) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end,1,nil) then return true end
			if not tg and loc and (loc&LOCATION_MZONE)~=0 and (p==tp or p==PLAYER_ALL) then return true end
			if not tg and loc and (loc&LOCATION_ONFIELD)~=0 and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0 and (p==PLAYER_ALL or p==tp or p==nil) then return true end
		end
	end
	return false
end
--true if a chain link would destroy a card
function EMU.WouldDestroy(ev)
	local ex=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex
end
--Extra Deck "immediately after this effect resolves" summons
function EMU.SynchroTargets(tp,f,must,mg)
	return Duel.GetMatchingGroup(function(sc) return (not f or f(sc)) and sc:IsSynchroSummonable(must,mg) end,tp,LOCATION_EXTRA,0,nil)
end
function EMU.XyzTargets(tp,f,must,mg)
	return Duel.GetMatchingGroup(function(sc) return (not f or f(sc)) and sc:IsXyzSummonable(must,mg) end,tp,LOCATION_EXTRA,0,nil)
end
function EMU.LinkTargets(tp,f,must,mg)
	return Duel.GetMatchingGroup(function(sc) return (not f or f(sc)) and sc:IsLinkSummonable(must,mg) end,tp,LOCATION_EXTRA,0,nil)
end
--Let tp perform one of Fusion/Synchro/Xyz/Link (flags: "F","S","X","L") using materials including "must" (card or group)
--mg : restrict the materials to this group (nil = normal materials); returns true if a summon was performed
function EMU.ExtraSummonChoice(e,tp,flags,f,must,mg)
	local mustgrp=nil
	if must then
		mustgrp=Group.CreateGroup()
		mustgrp:Merge(must)
	end
	local mustc=mustgrp and #mustgrp==1 and mustgrp:GetFirst() or nil
	local fusbase=mg or Duel.GetFusionMaterial(tp)
	local fg,sg,xg,lg=Group.CreateGroup(),Group.CreateGroup(),Group.CreateGroup(),Group.CreateGroup()
	if flags:find("F") then
		fg=Duel.GetMatchingGroup(function(sc)
			return sc:IsType(TYPE_FUSION) and (not f or f(sc)) and sc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
				and Duel.GetLocationCountFromEx(tp,tp,nil,sc)>0 and sc:CheckFusionMaterial(fusbase,mustc,tp)
		end,tp,LOCATION_EXTRA,0,nil)
	end
	if flags:find("S") then sg=EMU.SynchroTargets(tp,f,mustgrp,mg) end
	if flags:find("X") then xg=EMU.XyzTargets(tp,f,mustgrp,mg) end
	if flags:find("L") then lg=EMU.LinkTargets(tp,f,mustgrp,mg) end
	local all=fg+sg+xg+lg
	if #all==0 then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sc=all:Select(tp,1,1,nil):GetFirst()
	local kinds={}
	if fg:IsContains(sc) then table.insert(kinds,"F") end
	if sg:IsContains(sc) then table.insert(kinds,"S") end
	if xg:IsContains(sc) then table.insert(kinds,"X") end
	if lg:IsContains(sc) then table.insert(kinds,"L") end
	local k=kinds[1]
	if #kinds>1 then
		local strs={F=1170,S=1172,X=1173,L=1174}
		local descs={}
		for _,v in ipairs(kinds) do table.insert(descs,strs[v]) end
		k=kinds[Duel.SelectOption(tp,table.unpack(descs))+1]
	end
	if k=="F" then
		local mat=Duel.SelectFusionMaterial(tp,sc,fusbase,mustc,tp)
		if not mat or #mat==0 then return false end
		sc:SetMaterial(mat)
		Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
		Duel.BreakEffect()
		Duel.SpecialSummon(sc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	elseif k=="S" then
		Duel.SynchroSummon(tp,sc,mustgrp,mg)
	elseif k=="X" then
		Duel.XyzSummon(tp,sc,mustgrp,mg)
	else
		Duel.LinkSummon(tp,sc,mustgrp,mg)
	end
	return true
end
--Custom Synchro procedure for hybrid Extra Deck monsters whose engine Level is 0
--(e.g. Link/Synchro or Synchro/Xyz monsters): Tuner + non-Tuners whose total Level equals lv.
function EMU.AddFixedSynchroProcedure(c,id,lv,tunerf,ntf,minnt,maxnt,strid)
	minnt=minnt or 1 maxnt=maxnt or 99
	local function matfilter(mc,sc,tp)
		return mc:IsFaceup() and mc:IsCanBeSynchroMaterial(sc) and mc:GetLevel()>0
	end
	local function goal(sg,e,tp,mg)
		local sc=e:GetHandler()
		local t=sg:Filter(function(mc) return mc:IsType(TYPE_TUNER) and (not tunerf or tunerf(mc,sc,tp)) end,nil)
		if #t<1 then return false end
		for tc in t:Iter() do
			local rest=sg:Clone() rest:RemoveCard(tc)
			if #rest>=minnt and #rest<=maxnt and not rest:IsExists(function(mc) return mc:IsType(TYPE_TUNER) or (ntf and not ntf(mc,sc,tp)) end,1,nil)
				and (not lv or sg:GetSum(Card.GetSynchroLevel,sc)==lv) and Duel.GetLocationCountFromEx(tp,tp,sg,sc)>0 then return true end
		end
		return false
	end
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,strid or 14))
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(EFFECT_SPSUMMON_PROC)
	e:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e:SetRange(LOCATION_EXTRA)
	e:SetValue(SUMMON_TYPE_SYNCHRO)
	e:SetCondition(function(e,c)
		if c==nil then return true end
		local tp=c:GetControler()
		local mg=Duel.GetMatchingGroup(matfilter,tp,LOCATION_MZONE,0,nil,c,tp)
		return aux.SelectUnselectGroup(mg,e,tp,minnt+1,maxnt+1,goal,0)
	end)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
		local mg=Duel.GetMatchingGroup(matfilter,tp,LOCATION_MZONE,0,nil,c,tp)
		local sg=aux.SelectUnselectGroup(mg,e,tp,minnt+1,maxnt+1,goal,1,tp,HINTMSG_SMATERIAL,nil,nil,true)
		if #sg>0 then sg:KeepAlive() e:SetLabelObject(sg) return true end
		return false
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
		local sg=e:GetLabelObject()
		c:SetMaterial(sg)
		Duel.SendtoGrave(sg,REASON_MATERIAL+REASON_SYNCHRO)
		sg:DeleteGroup()
	end)
	c:RegisterEffect(e)
	return e
end
--Ritual Summon from the hand by Tributing 1 monster that matches matfilter(mc,rc) (no Ritual Spell needed)
function EMU.AddSelfRitualProc(c,id,strid,matfilter)
	c:EnableReviveLimit()
	local function mats(c,tp)
		return Duel.GetReleaseGroup(tp):Filter(function(mc) return mc~=c and matfilter(mc,c) and Duel.GetMZoneCount(tp,mc)>0 end,nil)
	end
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,strid))
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(EFFECT_SPSUMMON_PROC)
	e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e:SetRange(LOCATION_HAND)
	e:SetValue(SUMMON_TYPE_RITUAL)
	e:SetCondition(function(e,c)
		if c==nil then return true end
		return #mats(c,c:GetControler())>0
	end)
	e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
		local g=mats(c,tp)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
		local sg=g:Select(tp,1,1,true)
		if sg and #sg>0 then sg:KeepAlive() e:SetLabelObject(sg) return true end
		return false
	end)
	e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
		local sg=e:GetLabelObject()
		c:SetMaterial(sg)
		Duel.Release(sg,REASON_RITUAL+REASON_MATERIAL)
		sg:DeleteGroup()
	end)
	c:RegisterEffect(e)
	return e
end
--Make "attacker" inflict piercing damage to the controller of "defender" for this battle
function EMU.GrantPierceAgainst(attacker)
	local e=Effect.CreateEffect(attacker)
	e:SetType(EFFECT_TYPE_SINGLE)
	e:SetCode(EFFECT_PIERCE)
	e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
	attacker:RegisterEffect(e)
end
--Same as Pendulum.GrantAdditionalPendulumSummon, but the granted effect itself carries no Phase reset
--(only the GRANT does), so resetting both at the End Phase cannot remove the same effect twice.
function EMU.GrantAdditionalPendulumSummon(handler,filter,player,loc,hint_desc,eff_desc,owner_id)
	if not Pendulum.PlayerCanGainAdditionalPendulumSummon(player,owner_id) then return end
	aux.RegisterClientHint(handler,0,player,1,0,hint_desc,RESET_PHASE|PHASE_END,1)
	Duel.RegisterFlagEffect(player,owner_id,RESET_PHASE|PHASE_END,0,1)
	local ex=Pendulum.CreateAdditionalPendulumSummonEffect(handler,filter,loc,eff_desc,owner_id,RESET_PHASE|PHASE_END,1)
	ex:SetReset(0)
	local e1=Effect.CreateEffect(handler)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e1:SetTargetRange(LOCATION_SZONE,0)
	e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_PZONE) end)
	e1:SetLabelObject(ex)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,player)
end
--true if a chain link targets or would affect a monster on the field (either side)
function EMU.AffectsAnyMonster(re,ev)
	if re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		if g and g:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then return true end
	end
	for _,cat in ipairs({CATEGORY_DESTROY,CATEGORY_REMOVE,CATEGORY_TOHAND,CATEGORY_TODECK,CATEGORY_TOGRAVE,CATEGORY_CONTROL,CATEGORY_DISABLE,CATEGORY_POSITION,CATEGORY_ATKCHANGE,CATEGORY_DEFCHANGE,CATEGORY_RELEASE}) do
		local ex,tg,ct,p,loc=Duel.GetOperationInfo(ev,cat)
		if ex then
			if tg and tg:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) then return true end
			if not tg and loc and (loc&LOCATION_MZONE)~=0 then return true end
		end
	end
	return false
end
--"Pendulum Monsters destroyed (in your control) can be sent to the GY instead of the Extra Deck"
function EMU.AddPendulumGYChoice(c,id,strid,range)
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e:SetCode(EVENT_DESTROYED)
	e:SetRange(range)
	e:SetCondition(function(e,tp,eg) return eg:IsExists(EMU.PendInExtraFilter,1,nil,tp) end)
	e:SetOperation(function(e,tp,eg)
		local g=eg:Filter(EMU.PendInExtraFilter,nil,tp)
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,strid)) then
			Duel.Hint(HINT_CARD,0,id)
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local sg=g:Select(tp,1,#g,nil)
			Duel.SendtoGrave(sg,REASON_EFFECT)
		end
	end)
	c:RegisterEffect(e)
	return e
end
function EMU.PendInExtraFilter(c,tp)
	return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsAbleToGrave()
end
--Resolve the activation effect of card tc right now ("immediately resolve that card's effect").
--Conditions and costs are ignored, like when an effect is copied. Returns true if something was resolved.
EMU.ApplyDepth=EMU.ApplyDepth or 0
EMU.CheckDepth=EMU.CheckDepth or 0
function EMU.CanApply(tc)
	if not tc or EMU.CheckDepth>=2 or EMU.ApplyDepth>=4 then return false end
	EMU.CheckDepth=EMU.CheckDepth+1
	local ok,res=pcall(function() return tc:CheckActivateEffect(true,true,false)~=nil end)
	EMU.CheckDepth=EMU.CheckDepth-1
	return ok and res
end
function EMU.ApplyActivateEffect(e,tp,tc)
	if EMU.ApplyDepth>=4 or not tc then return false end
	EMU.CheckDepth=EMU.CheckDepth+1
	local te=tc:CheckActivateEffect(true,true,false)
	EMU.CheckDepth=EMU.CheckDepth-1
	if not te then return false end
	EMU.ApplyDepth=EMU.ApplyDepth+1
	Duel.Hint(HINT_CARD,0,tc:GetOriginalCode())
	local tg=te:GetTarget()
	local op=te:GetOperation()
	local ok=true
	if tg then
		ok=tg(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE,0)~=false
		if ok then tg(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE,1) end
	end
	if ok and op then
		tc:CreateEffectRelation(te)
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
		if g then for etc in g:Iter() do etc:CreateEffectRelation(te) end end
		op(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE)
		tc:ReleaseEffectRelation(te)
		if g then for etc in g:Iter() do etc:ReleaseEffectRelation(te) end end
	end
	EMU.ApplyDepth=EMU.ApplyDepth-1
	return ok
end
--Soulburner chain bookkeeping (consecutive Soulburner resolutions and the cards activated in the chain)
EMU.SB={streak=0,activated={},after=false}
function EMU.RegisterSoulburnerTracker()
	if EMU.SB.registered then return end
	EMU.SB.registered=true
	local ge1=Effect.GlobalEffect()
	ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge1:SetCode(EVENT_CHAINING)
	ge1:SetOperation(function(e,tp,eg,ep,ev,re)
		local rc=re:GetHandler()
		if rc:IsSetCard(SET_SOULBURNER) then table.insert(EMU.SB.activated,rc) end
	end)
	Duel.RegisterEffect(ge1,0)
	local ge2=Effect.GlobalEffect()
	ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge2:SetCode(EVENT_CHAIN_SOLVED)
	ge2:SetOperation(function(e,tp,eg,ep,ev,re)
		if re:GetHandler():IsSetCard(SET_SOULBURNER) then
			EMU.SB.streak=EMU.SB.streak+1
			EMU.SB.after=true
		else
			EMU.SB.streak=0
		end
	end)
	Duel.RegisterEffect(ge2,0)
	local ge3=Effect.GlobalEffect()
	ge3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	ge3:SetCode(EVENT_CHAIN_END)
	ge3:SetOperation(function() EMU.SB.streak=0 EMU.SB.activated={} EMU.SB.after=false end)
	Duel.RegisterEffect(ge3,0)
end
function EMU.IsSoulburnerST(c) return c:IsSetCard(SET_SOULBURNER) and c:IsSpellTrap() end
