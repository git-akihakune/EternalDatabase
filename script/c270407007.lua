--Soulburner Rift Nightmare
--@str0 Shuffle both GYs into the Decks
--@str15 Void Summon
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Void Summon: 4 cards on the field, only if both GYs contain 40 or more cards in total
	EMU.AddVoidProcedure(c,id,function(mc) return mc:IsOnField() end,LOCATION_ONFIELD,LOCATION_ONFIELD,4,4,nil,function(tp) return Duel.GetFieldGroupCount(tp,LOCATION_GRAVE,LOCATION_GRAVE)>=40 end)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(function(e) return EMU.IsVoidSummoned(e:GetHandler()) end)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_DRAW)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(1,1)
	e2:SetCondition(function() return not Duel.IsPhase(PHASE_DRAW) end)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_TO_HAND)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_DECK,LOCATION_DECK)
	c:RegisterEffect(e3)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(tp,LOCATION_GRAVE,LOCATION_GRAVE)
	if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
	Duel.ShuffleDeck(tp)
	Duel.ShuffleDeck(1-tp)
	local c0=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	local c1=Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)
	if c0~=c1 then
		local p=c0>c1 and tp or 1-tp
		local diff=math.abs(c0-c1)
		Duel.BreakEffect()
		Duel.Remove(Duel.GetDecktopGroup(p,diff),POS_FACEUP,REASON_EFFECT)
	end
end
