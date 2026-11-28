--Spatial Rift of the Vanished Realm
--@str0 Fusion, Synchro or Xyz Summon a DARK monster
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
local LOCS=LOCATION_MZONE|LOCATION_EXTRA|LOCATION_PZONE
function s.matfilter(c)
	if not c:IsAbleToRemove() then return false end
	if c:IsLocation(LOCATION_EXTRA) then return c:IsFaceup() end
	if c:IsLocation(LOCATION_PZONE) then return true end
	return c:IsMonster()
end
function s.exfilter(c,e,tp,st)
	return c:IsAttribute(ATTRIBUTE_DARK) and ((st==SUMMON_TYPE_FUSION and c:IsType(TYPE_FUSION)) or (st==SUMMON_TYPE_SYNCHRO and c:IsType(TYPE_SYNCHRO)) or (st==SUMMON_TYPE_XYZ and c:IsType(TYPE_XYZ)))
		and c:IsCanBeSpecialSummoned(e,st,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.anyex(e,tp)
	for _,st in ipairs({SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ}) do
		if Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,st) then return true end
	end
	return false
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.matfilter,tp,LOCS,LOCS,2,nil) and s.anyex(e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,PLAYER_ALL,LOCS)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.matfilter,tp,LOCS,LOCS,2,2,nil)
	if #g==2 then
		local opp=not g:IsExists(Card.IsControler,1,nil,tp)
		if Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL)==2 then
			local cands=Group.CreateGroup()
			for _,st in ipairs({SUMMON_TYPE_FUSION,SUMMON_TYPE_SYNCHRO,SUMMON_TYPE_XYZ}) do
				cands:Merge(Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_EXTRA,0,nil,e,tp,st))
			end
			if #cands>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sc=cands:Select(tp,1,1,nil):GetFirst()
				local st=sc:IsType(TYPE_FUSION) and SUMMON_TYPE_FUSION or sc:IsType(TYPE_SYNCHRO) and SUMMON_TYPE_SYNCHRO or SUMMON_TYPE_XYZ
				sc:SetMaterial(g)
				if Duel.SpecialSummon(sc,st,tp,tp,false,false,POS_FACEUP)>0 then
					sc:CompleteProcedure()
					if opp then
						sc:NegateEffects(c)
						aux.DelayedOperation(sc,PHASE_END,id,e,tp,function(dg) Duel.Remove(dg,POS_FACEUP,REASON_EFFECT) end,nil,0,1)
					end
				end
			end
		end
	end
	--Set this card to your opponent's field
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(1-tp,LOCATION_SZONE)>0 then
		Duel.BreakEffect()
		Duel.SendtoGrave(c,REASON_RULE)
		if c:IsLocation(LOCATION_GRAVE) then Duel.SSet(tp,c,1-tp,false) end
	end
end
