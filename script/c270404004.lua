--Eternal Morpher, the First Cyber Angel
--@str0 Banish both cards in your Pendulum Zones
--@str1 Banish Pendulum Monsters from the Extra Decks and gain ATK
--@str2 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
s.pendulum_level=4
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Level 0 Dark Synchro: 1 Dark Tuner + 1 non-Tuner with the same Level / Fusion: 3 DARK monsters on the field
	Synchro.AddDarkSynchroProcedure(c,Synchro.NonTuner(nil),nil,0)
	Fusion.AddProcMixN(c,true,true,s.ffilter,3)
	Pendulum.AddProcedure(c,false)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(function(e,tp) return Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_PZONE,0,1,e:GetHandler(),SET_CYBER_ANGEL) end)
	e1:SetTarget(s.pztg)
	e1:SetOperation(s.pzop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	EMU.AddPZoneTrigger(c,id,2,EMU.PZ_DESTROYED_OPP)
end
s.listed_series={SET_CYBER_ANGEL}
function s.ffilter(c,fc,sumtype,tp) return c:IsAttribute(ATTRIBUTE_DARK,fc,sumtype,tp) and c:IsOnField() end
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if chk==0 then return #g==2 and g:FilterCount(Card.IsAbleToRemove,nil)==2 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,0,0)
end
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 then
		local rg=Duel.GetMatchingGroup(function(tc) return tc:IsFaceup() and tc:IsMonster() and not tc:IsRace(RACE_MACHINE) end,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil)
		if #rg>0 then Duel.SendtoGrave(rg,REASON_EFFECT|REASON_RETURN) end
	end
end
function s.exfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToRemove() end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_EXTRA,LOCATION_EXTRA,nil)
	if chk==0 then return #g>=3 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_EXTRA,LOCATION_EXTRA,nil)
	if #g<3 then return end
	local atk=g:GetSum(function(tc) return math.max(tc:GetBaseAttack(),0) end)
	if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
		local og=Duel.GetOperatedGroup()
		c:UpdateAttack(og:GetSum(function(tc) return math.max(tc:GetBaseAttack(),0) end),RESETS_STANDARD_PHASE_END)
	end
end
