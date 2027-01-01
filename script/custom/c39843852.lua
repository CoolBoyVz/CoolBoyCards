--Secret Six Samurai - Kara
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SECRET_SIX_SAMURAI=0x103d

function s.initial_effect(c)
	--Effect 1: If this card is in your hand and you control a "Six Samurai" monster:
	--You can Special Summon this card. You can only Special Summon "Secret Six Samurai - Kara" this way once per turn.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	--Effect 2: You can banish this card from your GY to add 1 Spell/Trap card including "Six Samurai"
	--in its text from your Deck to your hand. You cannot use this effect in the turn this card was sent to the GY.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(aux.exccon)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	--Effect 3: If this card is Normal or Special Summoned, activate 1 of the following effects:
	--● Increase this card's Level by 1
	--● Decrease this card's Level by 1
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetCountLimit(1,{id,2})
	e3:SetTarget(s.lvtg)
	e3:SetOperation(s.lvop)
	c:RegisterEffect(e3)
	local e3b=e3:Clone()
	e3b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3b)
end
s.listed_series={SET_SIX_SAMURAI,SET_SECRET_SIX_SAMURAI}

--Effect 1: Control a face-up "Six Samurai" monster
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET_SIX_SAMURAI),tp,LOCATION_MZONE,0,1,nil)
end

--Effect 2: Add 1 Spell/Trap mentioning "Six Samurai" from Deck to hand
function s.thfilter(c)
	local lists_six=(c.ListsArchetype and c:ListsArchetype(SET_SIX_SAMURAI))
		or (aux.IsSetNameListed and aux.IsSetNameListed(c,SET_SIX_SAMURAI))
	return c:IsType(TYPE_SPELL|TYPE_TRAP) and (c:IsSetCard(SET_SIX_SAMURAI) or lists_six) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--Effect 3: Increase or decrease this card's Level by 1
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local op=0
	if c:IsLevelAbove(2) then
		op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3)) --str3 / str4
	else
		op=Duel.SelectOption(tp,aux.Stringid(id,2))
	end
	e:SetLabel(op)
end
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
	local val=(e:GetLabel()==0) and 1 or -1
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_LEVEL)
	e1:SetValue(val)
	e1:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
	c:RegisterEffect(e1)
end