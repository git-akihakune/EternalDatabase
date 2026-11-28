--Eternal Morpher, the Songtress of Time
--@str0 Pendulum Summon (also from the GY)
--@str1 Change this card's Pendulum Scale
--@str2 Pendulum Summon (also from the GY; destroyed during the End Phase)
--@str3 Add 1 "Eternal" card
--@str4 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
s.pendulum_level=4
function s.initial_effect(c)
	c:EnableReviveLimit()
	Xyz.AddProcedure(c,nil,4,2)
	Pendulum.AddProcedure(c,false)
	EMU.AddGYPendulum(c,id,0,s.emfilter,LOCATION_PZONE)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,{id,0})
	e1:SetCost(s.sccost)
	e1:SetOperation(s.scop)
	c:RegisterEffect(e1)
	EMU.AddGYPendulum(c,id,2,s.emfilter,LOCATION_MZONE,true)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(Cost.DetachFromSelf(1))
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	EMU.AddPZoneTrigger(c,id,4,EMU.PZ_DESTROYED_OPP)
end
s.listed_series={SET_ETERNAL,SET_ETERNAL_MORPHER}
function s.emfilter(c) return c:IsSetCard(SET_ETERNAL_MORPHER) end
function s.scfilter(c)
	return c:IsSetCard(SET_ETERNAL_MORPHER) and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost()
end
function s.sccost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.scfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.scfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	e:SetLabel(tc:GetOriginalLeftScale())
	Duel.SendtoGrave(tc,REASON_COST)
end
function s.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	for _,code in ipairs({EFFECT_CHANGE_LSCALE,EFFECT_CHANGE_RSCALE}) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(code)
		e1:SetValue(e:GetLabel())
		e1:SetReset(RESETS_STANDARD_PHASE_END)
		c:RegisterEffect(e1)
	end
end
function s.thfilter(c) return c:IsSetCard(SET_ETERNAL) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
