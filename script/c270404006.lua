--Eternal Morpher, the Seraph of the End
--@str0 The final guessing game
--@str1 Guess the card your opponent picks
--@str2 Detach 1 material
--@str3 Send 1 face-up Pendulum Monster to the GY
--@str4 Place this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
local WIN_REASON_SERAPH=0x5e
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Rank 10 Xyz: 3 Level 10 DARK monsters / Fusion: 2+ Synchro, Xyz, Fusion or Pendulum Monsters
	Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_DARK),10,3)
	Fusion.AddProcFunRep2(c,s.ffilter,2,99,true)
	Pendulum.AddProcedure(c,false)
	--PE: the guessing game
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetOperation(s.gameop)
	c:RegisterEffect(e1)
	--infinite ATK/DEF
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SET_BASE_ATTACK)
	e2:SetValue(999999)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_SET_BASE_DEFENSE)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e4:SetCode(EFFECT_CANNOT_DISABLE_SPSUMMON)
	c:RegisterEffect(e4)
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e5:SetValue(1)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_NO_BATTLE_DAMAGE)
	c:RegisterEffect(e6)
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,1))
	e7:SetCategory(CATEGORY_TOHAND)
	e7:SetType(EFFECT_TYPE_IGNITION)
	e7:SetRange(LOCATION_MZONE)
	e7:SetCountLimit(4)
	e7:SetCost(s.gscost)
	e7:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0 end end)
	e7:SetOperation(s.gsop)
	c:RegisterEffect(e7)
	EMU.AddPZoneTrigger(c,id,4,EMU.PZ_LEAVE_OPP)
end
function s.ffilter(c,fc,sumtype,tp) return c:IsType(TYPE_SYNCHRO|TYPE_XYZ|TYPE_FUSION|TYPE_PENDULUM,fc,sumtype,tp) end
function s.guess(p,tc)
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_CODE)
	local code=Duel.AnnounceCard(p)
	Duel.ConfirmCards(p,tc)
	Duel.ConfirmCards(1-p,tc)
	return tc:IsCode(code) or tc:GetOriginalCode()==code
end
function s.gameop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD|LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE,LOCATION_ONFIELD|LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA|LOCATION_GRAVE)
	Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT|REASON_RULE)
	for _,p in ipairs({tp,1-tp}) do
		local pool=Duel.GetMatchingGroup(Card.IsFacedown,p,0,LOCATION_REMOVED,nil)
		if #pool>0 then
			local tc=pool:RandomSelect(p,1):GetFirst()
			if s.guess(p,tc) then Duel.Win(p,WIN_REASON_SERAPH) return end
		end
	end
	Duel.Win(PLAYER_NONE,WIN_REASON_SERAPH)
end
function s.pfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.gscost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local b1=c:CheckRemoveOverlayCard(tp,1,REASON_COST)
	local b2=Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_EXTRA,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,2)},{b2,aux.Stringid(id,3)})
	if op==1 then c:RemoveOverlayCard(tp,1,1,REASON_COST)
	else Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_EXTRA,0,1,1,nil),REASON_COST) end
end
function s.gsop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)==0 then return end
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SELECT)
	local tc=Duel.SelectMatchingCard(1-tp,nil,1-tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if not tc then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)
	local code=Duel.AnnounceCard(tp)
	Duel.ConfirmCards(tp,tc)
	if tc:IsCode(code) then
		Duel.Win(tp,WIN_REASON_SERAPH)
	else
		Duel.SendtoHand(tc,1-tp,REASON_EFFECT)
	end
end
