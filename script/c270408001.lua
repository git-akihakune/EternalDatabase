--Soulburner Ignition
--@str0 Banish a "Soulburner" card from your Deck and resolve its effect?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_SOULBURNER}
function s.thfilter(c) return c:IsSetCard(SET_SOULBURNER) and not c:IsCode(id) and c:IsAbleToHand() end
function s.rmfilter(c) return c:IsSetCard(SET_SOULBURNER) and c:IsAbleToRemove() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
	Duel.ConfirmCards(1-tp,g)
	local rg=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_DECK,0,nil)
	if #rg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.BreakEffect()
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local tc=rg:Select(tp,1,1,nil):GetFirst()
		if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then EMU.ApplyActivateEffect(e,tp,tc) end
	end
end
