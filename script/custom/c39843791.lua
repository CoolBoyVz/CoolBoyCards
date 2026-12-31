--Ascension to the Sanctuary
local s,id=GetID()
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	--Activate: Target 1 face-up Level/Rank 3 or lower monster on the field;
	--add 1 Fairy monster from your Deck to your hand that is 1 or 2 Levels higher than that target's Level/Rank,
	--and if you do, you lose LP equal to that target's ATK (or gain LP equal to that monster's ATK if you controlled "The Sanctuary in the Sky" at activation).
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Target filter: face-up Level 3 or lower, or Rank 3 or lower, monster on the field, with a searchable Fairy 1 or 2 Levels higher
function s.tgfilter(c,tp)
	if not c:IsFaceup() then return false end
	local lv=0
	if c:HasLevel() and c:IsLevelBelow(3) then
		lv=c:GetLevel()
	elseif c:IsType(TYPE_XYZ) and c:IsRankBelow(3) then
		lv=c:GetRank()
	else
		return false
	end
	return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,lv)
end

--Search filter: Fairy monster that is 1 or 2 Levels higher than the target's Level/Rank
function s.thfilter(c,lv)
	return c:IsRace(RACE_FAIRY) and c:HasLevel()
		and (c:IsLevel(lv+1) or c:IsLevel(lv+2))
		and c:IsAbleToHand()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	--Check if you controlled "The Sanctuary in the Sky" when this card was activated
	if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),tp,LOCATION_ONFIELD,0,1,nil) then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	if e:GetLabel()==1 then
		Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,math.max(0,g:GetFirst():GetAttack()))
	end
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
	local lv=tc:IsType(TYPE_XYZ) and tc:GetRank() or tc:GetLevel()
	local atk=math.max(0,tc:GetAttack())
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,lv)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
		if atk>0 then
			if e:GetLabel()==1 then
				Duel.Recover(tp,atk,REASON_EFFECT)
			else
				Duel.SetLP(tp,Duel.GetLP(tp)-atk)
			end
		end
	end
end