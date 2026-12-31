--LaMoon's Ledger
local s,id=GetID()

function s.initial_effect(c)
	--Effect 1: Target 1 Level/Rank 5, 6, or 7 Fairy monster in your GY; Special Summon it,
	--then if it is an Xyz Monster, you can attach up to 2 Fairy monsters from your hand or GY
	--whose total Levels equal 7 or less, to that monster as material.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--Effect 2: You can banish this card from your GY, then target 2 Fairy monsters you control;
	--they each lose 2 Levels, then you can Special Summon 1 Level 4 or 2 Level 2 Fairy monsters from your Deck.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.lvtg)
	e2:SetOperation(s.lvop)
	c:RegisterEffect(e2)
end

--Effect 1: Target 1 Level/Rank 5, 6, or 7 Fairy monster in GY
function s.spfilter(c,e,tp)
	if not c:IsRace(RACE_FAIRY) then return false end
	local lv=c:GetLevel()
	local rk=c:GetRank()
	local match=(c:HasLevel() and lv>=5 and lv<=7) or (c:IsType(TYPE_XYZ) and rk>=5 and rk<=7)
	return match and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.matfilter(c)
	return c:IsRace(RACE_FAIRY) and c:HasLevel() and c:IsLevelBelow(7) and not c:IsType(TYPE_XYZ|TYPE_LINK)
end
function s.rescon(sg,e,tp,mg)
	return sg:GetSum(Card.GetLevel)<=7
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
	if tc and tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		if tc:IsType(TYPE_XYZ) and not tc:IsImmuneToEffect(e) then
			local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_HAND|LOCATION_GRAVE,0,nil)
			if #mg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then --str2 in .cdb
				local sg=aux.SelectUnselectGroup(mg,e,tp,1,2,s.rescon,1,tp,HINTMSG_XMATERIAL)
				if #sg>0 then
					Duel.BreakEffect()
					Duel.Overlay(tc,sg)
				end
			end
		end
	end
end

--Effect 2: Banish this card from GY, target 2 Fairy monsters you control; reduce their Levels by 2,
--then optionally Special Summon 1 Level 4 or 2 Level 2 Fairy monsters from Deck
function s.lvfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_FAIRY) and c:HasLevel() and c:IsLevelAbove(3)
end
function s.sp4filter(c,e,tp)
	return c:IsRace(RACE_FAIRY) and c:IsLevel(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sp2filter(c,e,tp)
	return c:IsRace(RACE_FAIRY) and c:IsLevel(2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.lvfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.lvfilter,tp,LOCATION_MZONE,0,2,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.lvfilter,tp,LOCATION_MZONE,0,2,2,nil)
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	end
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local g=Duel.GetTargetCards(e):Filter(Card.IsFaceup,nil)
	if #g==2 then
		local ct=0
		for tc in aux.Next(g) do
			if tc:HasLevel() and tc:IsLevelAbove(3) then
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_LEVEL)
				e1:SetValue(-2)
				e1:SetReset(RESET_EVENT|RESETS_STANDARD)
				tc:RegisterEffect(e1)
				ct=ct+1
			end
		end
		if ct==2 then
			local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
			local b1=ft>=1 and Duel.IsExistingMatchingCard(s.sp4filter,tp,LOCATION_DECK,0,1,nil,e,tp)
			local b2=ft>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
				and Duel.IsExistingMatchingCard(s.sp2filter,tp,LOCATION_DECK,0,2,nil,e,tp)
			if (b1 or b2) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then --str4 in .cdb
				local op=0
				if b1 and b2 then
					op=Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5)) --str5, str6
				elseif b1 then
					op=0
				else
					op=1
				end
				Duel.BreakEffect()
				if op==0 then
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
					local sg=Duel.SelectMatchingCard(tp,s.sp4filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
					if #sg>0 then
						Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
					end
				else
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
					local sg=Duel.SelectMatchingCard(tp,s.sp2filter,tp,LOCATION_DECK,0,2,2,nil,e,tp)
					if #sg>0 then
						Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
					end
				end
			end
		end
	end
end