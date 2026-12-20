--Aromage Heracleum
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon: 2 monsters, including an "Aroma" monster (Link-2: Up, Down)
	if Link and Link.AddProcedure then
		Link.AddProcedure(c,nil,2,2,s.lcheck)
	else
		aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	end
	--Effect 1: If Link Summoned, or if you gain LP: Target 1 Plant Tuner in your GY; Special Summon it, but it cannot be used as Link Material
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon1)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e1b=Effect.CreateEffect(c)
	e1b:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1b:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1b:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e1b:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
	e1b:SetCode(EVENT_RECOVER)
	e1b:SetRange(LOCATION_MZONE)
	e1b:SetCountLimit(1,id)
	e1b:SetCondition(s.spcon2)
	e1b:SetTarget(s.sptg)
	e1b:SetOperation(s.spop)
	c:RegisterEffect(e1b)
	--Effect 2: During your opponent's Main Phase, if your LP > opponent's (Quick Effect): Immediately Synchro Summon 1 Plant Synchro Monster using monsters you control and/or 1 "Aroma" monster in your hand
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.syncon)
	e2:SetTarget(s.syntg)
	e2:SetOperation(s.synop)
	c:RegisterEffect(e2)
end
s.listed_series={AROMA_SET}

--Link material check: at least 1 "Aroma" monster
function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(Card.IsSetCard,1,nil,AROMA_SET,lc,sumtype,tp)
end

--Effect 1 conditions & target/op
function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_PLANT) and c:IsType(TYPE_TUNER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		--Cannot be used as Link Material
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
	Duel.SpecialSummonComplete()
end

--Effect 2: Opponent's Main Phase, LP > opponent's, Synchro Summon 1 Plant Synchro using field and/or 1 "Aroma" in hand
function s.syncon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()~=tp and Duel.IsMainPhase()
		and Duel.GetLP(tp)>Duel.GetLP(1-tp)
end
function s.handmatfilter(c)
	return c:IsSetCard(AROMA_SET) and c:IsType(TYPE_MONSTER)
end
function s.synfilter(c,mg)
	return c:IsRace(RACE_PLANT) and c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(nil,mg)
end
function s.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local mg1=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		local mg2=Duel.GetMatchingGroup(s.handmatfilter,tp,LOCATION_HAND,0,nil)
		--Check with field only, or field + any single "Aroma" monster in hand
		if Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,mg1) then
			return true
		end
		for hc in aux.Next(mg2) do
			local mg=mg1:Clone()
			mg:AddCard(hc)
			if Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,mg) then
				return true
			end
		end
		return false
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.synop(e,tp,eg,ep,ev,re,r,rp)
	local mg1=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	local mg2=Duel.GetMatchingGroup(s.handmatfilter,tp,LOCATION_HAND,0,nil)
	local valid_hand=Group.CreateGroup()
	for hc in aux.Next(mg2) do
		local mg=mg1:Clone()
		mg:AddCard(hc)
		if Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,mg) then
			valid_hand:AddCard(hc)
		end
	end
	local mat=mg1:Clone()
	local field_ok=Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,mg1)
	if #valid_hand>0 and (not field_ok or Duel.SelectYesNo(tp,aux.Stringid(id,1))) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)
		local hc=valid_hand:Select(tp,1,1,nil):GetFirst()
		if hc then mat:AddCard(hc) end
	end
	local sg=Duel.GetMatchingGroup(s.synfilter,tp,LOCATION_EXTRA,0,nil,mat)
	if #sg>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sc=sg:Select(tp,1,1,nil):GetFirst()
		Duel.SynchroSummon(tp,sc,nil,mat)
	end
end