--Eternal Morpher, the Fallen Cyber Angel
--@str0 Banish your face-up Extra Deck and boost ATK
--@str1 Negate all effects on the field
--@str2 Detach all materials
--@str3 Send 3 face-up Pendulum Monsters to the GY
--@str14 Synchro Summon (1 Tuner + 1+ non-Tuners)
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Rank 10 Xyz: 2 Level 6 monsters / Level 10 Synchro: 1 Tuner + 1+ non-Tuners
	Xyz.AddProcedure(c,nil,6,2)
	EMU.AddFixedSynchroProcedure(c,id,10,nil,nil,1,99,14)
	Pendulum.AddProcedure(c,false)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetRange(LOCATION_PZONE)
	e0:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e0:SetTargetRange(1,0)
	e0:SetTarget(function(e,c,sump,sumtype) return not c:IsRace(RACE_SPELLCASTER|RACE_WARRIOR|RACE_MACHINE) and (sumtype&SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM end)
	c:RegisterEffect(e0)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(s.ngcost)
	e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.SetChainLimit(function(re,rp,ctp) return rp==ctp end) end)
	e2:SetOperation(s.ngop)
	c:RegisterEffect(e2)
end
function s.exfilter(c) return c:IsFaceup() and c:IsAbleToRemove() end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	if chk==0 then return Duel.GetMatchingGroupCount(s.exfilter,tp,LOCATION_EXTRA,0,nil)>=5 and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetChainLimit(function(re,rp,ctp) return rp==ctp end)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_EXTRA,0,nil)
	if #g<5 or Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==0 then return end
	local atk=Duel.GetOperatedGroup():GetSum(function(tc) return math.max(tc:GetBaseAttack(),0) end)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and atk>0 then
		tc:UpdateAttack(atk,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,e:GetHandler(),2)
	end
end
function s.pfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.ngcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=c:GetOverlayCount()>0 and c:CheckRemoveOverlayCard(tp,c:GetOverlayCount(),REASON_COST)
	local b2=Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_EXTRA,0,3,nil)
	if chk==0 then return b1 or b2 end
	local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,2)},{b2,aux.Stringid(id,3)})
	if op==1 then
		c:RemoveOverlayCard(tp,c:GetOverlayCount(),c:GetOverlayCount(),REASON_COST)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_EXTRA,0,3,3,nil),REASON_COST)
	end
end
function s.ngop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local reset=RESET_PHASE|PHASE_END
	local ct=Duel.IsTurnPlayer(tp) and 2 or 2
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e1:SetReset(reset,ct)
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	Duel.RegisterEffect(e2,tp)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetTargetRange(1,1)
	e3:SetValue(1)
	e3:SetReset(reset,ct)
	Duel.RegisterEffect(e3,tp)
	aux.RegisterClientHint(c,0,tp,1,1,aux.Stringid(id,1),reset,ct)
end
