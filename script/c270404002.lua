--Eternal Morpher, the Unwavering Matrix Soldier
--@str0 Destroy this card and place a Pendulum Monster
--@str1 Gain ATK/DEF or attack directly
--@str2 Gain half of the destroyed monster's ATK/DEF
--@str3 Attack directly this turn
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e0:SetRange(LOCATION_PZONE)
	e0:SetCode(EFFECT_CHANGE_LSCALE)
	e0:SetValue(function(e) return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_GRAVE)==0 and 3 or 9 end)
	c:RegisterEffect(e0)
	local e0b=e0:Clone()
	e0b:SetCode(EFFECT_CHANGE_RSCALE)
	c:RegisterEffect(e0b)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.pctg)
	e1:SetOperation(s.pcop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(function(e,tp,eg) return eg:IsExists(s.pzfilter,1,nil,tp) end)
	e2:SetTarget(s.bftg)
	e2:SetOperation(s.bfop)
	c:RegisterEffect(e2)
end
function s.pzfilter(c,tp) return c:IsPreviousLocation(LOCATION_PZONE) and c:IsPreviousControler(tp) end
function s.pcfilter(c) return c:IsType(TYPE_PENDULUM) and c:IsScale(3,9) and not c:IsForbidden() end
function s.pctg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDestructable() and Duel.IsExistingMatchingCard(s.pcfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
function s.pcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0 and Duel.CheckPendulumZones(tp) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local tc=Duel.SelectMatchingCard(tp,s.pcfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
		if tc then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
	end
end
function s.bftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(s.pzfilter,nil,tp)
	if chk==0 then return #g>0 end
	e:SetLabel(#g)
	if #g==1 then
		local tc=g:GetFirst()
		e:SetLabelObject(tc)
		e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	else
		e:SetCategory(0)
	end
end
function s.bfop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsRelateToEffect(e) and c:IsFaceup()) then return end
	if e:GetLabel()==1 then
		local tc=e:GetLabelObject()
		local atk=math.floor(math.max(tc:GetBaseAttack(),0)/2)
		local def=tc:IsType(TYPE_LINK) and 0 or math.floor(math.max(tc:GetBaseDefense(),0)/2)
		c:UpdateAttack(atk,RESETS_STANDARD_PHASE_END)
		c:UpdateDefense(def,RESETS_STANDARD_PHASE_END)
	else
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,3))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESETS_STANDARD_PHASE_END)
		c:RegisterEffect(e1)
	end
end
