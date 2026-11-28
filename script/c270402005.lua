--Eternal Morpher, the Draconian's Stardust Mirage
--@str0 Negate (Pendulum Effect)
--@str1 Negate the activation
--@str2 Destroy all cards on the field?
--@str3 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	Pendulum.AddProcedure(c,false)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.pncon)
	e1:SetCost(s.pncost)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.pnop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev) and EMU.AffectsYourMonster(re,tp,ev) end)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.mnop)
	c:RegisterEffect(e2)
	--leaves the field: destroy a card in your Pendulum Zone and place this card there
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(function(e) local c=e:GetHandler() return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP) end)
	e3:SetTarget(s.pztg)
	e3:SetOperation(s.pzop)
	c:RegisterEffect(e3)
end
function s.pendfilter(tc,tp) return tc:IsControler(tp) and tc:IsFaceup() and tc:IsType(TYPE_PENDULUM) and tc:IsOnField() end
function s.affected(re,tp,ev)
	if re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		local ct=g and g:FilterCount(s.pendfilter,nil,tp) or 0
		if ct>0 then return ct end
	end
	if EMU.AffectsYourMonster(re,tp,ev) and Duel.IsExistingMatchingCard(s.pendfilter,tp,LOCATION_MZONE,0,1,nil,tp) then return 1 end
	return 0
end
function s.pncon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsChainNegatable(ev) and s.affected(re,tp,ev)>0
end
function s.exfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.pncost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=s.affected(re,tp,ev)
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,ct,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.exfilter,tp,LOCATION_EXTRA,0,ct,ct,nil),REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end
end
function s.pnop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(eg,REASON_EFFECT) end
end
function s.mnop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not Duel.NegateActivation(ev) then return end
	local ct=0
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0 then
		ct=ct+1
		if re:GetHandler():IsRelateToEffect(re) and re:GetHandler():IsOnField() and Duel.Destroy(eg,REASON_EFFECT)>0 then ct=ct+1 end
	end
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if ct<2 and #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		Duel.BreakEffect()
		Duel.Destroy(g,REASON_EFFECT)
	end
end
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsForbidden() and (Duel.CheckPendulumZones(tp) or Duel.IsExistingMatchingCard(nil,tp,LOCATION_PZONE,0,1,nil)) end
end
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if #g>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=g:Select(tp,1,1,nil)
		if Duel.Destroy(dg,REASON_EFFECT)==0 and not Duel.CheckPendulumZones(tp) then return end
	end
	EMU.PlaceInPZone(c,tp,false)
end
