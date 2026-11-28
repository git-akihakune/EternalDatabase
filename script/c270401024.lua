--Eternal Morphing
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={SET_ETERNAL_MORPHER}
function s.tgfilter(c) return c:IsFaceup() and c:IsSetCard(SET_ETERNAL_MORPHER) end
function s.rmfilter(c) return c:IsMonster() and c:IsAbleToRemove() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tgfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,PLAYER_ALL,LOCATION_GRAVE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local rc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil):GetFirst()
	if not rc or Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)==0 then return end
	if not (tc:IsRelateToEffect(e) and tc:IsFaceup()) then return end
	local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
	local function reg(code,val)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(code)
		e1:SetValue(val)
		e1:SetReset(reset,2)
		tc:RegisterEffect(e1)
	end
	if rc:GetOriginalLevel()>0 and tc:HasLevel() then reg(EFFECT_UPDATE_LEVEL,rc:GetOriginalLevel()) end
	reg(EFFECT_ADD_RACE,rc:GetOriginalRace())
	reg(EFFECT_ADD_ATTRIBUTE,rc:GetOriginalAttribute())
	reg(EFFECT_UPDATE_ATTACK,math.max(rc:GetBaseAttack(),0))
	if not rc:IsType(TYPE_LINK) then reg(EFFECT_UPDATE_DEFENSE,math.max(rc:GetBaseDefense(),0)) end
	tc:CopyEffect(rc:GetOriginalCodeRule(),reset,2)
end
