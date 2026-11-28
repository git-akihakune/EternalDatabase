--Soulburner Cascade
--@str0 Draw 1 card after this Chain
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_CHAINING)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SOULBURNER}
function s.tgfilter(c,e) return c:IsSetCard(SET_SOULBURNER) and c~=e:GetHandler() and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and EMU.CanApply(c) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_ONFIELD|LOCATION_GRAVE) and s.tgfilter(chkc,e) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil,e) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,1,nil,e)
	e:SetLabel((re and rp==1-tp) and 1 or 0)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then EMU.ApplyActivateEffect(e,tp,tc) end
	if e:GetLabel()==1 then
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,0))
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetCountLimit(1)
		e1:SetReset(RESET_PHASE|PHASE_END)
		e1:SetOperation(function(ce)
			if Duel.Draw(tp,1,REASON_EFFECT)>0 then
				local dc=Duel.GetOperatedGroup():GetFirst()
				if dc and EMU.IsSoulburnerST(dc) then Duel.ConfirmCards(1-tp,dc) EMU.ApplyActivateEffect(ce,tp,dc) end
			end
			ce:SetCondition(aux.FALSE)
		end)
		Duel.RegisterEffect(e1,tp)
	end
end
