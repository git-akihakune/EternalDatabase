--Soulburner Twilight
--@str0 Draw 1 card
--@str1 Send the drawn card to the GY?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.RegisterSoulburnerTracker()
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(function(e,tp) return s.earlier(e,tp)~=nil end)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(function(e,tp,eg,ep,ev,re,r) return re and r&REASON_EFFECT~=0 and re:GetHandler():IsSetCard(SET_SOULBURNER) end)
	e2:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SOULBURNER}
--a "Soulburner" card activated earlier in the current Chain
function s.earlier(e,tp)
	for i=Duel.GetCurrentChain(),1,-1 do
		local te=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT)
		if te and te:GetHandler():IsSetCard(SET_SOULBURNER) and te:GetHandler()~=e:GetHandler() then return te end
	end
	return nil
end
function s.tgfilter(c) return c:IsSetCard(SET_SOULBURNER) and c:IsAbleToGrave() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,e:GetHandler()) end
	e:SetLabelObject(s.earlier(e,tp))
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,e:GetHandler())
	if #g==0 or Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
	local te=e:GetLabelObject()
	if not (te and te:GetHandler():IsSetCard(SET_SOULBURNER)) then return end
	if EMU.ApplyDepth>=4 then return end
	EMU.ApplyDepth=EMU.ApplyDepth+1
	Duel.BreakEffect()
	local tg,op=te:GetTarget(),te:GetOperation()
	local ok=not tg or tg(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE,0)~=false
	if ok then
		if tg then tg(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE,1) end
		if op then op(te,tp,Group.CreateGroup(),PLAYER_NONE,0,e,REASON_EFFECT,PLAYER_NONE) end
	end
	EMU.ApplyDepth=EMU.ApplyDepth-1
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
	local tc=Duel.GetOperatedGroup():GetFirst()
	if tc and EMU.IsSoulburnerST(tc) and tc:IsAbleToGrave() and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		Duel.ConfirmCards(1-tp,tc)
		Duel.SendtoGrave(tc,REASON_EFFECT)
	end
end
