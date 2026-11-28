--Afi, the Archontes Spark
--@str0 Destroy this card and power up an "Archontes" monster
--@str1 Special Summon this card from your hand
--@str2 Send this card to the GY or place it in your Pendulum Zone
--@str3 Send the destroyed Pendulum Monster(s) to the GY instead?
--@str4 Send it to the GY
--@str5 Place it in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_ATKCHANGE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetTarget(s.pdtg)
	e1:SetOperation(s.pdop)
	c:RegisterEffect(e1)
	EMU.AddPendulumGYChoice(c,id,3,LOCATION_PZONE)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,{id,0})
	e2:SetCondition(function(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET_ARCHONTES),tp,LOCATION_MZONE,0,1,nil) end)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,{id,1})
	e3:SetTarget(s.mvtg)
	e3:SetOperation(s.mvop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCondition(function(e,tp,eg,ep,ev,re,r) return r&REASON_EFFECT~=0 end)
	c:RegisterEffect(e4)
end
s.listed_series={SET_ARCHONTES}
function s.pdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local f=aux.FaceupFilter(Card.IsSetCard,SET_ARCHONTES)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and f(chkc) end
	if chk==0 then return e:GetHandler():IsDestructable() and Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
function s.pdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not (c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0) then return end
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then tc:UpdateAttack(500,RESETS_STANDARD_PHASE_END,c) end
	if Duel.IsExistingMatchingCard(function(mc) return mc:IsFaceup() and mc:IsSetCard(SET_ARCHONTES) and mc:IsLevelAbove(7) end,tp,LOCATION_MZONE,0,1,nil) then
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return (not c:IsLocation(LOCATION_GRAVE) and c:IsAbleToGrave()) or (Duel.CheckPendulumZones(tp) and not c:IsForbidden()) end
end
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local b1=not c:IsLocation(LOCATION_GRAVE) and c:IsAbleToGrave()
	local b2=Duel.CheckPendulumZones(tp) and not c:IsForbidden()
	local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,4)},{b2,aux.Stringid(id,5)})
	if op==1 then Duel.SendtoGrave(c,REASON_EFFECT|REASON_RETURN)
	elseif op==2 then EMU.PlaceInPZone(c,tp,false) end
end
