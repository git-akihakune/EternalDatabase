--Eternal Morpher Chaos Core
--@str0 Pendulum Summon 1 Pendulum Monster from your GY
--@str1 Banish a monster and copy it
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	--Scale 1 in the left Pendulum Zone, 10 otherwise: handled by its printed Left/Right Scales (1/10)
	Pendulum.AddProcedure(c)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,{id,0})
	e1:SetCondition(function(e,tp) return Duel.IsPhase(PHASE_MAIN1) and Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)==0 and Duel.GetActivityCount(tp,ACTIVITY_SUMMON)==0 end)
	e1:SetTarget(s.pstg)
	e1:SetOperation(s.psop)
	c:RegisterEffect(e1)
	--Neither monster is destroyed by a battle involving this card
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(function(e,tc) local h=e:GetHandler() return tc==h or tc==h:GetBattleTarget() end)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--copy
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,1})
	e3:SetTarget(s.cptg)
	e3:SetOperation(s.cpop)
	c:RegisterEffect(e3)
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
	return c:IsType(TYPE_PENDULUM) and c:HasLevel() and c:GetLevel()>a and c:GetLevel()<b
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_PENDULUM,tp,false,false)
end
function s.pstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local a,b=s.scales(tp)
	if chk==0 then return a and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.psfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,a,b) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.psop(e,tp,eg,ep,ev,re,r,rp)
	local a,b=s.scales(tp)
	if not a or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.psfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp,a,b)
	if #g>0 and Duel.SpecialSummon(g,SUMMON_TYPE_PENDULUM,tp,tp,false,false,POS_FACEUP)>0 then
		g:GetFirst():CompleteProcedure()
	end
end
function s.cpfilter(c,e)
	return c:IsMonster() and (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsAbleToRemove() and c:IsCanBeEffectTarget(e)
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE|LOCATION_GRAVE) and chkc~=c and s.cpfilter(chkc,e) end
	if chk==0 then return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,1,c,e) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,1,1,c,e)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local code=tc:GetOriginalCodeRule()
	local fromfield=tc:IsLocation(LOCATION_MZONE)
	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT+(fromfield and REASON_TEMPORARY or 0))==0 then return end
	--return it at the end of this turn
	aux.DelayedOperation(tc,PHASE_END,id,e,tp,function(g)
		local rc=g:GetFirst()
		if rc:IsReason(REASON_TEMPORARY) then Duel.ReturnToField(rc) else Duel.SendtoGrave(rc,REASON_EFFECT|REASON_RETURN) end
	end,nil,0,1,aux.Stringid(id,1))
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		e1:SetReset(RESETS_STANDARD_PHASE_END)
		c:RegisterEffect(e1)
		c:CopyEffect(code,RESETS_STANDARD_PHASE_END,1)
	end
end
