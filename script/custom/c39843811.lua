--Celestial Shine Ball
local s,id=GetID()
local CARD_MYSTICAL_SHINE_BALL=39552864

function s.initial_effect(c)
	--This card's name is always treated as "Mystical Shine Ball"
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_ALL)
	e1:SetValue(CARD_MYSTICAL_SHINE_BALL)
	c:RegisterEffect(e1)
	--Effect 1: If this card is Special Summoned: You can treat it as a Tuner this turn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.tncon)
	e2:SetOperation(s.tnop)
	c:RegisterEffect(e2)
	--Effect 2: Reveal this card and any number of other Fairy monsters in your hand;
	--Shuffle them into the Deck, then draw cards equal to the number of cards you shuffled into the Deck + 1.
	--You cannot Special Summon the turn you activate this effect, except Fairy monsters.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_TODECK|CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.drcost)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
	--Track Special Summons this turn for the Fairy-only lock
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
s.listed_names={CARD_MYSTICAL_SHINE_BALL}

function s.counterfilter(c)
	return c:IsRace(RACE_FAIRY)
end

--Effect 1: Treat as Tuner this turn
function s.tncon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsType(TYPE_TUNER)
end
function s.tnop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_ADD_TYPE)
		e1:SetValue(TYPE_TUNER)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
		c:RegisterEffect(e1)
	end
end

--Effect 2: Reveal this card + any number of other Fairy monsters in hand; shuffle into Deck & draw (#shuffled + 1)
function s.revfilter(c)
	return c:IsRace(RACE_FAIRY) and c:IsType(TYPE_MONSTER) and not c:IsPublic()
end
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
			and not c:IsPublic()
	end
	--Lock Special Summons to Fairy monsters for the rest of the turn
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--Reveal this card and any number of other Fairy monsters in your hand
	local g=Duel.GetMatchingGroup(s.revfilter,tp,LOCATION_HAND,0,c)
	local sg=Group.FromCards(c)
	if #g>0 and Duel.SelectYesNo(tp,HINTMSG_CONFIRM) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
		local og=g:Select(tp,1,#g,nil)
		sg:Merge(og)
	end
	Duel.ConfirmCards(1-tp,sg)
	sg:KeepAlive()
	e:SetLabelObject(sg)
end
function s.splimit(e,c)
	return not c:IsRace(RACE_FAIRY)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) and e:GetHandler():IsAbleToDeck() end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local sg=e:GetLabelObject()
	if not sg then return end
	local tg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND):Filter(Card.IsAbleToDeck,nil)
	sg:DeleteGroup()
	if #tg>0 and Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
		local og=Duel.GetOperatedGroup()
		local ct=og:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)
		if og:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then
			Duel.ShuffleDeck(tp)
		end
		if ct>0 then
			Duel.BreakEffect()
			Duel.Draw(tp,ct+1,REASON_EFFECT)
		end
	end
end