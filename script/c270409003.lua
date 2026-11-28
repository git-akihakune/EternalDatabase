--Exe Lapliss
--@str0 Special Summon 1 Level 4 or lower "Exe" monster from your GY
--@str1 Special Summon 1 Level 4 or lower "Exe" monster from your hand or GY
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,{id,0})
	e1:SetTarget(s.sptg(LOCATION_GRAVE,false))
	e1:SetOperation(s.spop(LOCATION_GRAVE,false))
	c:RegisterEffect(e1)
	local e1b=e1:Clone() e1b:SetCode(EVENT_SPSUMMON_SUCCESS) c:RegisterEffect(e1b)
	local e1c=e1:Clone() e1c:SetCode(EVENT_FLIP_SUMMON_SUCCESS) c:RegisterEffect(e1c)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(s.sptg(LOCATION_HAND|LOCATION_GRAVE,true))
	e2:SetOperation(s.spop(LOCATION_HAND|LOCATION_GRAVE,true))
	c:RegisterEffect(e2)
end
s.listed_series={SET_EXE}
s.listed_names={id}
function s.spfilter(c,e,tp,noself) return c:IsSetCard(SET_EXE) and c:IsLevelBelow(4) and not (noself and c:IsCode(id)) and c~=e:GetHandler() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.sptg(loc,noself)
	return function(e,tp,eg,ep,ev,re,r,rp,chk)
		if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,loc,0,1,nil,e,tp,noself) end
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
	end
end
function s.spop(loc,noself)
	return function(e,tp,eg,ep,ev,re,r,rp)
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,loc,0,1,1,nil,e,tp,noself)
		if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
	end
end
