--Eternal Morpher, the Forsaken Cursed Child
--@str0 Pendulum Summon a DARK Pendulum Monster
--@str1 Set 1 "Eternal" Spell/Trap
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	Pendulum.AddProcedure(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,{id,0})
	e1:SetCondition(s.pscon)
	e1:SetTarget(s.pstg)
	e1:SetOperation(s.psop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	--substitute for any 1 Fusion Material of a "Forsaken"/"Eternal Morpher" monster
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_FUSION_SUBSTITUTE)
	e3:SetValue(function(e,fc) return fc:IsSetCard(SET_FORSAKEN) or fc:IsSetCard(SET_ETERNAL_MORPHER) end)
	c:RegisterEffect(e3)
end
s.listed_series={SET_ETERNAL,SET_ETERNAL_MORPHER,SET_FORSAKEN}
function s.pscon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and r&REASON_EFFECT~=0 and eg:IsExists(function(tc) return tc:IsPreviousControler(tp) and tc:IsPreviousLocation(LOCATION_ONFIELD) and tc:GetOriginalType()&TYPE_PENDULUM~=0 end,1,nil)
end
function s.scales(tp)
	local l=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
	local r=Duel.GetFieldCard(tp,LOCATION_PZONE,1)
	if not l or not r then return nil end
	local a,b=l:GetLeftScale(),r:GetRightScale()
	if a>b then a,b=b,a end
	return a,b
end
function s.psfilter(c,e,tp,a,b)
	if not (c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_PENDULUM) and c:HasLevel() and c:GetLevel()>a and c:GetLevel()<b) then return false end
	if not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_PENDULUM,tp,false,false) then return false end
	if c:IsLocation(LOCATION_EXTRA) then return c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function s.pstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local a,b=s.scales(tp)
	if chk==0 then return a and Duel.IsExistingMatchingCard(s.psfilter,tp,LOCATION_HAND|LOCATION_EXTRA|LOCATION_GRAVE,0,1,nil,e,tp,a,b) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_EXTRA|LOCATION_GRAVE)
end
function s.psop(e,tp,eg,ep,ev,re,r,rp)
	local a,b=s.scales(tp)
	if not a then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.psfilter),tp,LOCATION_HAND|LOCATION_EXTRA|LOCATION_GRAVE,0,1,1,nil,e,tp,a,b):GetFirst()
	if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_PENDULUM,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
function s.setfilter(c) return c:IsSetCard(SET_ETERNAL) and c:IsSpellTrap() and c:IsSSetable() end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then Duel.SSet(tp,g) end
end
