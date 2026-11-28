--Cracking Torrent Link Dragon
--@str0 Tribute 1 monster this card points to and gain its ATK
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Link.AddProcedure(c,function(mc,lc,st,tp) return mc:IsType(TYPE_EFFECT,lc,st,tp) end,2,99)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(s.cost)
	e1:SetOperation(s.op)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetOperation(function(e)
		local c=e:GetHandler()
		local bc=c:GetBattleTarget()
		if bc and bc:IsControler(1-c:GetControler()) and bc:IsFaceup() then bc:NegateEffects(c,RESET_PHASE|PHASE_END) end end)
	c:RegisterEffect(e2)
end
function s.rfilter(c) return c:IsReleasable() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup():Filter(s.rfilter,nil)
	if chk==0 then return #lg>0 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local tc=lg:Select(tp,1,1,nil):GetFirst()
	e:SetLabel(math.max(tc:GetBaseAttack(),0))
	Duel.Release(tc,REASON_COST)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then c:UpdateAttack(e:GetLabel(),RESET_EVENT|RESETS_STANDARD_DISABLE) end
end
