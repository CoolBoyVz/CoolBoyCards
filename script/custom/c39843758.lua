--Destruction Sword Styles
local s,id=GetID()
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6
local CARD_BUSTER_BLADER=78193831

function s.initial_effect(c)
	--Activate from hand if you control a face-up "Buster Blader" monster
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)
	--Effect 1: Target 1 banished or GY "Destruction Sword" S/T (except itself); apply its effect, then shuffle it into the Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_END_PHASE)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.cptg)
	e1:SetOperation(s.cpop)
	c:RegisterEffect(e1)
	--Effect 2 (GY): Banish this card & Tribute 1 "Buster Blader" monster; Special Summon 1 "Buster Blader" monster or Fusion listing "Buster Blader" (different original name), ignoring Summoning conditions
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_END_PHASE)
	e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}
s.listed_names={id,CARD_BUSTER_BLADER}

--Can activate from hand if you control a face-up "Buster Blader" monster
function s.bbfilter(c)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
end
function s.handcon(e)
	return Duel.IsExistingMatchingCard(s.bbfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end

--Effect 1: Copy a banished or GY "Destruction Sword" Spell/Trap effect, then shuffle it into the Deck
function s.cpfilter(c)
	local te=c:CheckActivateEffect(false,true,false)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
		and c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_SPELL|TYPE_TRAP)
		and not c:IsCode(id) and c:IsAbleToDeck() and te~=nil
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		local te=e:GetLabelObject()
		local tg=te and te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	if chk==0 then return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
	e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)
	Duel.ClearTargetCard()
	tc:CreateEffectRelation(e)
	local tg=te:GetTarget()
	if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	Duel.ClearOperationInfo(0)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,tc,1,0,0)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	local tc=te:GetHandler()
	if not tc:IsRelateToEffect(e) then return end
	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
	if tc:IsRelateToEffect(e) and tc:IsAbleToDeck() then
		Duel.BreakEffect()
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end

--Effect 2: Banish this card from GY + Tribute 1 "Buster Blader" monster; Special Summon from Deck or Extra Deck
function s.spfilter(c,e,tp,code,rc)
	local is_bb=c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
	local is_fus=c:IsType(TYPE_FUSION) and c:ListsCodeAsMaterial(CARD_BUSTER_BLADER)
	if not (is_bb or is_fus) then return false end
	if c:IsOriginalCodeRule(code) then return false end
	if c:IsLocation(LOCATION_EXTRA) then
		return Duel.GetLocationCountFromEx(tp,tp,rc,c)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
	else
		return Duel.GetMZoneCount(tp,rc)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
	end
end
function s.tribfilter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
		and c:IsReleasable()
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,nil,e,tp,c:GetOriginalCodeRule(),c)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(s.tribfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	Duel.Remove(c,POS_FACEUP,REASON_COST)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local rc=Duel.SelectMatchingCard(tp,s.tribfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
	e:SetLabel(rc:GetOriginalCodeRule())
	Duel.Release(rc,REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local code=e:GetLabel()
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,1,nil,e,tp,code,nil)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end