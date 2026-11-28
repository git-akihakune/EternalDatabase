--Soulburner Summoning
--@str0 Resolve the sent card's effect?
--@str1 Resolve a "Soulburner" card's effect from your hand?
--@str2 Banish this card and resolve its effect
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(s.cost)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(function(e,tp,eg,ep,ev,re) return re:GetHandler():IsSetCard(SET_SOULBURNER) and re:GetHandler()~=e:GetHandler() end)
	e2:SetCost(Cost.AND(Cost.SelfBanish,s.cost))
	e2:SetOperation(s.activate)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SOULBURNER}
function s.cfilter(c) return c:IsSetCard(SET_SOULBURNER) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,e:GetHandler()):GetFirst()
	Duel.SendtoGrave(tc,REASON_COST)
	e:SetLabelObject(tc)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc and tc:IsLocation(LOCATION_GRAVE) and EMU.CanApply(tc) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		EMU.ApplyActivateEffect(e,tp,tc)
	end
	if Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 then
		local g=Duel.GetMatchingGroup(function(hc) return EMU.IsSoulburnerST(hc) and EMU.CanApply(hc) and hc:IsAbleToGrave() end,tp,LOCATION_HAND,0,nil)
		if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
			local hc=g:Select(tp,1,1,nil):GetFirst()
			if Duel.SendtoGrave(hc,REASON_EFFECT)>0 then EMU.ApplyActivateEffect(e,tp,hc) end
		end
	end
end
