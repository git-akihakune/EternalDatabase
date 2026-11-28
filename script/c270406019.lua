--Archontes' Rite of Cremation
--@str0 Banish an "Archontes" monster and draw 1
--@str1 Send the "Archontes" Pendulum Monster(s) to the GY instead?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--"Archontes" Pendulum Monsters sent to the Extra Deck can go to the GY instead
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_TO_DECK)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(function(e,tp,eg) return eg:IsExists(s.exfilter,1,nil,tp) end)
	e1:SetOperation(s.exop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(function(e,tp,eg) return eg:IsExists(function(tc) return tc:IsPreviousControler(tp) and tc:IsPreviousLocation(LOCATION_MZONE) and tc:GetPreviousAttributeOnField()&ATTRIBUTE_FIRE~=0 end,1,nil) end)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_DESTROYED)
	c:RegisterEffect(e3)
end
s.listed_series={SET_ARCHONTES}
function s.exfilter(c,tp)
	return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and c:IsSetCard(SET_ARCHONTES) and c:IsType(TYPE_PENDULUM) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsAbleToGrave()
end
function s.exop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(s.exfilter,nil,tp)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.Hint(HINT_CARD,0,id)
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
function s.rmfilter(c) return c:IsSetCard(SET_ARCHONTES) and c:IsMonster() and c:IsAbleToRemove() and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE|LOCATION_EXTRA)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil)
	if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
end
