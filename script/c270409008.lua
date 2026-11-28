--Exe Domain
--@str0 Add 1 "Exe" monster from your Deck to your hand?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
s.counter_place_list={COUNTER_GLITCH}
function s.initial_effect(c)
	c:EnableCounterPermit(COUNTER_GLITCH)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Glitch Counters
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetOperation(function(e,tp,eg,ep,ev,re) if re:IsMonsterEffect() and re:GetHandler():IsSetCard(SET_EXE) then e:GetHandler():AddCounter(COUNTER_GLITCH,1) end end)
	c:RegisterEffect(e2)
	--protect your Link Monsters
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_F)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.ngcon)
	e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end
		if e:GetHandler():IsCanRemoveCounter(tp,COUNTER_GLITCH,3,REASON_EFFECT) then
			Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
		else Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0) end end)
	e3:SetOperation(s.ngop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_EXE}
function s.thfilter(c) return c:IsSetCard(SET_EXE) and c:IsMonster() and c:IsAbleToHand() end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,1,1,nil)
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,sg)
	end
end
function s.linkfilter(c,tp) return c:IsFaceup() and c:IsType(TYPE_LINK) and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) end
function s.ngcon(e,tp,eg,ep,ev,re,r,rp)
	if rp~=1-tp or not Duel.IsChainNegatable(ev) then return false end
	if not Duel.IsExistingMatchingCard(s.linkfilter,tp,LOCATION_MZONE,0,1,nil,tp) then return false end
	if re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		if g and g:IsExists(s.linkfilter,1,nil,tp) then return true end
	end
	return EMU.AffectsYourMonster(re,tp,ev)
end
function s.ngop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsCanRemoveCounter(tp,COUNTER_GLITCH,3,REASON_EFFECT) then
		c:RemoveCounter(tp,COUNTER_GLITCH,3,REASON_EFFECT)
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(eg,REASON_EFFECT) end
	else
		Duel.Destroy(c,REASON_EFFECT)
	end
end
