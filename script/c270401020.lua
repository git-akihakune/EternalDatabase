--Eternal Morpher Sky Dragon
--@str0 Banish this card and 1 card your opponent controls
--@str1 Place this card in your Pendulum Zone instead?
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	--PE / monster: opponent's Summoned monsters lose 2000 ATK
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(function(e,tp,eg) return eg:IsExists(s.oppfilter,1,nil,tp,false) end)
	e1:SetOperation(function(e,tp,eg) s.atkop(e,tp,eg:Filter(s.oppfilter,nil,tp,false)) end)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	local e2=e1:Clone()
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(function(e,tp,eg) return eg:IsExists(s.oppfilter,1,nil,tp,true) end)
	e2:SetOperation(function(e,tp,eg) s.atkop(e,tp,eg:Filter(s.oppfilter,nil,tp,true)) end)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
	--PE quick banish
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_PZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e3:SetCost(Cost.SelfBanish)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
	--cannot be destroyed by card effects
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	--ATK/DEF
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	e5:SetValue(function(e,c) return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_HAND,0)*1000 end)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e6)
	--once per turn: place in Pendulum Zone instead of leaving (destruction)
	EMU.AddPZoneDestroyReplace(c,id,1,false,1)
end
function s.oppfilter(c,tp,atkpos)
	return c:IsControler(1-tp) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and (not atkpos or c:IsAttackPos())
end
function s.atkop(e,tp,g)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	local dg=Group.CreateGroup()
	for tc in g:Iter() do
		if tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) then
			local pre=tc:GetAttack()
			tc:UpdateAttack(-2000,RESET_EVENT|RESETS_STANDARD,c)
			if pre>0 and tc:GetAttack()==0 then dg:AddCard(tc) end
		end
	end
	if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
	if #g>0 then Duel.HintSelection(g) Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
end
