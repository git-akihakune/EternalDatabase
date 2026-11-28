--Chaos End Soulburner
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END|TIMINGS_CHECK_MONSTER_E)
	e1:SetCost(Cost.Discard())
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g0=Duel.GetFieldGroup(tp,LOCATION_EXTRA,0)
	local g1=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
	if #g0>0 then Duel.ConfirmCards(1-tp,g0) end
	if #g1>0 then Duel.ConfirmCards(tp,g1) end
	EMU.ExtraSummonChoice(e,tp,"FSXL",nil,nil,nil)
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(1-tp,LOCATION_SZONE)>0 then
		Duel.BreakEffect()
		Duel.SendtoGrave(c,REASON_RULE)
		if c:IsLocation(LOCATION_GRAVE) then Duel.SSet(tp,c,1-tp,false) end
	end
end
