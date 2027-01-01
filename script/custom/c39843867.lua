--The Six Samurai Shogun - Shien
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SHIEN=0x20

function s.initial_effect(c)
	--You can only control 1 face-up "The Six Samurai Shogun - Shien".
	c:SetUniqueOnField(1,0,id)
	--Unaffected by your opponent's Spell/Trap effects.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	--You can Special Summon this card (from your hand) by shuffling 2 other "Six Samurai" monsters
	--from your hand, field, and/or GY into the Deck.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--When Summoned this way: You can add 1 Spell/Trap that specifically lists "Six Samurai" in its text
	--from your Deck or GY to your hand.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,{id,1})
	e3:SetCondition(s.th1con)
	e3:SetTarget(s.th1tg)
	e3:SetOperation(s.th1op)
	c:RegisterEffect(e3)
	--During your Main Phase: You can add 1 "Six Samurai" monster from your Deck to your hand,
	--except "The Six Samurai Shogun - Shien".
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e4:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,{id,2})
	e4:SetTarget(s.th2tg)
	e4:SetOperation(s.th2op)
	c:RegisterEffect(e4)
end
s.listed_series={SET_SIX_SAMURAI,SET_SHIEN}
s.listed_names={id}

--Unaffected by opponent's Spell/Trap effects
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActiveType(TYPE_SPELL|TYPE_TRAP)
end

--Special Summon procedure: shuffle 2 other "Six Samurai" monsters from hand/field/GY into Deck
function s.tdfilter(c)
	return c:IsSetCard(SET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER) and (not c:IsOnField() or c:IsFaceup())
		and c:IsAbleToDeckAsCost()
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,c)
	return aux.SelectUnselectGroup(g,e,tp,2,2,aux.ChkfMMZ(1),0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE,0,c)
	local sg=aux.SelectUnselectGroup(g,e,tp,2,2,aux.ChkfMMZ(1),1,tp,HINTMSG_TODECK,nil,nil,true)
	if #sg==2 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	Duel.ConfirmCards(1-tp,g:Filter(Card.IsLocation,nil,LOCATION_HAND))
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
	g:DeleteGroup()
end

--Effect 3: When Summoned by its own procedure -> add 1 S/T mentioning "Six Samurai" from Deck/GY
function s.th1con(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL) and re==nil
end
function s.th1filter(c)
	local lists_six=(c.ListsArchetype and c:ListsArchetype(SET_SIX_SAMURAI))
		or (aux.IsSetNameListed and aux.IsSetNameListed(c,SET_SIX_SAMURAI))
	return c:IsType(TYPE_SPELL|TYPE_TRAP) and (c:IsSetCard(SET_SIX_SAMURAI) or lists_six) and c:IsAbleToHand()
end
function s.th1tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.th1filter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.th1op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.th1filter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--Effect 4: Main Phase -> add 1 "Six Samurai" monster from Deck (except self)
function s.th2filter(c)
	return c:IsSetCard(SET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.th2tg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.th2filter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.th2op(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.th2filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end