--Eternal Morpher, the Soulless Matrix Soldier
--@str0 Mill 1 and draw 1
--@str1 Add a monster to your hand
--@str2 Send Pendulum Monsters to the GY and draw
--@str3 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e0:SetRange(LOCATION_PZONE)
	e0:SetCode(EFFECT_CHANGE_LSCALE)
	e0:SetValue(function(e) return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_MZONE)>0 and 3 or 9 end)
	c:RegisterEffect(e0)
	local e0b=e0:Clone()
	e0b:SetCode(EFFECT_CHANGE_RSCALE)
	c:RegisterEffect(e0b)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DECKDES+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(function(e,tp,eg) return eg:IsExists(function(tc) return tc~=e:GetHandler() and tc:IsPreviousLocation(LOCATION_PZONE) and tc:IsPreviousControler(tp) and (tc:IsSetCard(SET_ETERNAL_MORPHER) or tc:IsSetCard(SET_MATRIX_SOLDIER)) end,1,nil) end)
	e1:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) and Duel.IsPlayerCanDraw(tp,1) end Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end)
	e1:SetOperation(function(e,tp) if Duel.DiscardDeck(tp,1,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end end)
	c:RegisterEffect(e1)
	--the same, while this card itself is destroyed in the Pendulum Zone
	local e1b=e1:Clone()
	e1b:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1b:SetRange(0)
	e1b:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_PZONE) end)
	c:RegisterEffect(e1b)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(s.drcost)
	e3:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,e:GetLabel()) end)
	e3:SetOperation(function(e,tp) Duel.Draw(tp,e:GetLabel(),REASON_EFFECT) end)
	c:RegisterEffect(e3)
	EMU.AddPZoneTrigger(c,id,3,EMU.PZ_DESTROYED)
end
s.listed_series={SET_ETERNAL_MORPHER,SET_MATRIX_SOLDIER}
function s.thfilter(c,e)
	return (c:IsSetCard(SET_ETERNAL_MORPHER) or c:IsSetCard(SET_MATRIX_SOLDIER)) and c:IsMonster()
		and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToHand() and c:IsCanBeEffectTarget(e)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_EXTRA) and s.thfilter(chkc,e) end
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil,e) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil,e)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,tc) end
end
function s.cfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_EXTRA,0,1,nil) end
	local max=math.min(4,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_EXTRA,0,1,math.max(max,1),nil)
	e:SetLabel(Duel.SendtoGrave(g,REASON_COST))
end
