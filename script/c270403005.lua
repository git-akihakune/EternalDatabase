--Eternal Morpher, the Lightsworn Twilight Knight
--@str0 Ritual Summon by Tributing 1 Level 7 or higher Spellcaster or Warrior monster
--@str1 Activate this Set card
--@str2 Special Summon this card
--@str3 Inflict damage
--@str4 Send the top 2 cards of your Deck to the GY
--@str5 Set this card in your Pendulum Zone
Duel.LoadScript("eternal_morpher_utility.lua")
local s,id=GetID()
function s.initial_effect(c)
	EMU.AddSelfRitualProc(c,id,0,function(mc) return mc:IsRace(RACE_SPELLCASTER|RACE_WARRIOR) and mc:IsLevelAbove(7) end)
	Pendulum.AddProcedure(c)
	EMU.AddTrapPendulum(c,id,1)
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(function(e,tp) return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil end)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UNRELEASABLE_SUM)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	c:RegisterEffect(e4)
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))
	e5:SetCategory(CATEGORY_DAMAGE)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetCondition(aux.bdcon)
	e5:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.floor(e:GetHandler():GetAttack()/2)) end)
	e5:SetOperation(function(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) and c:IsFaceup() then Duel.Damage(1-tp,math.floor(c:GetAttack()/2),REASON_EFFECT) end end)
	c:RegisterEffect(e5)
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,4))
	e6:SetCategory(CATEGORY_DECKDES)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e6:SetCode(EVENT_PHASE+PHASE_END)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCountLimit(1)
	e6:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
	e6:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,2) end)
	e6:SetOperation(function(e,tp) Duel.DiscardDeck(tp,2,REASON_EFFECT) end)
	c:RegisterEffect(e6)
	EMU.AddPZoneTrigger(c,id,5,EMU.PZ_DESTROYED_BTL,true)
end
function s.cfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:HasLevel() and c:IsAbleToRemoveAsCost() end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_EXTRA,0,nil)
	if chk==0 then return g:GetSum(Card.GetLevel)>=7 end
	local sg=aux.SelectUnselectGroup(g,e,tp,1,#g,function(sg) return sg:GetSum(Card.GetLevel)>=7,false end,1,tp,HINTMSG_REMOVE,function(sg) return sg:GetSum(Card.GetLevel)>=7 end)
	Duel.Remove(sg,POS_FACEUP,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP) end
end
