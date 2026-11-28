--Bursting Torrent Link Dragon
--@str0 Tribute monsters this card points to
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Link.AddProcedure(c,function(mc,lc,st,tp) return mc:IsAttribute(ATTRIBUTE_DARK,lc,st,tp) end,2,99)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(s.cost)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	--during the Battle Phase: negate all other face-up cards
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
	e2:SetCondition(function() return Duel.IsBattlePhase() end)
	e2:SetTarget(function(e,tc) return tc~=e:GetHandler() end)
	c:RegisterEffect(e2)
	--...and they stay negated afterwards while face-up
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetOperation(function(e)
		local c=e:GetHandler()
		local g=Duel.GetMatchingGroup(Card.IsFaceup,0,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
		for tc in g:Iter() do tc:NegateEffects(c,nil,true) end end)
	c:RegisterEffect(e3)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup():Filter(Card.IsReleasable,nil)
	if chk==0 then return #lg>0 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local g=lg:Select(tp,1,#lg,nil)
	local atk=0
	for tc in g:Iter() do atk=atk+math.max(tc:GetBaseAttack(),0) end
	e:SetLabel(atk,#g)
	Duel.Release(g,REASON_COST)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsFaceup()) then return end
	local atk,ct=e:GetLabel()
	c:UpdateAttack(atk,RESET_EVENT|RESETS_STANDARD_DISABLE|RESET_PHASE|PHASE_END)
	if ct and ct>1 then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(ct-1)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE|RESET_PHASE|PHASE_END)
		c:RegisterEffect(e1)
	end
end
