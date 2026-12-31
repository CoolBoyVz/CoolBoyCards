--Marshi-Ten, the Seis-Fire
local s,id=GetID()
local CARD_TRANSCENDENT_JUDGMENT=39843803

function s.initial_effect(c)
	--Effect 1: If this card is Summoned: Add from your Deck to your hand, 1 "Transcendent Judgment"
	--or 1 Fairy monster whose ATK, DEF, or total ATK/DEF is 2800, then you can change this card's Attribute.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	local e1c=e1:Clone()
	e1c:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1c)
	--Effect 2: If this face-up card leaves the field: Its owner can target 1 of their banished Fairy monsters,
	--except "Marshi-Ten, the Seis-Fire"; either return it to your GY or Special Summon it.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
s.listed_names={CARD_TRANSCENDENT_JUDGMENT,id}

--Effect 1: Search 1 "Transcendent Judgment" or 1 Fairy monster with ATK=2800, DEF=2800, or ATK+DEF=2800
function s.thfilter(c)
	if not c:IsAbleToHand() then return false end
	if c:IsCode(CARD_TRANSCENDENT_JUDGMENT) then return true end
	if not c:IsRace(RACE_FAIRY) then return false end
	local atk=c:GetTextAttack()
	local def=c:GetTextDefense()
	if atk<0 or def<0 then return false end
	return atk==2800 or def==2800 or (atk+def)==2800
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then --str2 in .cdb
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)
			local att=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL&~c:GetAttribute())
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
			e1:SetValue(att)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end

--Effect 2: Face-up card leaves the field; its owner targets 1 of their banished Fairy monsters (except self)
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.rmfilter(c,e,tp)
	return c:IsFaceup() and c:IsRace(RACE_FAIRY) and not c:IsCode(id)
		and (c:IsAbleToGrave() or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local p=e:GetHandler():GetOwner()
	if chkc then return chkc:IsControler(p) and chkc:IsLocation(LOCATION_REMOVED) and s.rmfilter(chkc,e,p) end
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,p,LOCATION_REMOVED,0,1,nil,e,p) end
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TARGET)
	local g=Duel.SelectTarget(p,s.rmfilter,p,LOCATION_REMOVED,0,1,1,nil,e,p)
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	end
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not (tc and tc:IsRelateToEffect(e)) then return end
	local p=e:GetHandler():GetOwner()
	local b1=tc:IsAbleToGrave()
	local b2=Duel.GetLocationCount(p,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,p,false,false)
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(p,aux.Stringid(id,3),aux.Stringid(id,4)) --str4, str5
	elseif b1 then
		op=0
	elseif b2 then
		op=1
	else
		return
	end
	if op==0 then
		Duel.SendtoGrave(tc,REASON_EFFECT|REASON_RETURN)
	else
		Duel.SpecialSummon(tc,0,p,p,false,false,POS_FACEUP)
	end
end