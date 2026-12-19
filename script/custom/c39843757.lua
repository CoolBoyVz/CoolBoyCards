--Destruction Sword Carriers
local s,id=GetID()
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7

function s.initial_effect(c)
	--Activate: add/send 1 "Destruction Sword" card from Deck, or equip a Level 4 or lower "Destruction Sword" monster from Deck to a "Buster Blader" you control
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TOGRAVE|CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
s.listed_series={DESTRUCTION_SWORD_SET,BUSTER_BLADER_SET}
s.listed_names={id}

--Filter for Effect 1 (add to hand or send to GY)
function s.thfilter(c)
	return c:IsSetCard(DESTRUCTION_SWORD_SET) and not c:IsCode(id)
		and (c:IsAbleToHand() or c:IsAbleToGrave())
end

--Filters for Effect 2 (equip from Deck to a "Buster Blader" monster you control)
function s.bbfilter(c)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET)
end
function s.eqfilter(c)
	return c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsType(TYPE_MONSTER) and c:IsLevelBelow(4)
		and not c:IsForbidden()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.bbfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK,0,1,nil)
	if chk==0 then return b1 or b2 end
	Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	Duel.SetPossibleOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_DECK)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.bbfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_DECK,0,1,nil)
	if not b1 and not b2 then return end
	local op=0
	if b1 and b2 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=0
	else
		op=1
	end
	if op==0 then
		--Add to hand or send to GY
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,3))
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		local tc=g:GetFirst()
		if not tc then return end
		local th=tc:IsAbleToHand()
		local tg=tc:IsAbleToGrave()
		if th and (not tg or Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))==0) then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		else
			Duel.SendtoGrave(tc,nil,REASON_EFFECT)
		end
	else
		--Equip 1 Level 4 or lower "Destruction Sword" monster from Deck to a "Buster Blader" monster you control
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
		local eqg=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_DECK,0,1,1,nil)
		local ec=eqg:GetFirst()
		if not ec then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		local tg=Duel.SelectMatchingCard(tp,s.bbfilter,tp,LOCATION_MZONE,0,1,1,nil)
		local tc=tg:GetFirst()
		if tc and Duel.Equip(tp,ec,tc,true) then
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT|RESETS_STANDARD)
			e1:SetValue(function(_,c) return c==tc end)
			ec:RegisterEffect(e1)
		end
	end
end