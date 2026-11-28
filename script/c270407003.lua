--Mirrorbound Rift Error
--@str0 Swap both Extra Decks
--@str15 Void Summon
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Void Summon: 4 face-up monsters from either player's Extra Deck
	EMU.AddVoidProcedure(c,id,function(mc) return mc:IsFaceup() and mc:IsMonster() and mc:IsAbleToGrave() end,LOCATION_EXTRA,LOCATION_EXTRA,4,4)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(function(e) return EMU.IsVoidSummoned(e:GetHandler()) end)
	e1:SetOperation(s.swapop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_REMOVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_EXTRA,LOCATION_EXTRA)
	c:RegisterEffect(e2)
end
function s.swapop(e,tp,eg,ep,ev,re,r,rp)
	local g0=Duel.GetFieldGroup(tp,LOCATION_EXTRA,0)
	local g1=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
	Duel.ConfirmCards(1-tp,g0)
	Duel.ConfirmCards(tp,g1)
	if #g0>0 then Duel.SendtoDeck(g0,1-tp,SEQ_DECKSHUFFLE,REASON_EFFECT) end
	if #g1>0 then Duel.SendtoDeck(g1,tp,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
