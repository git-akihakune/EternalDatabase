--Eternal Morpher, the Forsaken Betrayer
--@str0 Copy a Pendulum Scale
--@str1 Destroy this card and return a banished monster to the GY
--@str2 Gain an additional Pendulum Summon
--@str3 Pendulum Summon "Eternal Morpher"/"Forsaken" monsters (extra)
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,{id,0})
	e1:SetCost(s.sccost)
	e1:SetOperation(s.scop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.mvtg)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,2})
	e3:SetCondition(function(e,tp) return Pendulum.PlayerCanGainAdditionalPendulumSummon(tp,id) end)
	e3:SetCost(Cost.Discard())
	e3:SetOperation(function(e,tp)
		EMU.GrantAdditionalPendulumSummon(e:GetHandler(),function(tc) return tc:IsSetCard(SET_ETERNAL_MORPHER) or tc:IsSetCard(SET_FORSAKEN) end,tp,LOCATION_HAND|LOCATION_EXTRA,aux.Stringid(id,3),aux.Stringid(id,3),id)
	end)
	c:RegisterEffect(e3)
end
s.listed_series={SET_ETERNAL_MORPHER,SET_FORSAKEN}
function s.scfilter(c) return c:IsType(TYPE_PENDULUM) and c:IsAbleToGraveAsCost() end
function s.sccost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.scfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.scfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil):GetFirst()
	e:SetLabel(tc:GetOriginalLeftScale())
	Duel.SendtoGrave(tc,REASON_COST)
end
function s.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	for _,code in ipairs({EFFECT_CHANGE_LSCALE,EFFECT_CHANGE_RSCALE}) do
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(code)
		e1:SetValue(e:GetLabel())
		e1:SetReset(RESETS_STANDARD_PHASE_END)
		c:RegisterEffect(e1)
	end
end
function s.bfilter(c) return c:IsFaceup() and c:IsSetCard(SET_ETERNAL_MORPHER) and c:IsMonster() end
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.bfilter,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.bfilter,tp,LOCATION_REMOVED,0,1,1,nil)
		if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT|REASON_RETURN) end
	end
end
