--Beetrooper Blitz
local s,id=GetID()
local BEETROOPER_SET=SET_BEETROOPER or 0x172

function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Normal Summon Level 5+ Insect monsters without Tributing
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(LOCATION_HAND,0)
	e1:SetCondition(s.ntcon)
	e1:SetTarget(s.nttg)
	c:RegisterEffect(e1)
	--Shuffle 1 Insect from GY; add or Special Summon 1 "Beetrooper" (±4 Levels), then burn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON|CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.effcost)
	e2:SetTarget(s.efftg)
	e2:SetOperation(s.effop)
	c:RegisterEffect(e2)
end
s.listed_series={BEETROOPER_SET}

--Effect 1: Normal Summon Level 5 or higher Insect monsters without Tributing
function s.ntcon(e,c,minc)
	if c==nil then return true end
	return minc==0 and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
function s.nttg(e,c)
	return c:IsLevelAbove(5) and c:IsRace(RACE_INSECT)
end

--Effect 2: Cost - shuffle 1 Insect monster from GY into Deck
function s.btfilter(c,lv,e,tp,ft)
	return c:IsSetCard(BEETROOPER_SET) and c:IsType(TYPE_MONSTER) and c:HasLevel()
		and (c:IsLevel(lv+4) or (lv>4 and c:IsLevel(lv-4)))
		and (c:IsAbleToHand() or (ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
end
function s.cfilter(c,e,tp,ft)
	return c:IsRace(RACE_INSECT) and c:HasLevel() and c:IsAbleToDeckAsCost()
		and Duel.IsExistingMatchingCard(s.btfilter,tp,LOCATION_DECK,0,1,nil,c:GetLevel(),e,tp,ft)
end
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,ft) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,ft)
	local lv=g:GetFirst():GetLevel()
	e:SetLabel(lv)
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local lv=e:GetLabel()
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,lv*200)
end
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local lv=e:GetLabel()
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
	local g=Duel.SelectMatchingCard(tp,s.btfilter,tp,LOCATION_DECK,0,1,1,nil,lv,e,tp,ft)
	local tc=g:GetFirst()
	if not tc then return end
	local th=tc:IsAbleToHand()
	local sp=ft>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	local res=false
	if th and (not sp or Duel.SelectOption(tp,1190,1152)==0) then
		if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
			Duel.ConfirmCards(1-tp,tc)
			res=true
		end
	elseif sp then
		if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			--Extra Deck lock while this Summoned monster is on the field
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,2))
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
			e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
			e1:SetRange(LOCATION_MZONE)
			e1:SetAbsoluteRange(tp,1,0)
			e1:SetTarget(s.splimit)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD)
			tc:RegisterEffect(e1,true)
			res=true
		end
		Duel.SpecialSummonComplete()
	end
	if res then
		Duel.Damage(1-tp,lv*200,REASON_EFFECT)
	end
end
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT)
end